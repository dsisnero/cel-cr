module Cel
  class Program
    getter expression : AST::IdedExpr

    def initialize(@expression : AST::IdedExpr)
    end

    # Compile a CEL expression from source. Requires the generated
    # CelParser to be loaded (via require "cel/parser/cel_parser").
    def self.compile(source : String) : Program
      ParserHelpers.clear!
      lexer = CelParserLexer.new(source)
      parser = CelParser.new
      status = parser.parse(lexer)
      unless status == 0
        raise ParseErrors.new([ParseError.new("Parse failed with status #{status}")])
      end
      expr = ParserHelpers.parse_result
      expanded = MacroExpander.expand(expr)
      new(expanded)
    end

    def execute(context : Context) : Value
      resolve_expr(@expression, context)
    end

    # Returns the variables and functions referenced by the expression
    def references : ExpressionReferences
      @expression.references
    end

    private def resolve_expr(expr : AST::IdedExpr, ctx : Context) : Value
      case expr.expr.kind
      when AST::ExprKind::Literal
        resolve_literal(expr.expr.literal.not_nil!)
      when AST::ExprKind::Ident
        resolve_ident(expr.expr.ident.not_nil!, ctx)
      when AST::ExprKind::Call
        resolve_call(expr.expr.call.not_nil!, ctx)
      when AST::ExprKind::Select
        resolve_select(expr.expr.select.not_nil!, ctx)
      when AST::ExprKind::List
        resolve_list(expr.expr.list.not_nil!, ctx)
      when AST::ExprKind::Map
        resolve_map(expr.expr.map.not_nil!, ctx)
      when AST::ExprKind::Comprehension
        resolve_comprehension(expr.expr.comprehension.not_nil!, ctx)
      else
        raise ExecutionError.new(ExecutionErrorKind::NoSuchOverload, "Cannot evaluate #{expr.expr.kind}")
      end
    end

    private def resolve_literal(lit : AST::LiteralValue) : Value
      case lit.kind
      when AST::LiteralValueKind::Boolean then Value.bool(lit.bool_val.not_nil!.into_inner)
      when AST::LiteralValueKind::Int     then Value.int(lit.int_val.not_nil!.into_inner)
      when AST::LiteralValueKind::UInt    then Value.uint(lit.uint_val.not_nil!.into_inner)
      when AST::LiteralValueKind::Double  then Value.float(lit.double_val.not_nil!.into_inner)
      when AST::LiteralValueKind::String  then Value.string(lit.string_val.not_nil!.into_inner)
      when AST::LiteralValueKind::Bytes   then Value.bytes(lit.bytes_val.not_nil!.into_inner)
      when AST::LiteralValueKind::Null    then Value.null
      else
        raise ExecutionError.new(ExecutionErrorKind::NoSuchOverload, "Unknown literal kind")
      end
    end

    private def resolve_ident(name : String, ctx : Context) : Value
      val = ctx.get_variable(name)
      if val.nil?
        raise ExecutionError.undeclared_reference(name)
      end
      val
    end

    private def resolve_call(call : AST::CallExpr, ctx : Context) : Value
      # Determine the effective function name (handles dotted names like optional.of)
      func_name = build_func_name(call, ctx)
      is_dotted = func_name.includes?('.')

      # Short-circuit logical operators
      case func_name
      when AST::LOGICAL_AND
        left = resolve_expr(call.args[0], ctx)
        return Value.bool(false) unless left.as_bool
        right = resolve_expr(call.args[1], ctx)
        return Value.bool(right.as_bool)
      when AST::LOGICAL_OR
        left = resolve_expr(call.args[0], ctx)
        return Value.bool(true) if left.as_bool
        right = resolve_expr(call.args[1], ctx)
        return Value.bool(right.as_bool)
      when AST::LOGICAL_NOT
        inner = resolve_expr(call.args[0], ctx)
        return Value.bool(!inner.as_bool)
      when AST::CONDITIONAL
        target_expr = call.target
        raise ExecutionError.no_such_overload if target_expr.nil?
        cond = resolve_expr(target_expr, ctx)
        return cond.as_bool ? resolve_expr(call.args[0], ctx) : resolve_expr(call.args[1], ctx)
      end

      # Eager evaluation for remaining operators
      target = if is_dotted
                 nil # Skip target resolution for dotted names like optional.of
               elsif tgt = call.target
                 begin
                   resolve_expr(tgt, ctx)
                 rescue ex : ExecutionError
                   nil
                 end
               end
      args = call.args.map { |a| resolve_expr(a, ctx) }

      case func_name
      when AST::ADD        then args[0].add(args[1])
      when AST::SUBTRACT   then args[0].sub(args[1])
      when AST::MULTIPLY   then args[0].mul(args[1])
      when AST::DIVIDE     then args[0].div(args[1])
      when AST::MODULO     then args[0].rem(args[1])
      when AST::EQUALS     then Value.bool(args[0] == args[1])
      when AST::NOT_EQUALS then Value.bool(args[0] != args[1])
      when AST::LESS
        cmp = args[0] <=> args[1]
        raise ExecutionError.values_not_comparable(args[0].to_s, args[1].to_s) if cmp.nil?
        Value.bool(cmp == -1)
      when AST::LESS_EQUALS
        cmp = args[0] <=> args[1]
        raise ExecutionError.values_not_comparable(args[0].to_s, args[1].to_s) if cmp.nil?
        Value.bool(cmp <= 0)
      when AST::GREATER
        cmp = args[0] <=> args[1]
        raise ExecutionError.values_not_comparable(args[0].to_s, args[1].to_s) if cmp.nil?
        Value.bool(cmp == 1)
      when AST::GREATER_EQUALS
        cmp = args[0] <=> args[1]
        raise ExecutionError.values_not_comparable(args[0].to_s, args[1].to_s) if cmp.nil?
        Value.bool(cmp >= 0)
      when AST::IN
        # x in list: check if list contains x
        if args[1].type_of == ValueType::List
          if elems = args[1].list_elements
            Value.bool(elems.any? { |e| e == args[0] })
          else
            Value.bool(false)
          end
        elsif args[1].type_of == ValueType::Map
          if entries = args[1].map_entries
            Value.bool(entries.has_key?(args[0].as_string))
          else
            Value.bool(false)
          end
        else
          raise ExecutionError.no_such_overload
        end
      when AST::NEGATE
        case args[0].type_of
        when ValueType::Int   then Value.int(-args[0].as_i64)
        when ValueType::Float then Value.float(-args[0].as_f64)
        else                       raise ExecutionError.no_such_overload
        end
      when AST::NOT_STRICTLY_FALSE
        # Returns true if value is not strictly false
        Value.bool(!args[0].is_zero?)
      when AST::INDEX
        if target && args.size > 0
          resolve_index(target, args[0], ctx)
        else
          raise ExecutionError.no_such_overload
        end
      when AST::OPT_INDEX
        if target && args.size > 0
          begin
            resolve_index(target, args[0], ctx)
          rescue ex : ExecutionError
            return Value.null if ex.kind == ExecutionErrorKind::IndexOutOfBounds
            raise ex
          end
        else
          raise ExecutionError.no_such_overload
        end
      else
        dispatch_function(func_name, target, args, ctx)
      end
    end

    # Build the effective function name, handling dotted names like optional.of
    private def build_func_name(call : AST::CallExpr, ctx : Context) : String
      if (target = call.target) && (target_name = target.expr.ident)
        combined = "#{target_name}.#{call.func_name}"
        return combined if ctx.get_function(combined) || Builtins.dispatch(combined, Value.null, nil)
        # If combined doesn't exist, check if target is a variable
        if ctx.get_variable(target_name)
          return call.func_name
        end
        # Not a variable either - raise undeclared
        raise ExecutionError.undeclared_reference(target_name)
      end
      call.func_name
    end

    private def dispatch_function(func_name : String, target : Value?, args : Array(Value), ctx : Context) : Value
      # Variadic builtins
      case func_name
      when "max" then return Builtins.max_v(args)
      when "min" then return Builtins.min_v(args)
      end

      # Context functions first, then builtins
      if target
        if func = ctx.get_function(func_name)
          return func.call(target, args[0]?)
        elsif result = Builtins.dispatch(func_name, target, args[0]?)
          return result
        end
      else
        if func = ctx.get_function(func_name)
          return func.call(args[0]? || Value.null, args[1]?)
        elsif result = Builtins.dispatch(func_name, args[0]? || Value.null, args[1]?)
          return result
        end
      end
      raise ExecutionError.undeclared_reference(func_name)
    end

    private def resolve_select(sel : AST::SelectExpr, ctx : Context) : Value
      operand = resolve_expr(sel.operand, ctx)
      case operand.type_of
      when ValueType::Map
        if entries = operand.map_entries
          if sel.test
            return Value.bool(entries.has_key?(sel.field))
          end
          if val = entries[sel.field]?
            return val
          end
        end
        raise ExecutionError.no_such_key(sel.field)
      when ValueType::String
        # Method calls on strings are handled in resolve_call, not here
        raise ExecutionError.no_such_overload
      when ValueType::Int, ValueType::UInt, ValueType::Float, ValueType::Bool, ValueType::Null, ValueType::Bytes
        raise ExecutionError.no_such_overload
      else
        operand
      end
    end

    private def resolve_list(list : AST::ListExpr, ctx : Context) : Value
      values = list.elements.map { |e| resolve_expr(e, ctx) }
      Value.list(values)
    end

    private def resolve_map(map : AST::MapExpr, ctx : Context) : Value
      entries = {} of String => Value
      map.entries.each do |entry|
        if me = entry.expr.map_entry
          key_val = resolve_expr(me.key, ctx)
          if key_val.type_of == ValueType::Null
            raise ExecutionError.unsupported_key_type("null")
          end
          val = resolve_expr(me.value, ctx)
          entries[key_val.as_string] = val
        end
      end
      Value.map(entries)
    end

    private def resolve_comprehension(comp : AST::ComprehensionExpr, ctx : Context) : Value
      range = resolve_expr(comp.iter_range, ctx)
      accu = resolve_expr(comp.accu_init, ctx)

      elems = case range.type_of
              when ValueType::List
                range.list_elements || [] of Value
              when ValueType::Map
                (range.map_entries || {} of String => Value).values
              else
                return Value.bool(false)
              end

      inner = ctx.new_inner_scope
      # Set accumulator variable before the loop
      inner.add_value(comp.accu_var, accu)

      elems.each do |elem|
        inner.add_value(comp.iter_var, elem)

        loop_val = resolve_expr(comp.loop_cond, inner)
        break if loop_val.is_zero?

        accu = resolve_expr(comp.loop_step, inner)
        inner.add_value(comp.accu_var, accu)
      end

      resolve_expr(comp.result, inner)
    end

    private def resolve_index(target : Value, index : Value, ctx : Context) : Value
      case target.type_of
      when ValueType::List
        elems = target.list_elements
        raise ExecutionError.no_such_overload if elems.nil?
        idx = case index.type_of
              when ValueType::Int  then index.as_i64
              when ValueType::UInt then index.as_u64.to_i64
              else
                raise ExecutionError.index_out_of_bounds("unsupported index type")
              end
        if idx < 0 || idx >= elems.size
          raise ExecutionError.index_out_of_bounds(idx.to_s)
        end
        elems[idx]
      when ValueType::Map
        entries = target.map_entries
        raise ExecutionError.no_such_overload if entries.nil?
        key = index.as_string
        entries[key]? || raise ExecutionError.no_such_key(key)
      else
        raise ExecutionError.no_such_overload
      end
    end
  end
end
