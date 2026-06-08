module Cel
  class Program
    getter expression : AST::IdedExpr

    def initialize(@expression : AST::IdedExpr)
    end

    def execute(context : Context) : Value
      resolve_expr(@expression, context)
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
      # Short-circuit logical operators - evaluate lazily
      case call.func_name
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
      target = call.target.try { |trgt| resolve_expr(trgt, ctx) }
      args = call.args.map { |a| resolve_expr(a, ctx) }

      case call.func_name
      when AST::ADD        then args[0].add(args[1])
      when AST::SUBTRACT   then args[0].sub(args[1])
      when AST::MULTIPLY   then args[0].mul(args[1])
      when AST::DIVIDE     then args[0].div(args[1])
      when AST::MODULO     then args[0].rem(args[1])
      when AST::EQUALS     then Value.bool(args[0] == args[1])
      when AST::NOT_EQUALS then Value.bool(args[0] != args[1])
      when AST::LESS       then Value.bool((args[0] <=> args[1]) == -1)
      when AST::LESS_EQUALS
        cmp = args[0] <=> args[1]
        Value.bool(cmp ? cmp <= 0 : false)
      when AST::GREATER then Value.bool((args[0] <=> args[1]) == 1)
      when AST::GREATER_EQUALS
        cmp = args[0] <=> args[1]
        Value.bool(cmp ? cmp >= 0 : false)
      when AST::NEGATE
        case args[0].type_of
        when ValueType::Int   then Value.int(-args[0].as_i64)
        when ValueType::Float then Value.float(-args[0].as_f64)
        else                       raise ExecutionError.no_such_overload
        end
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
        # Check context functions first, then builtins
        if target
          if func = ctx.get_function(call.func_name)
            func.call(target, args[0]?)
          elsif result = Builtins.dispatch(call.func_name, target, args[0]?)
            result
          else
            raise ExecutionError.undeclared_reference(call.func_name)
          end
        else
          if func = ctx.get_function(call.func_name)
            func.call(args[0]? || Value.null, args[1]?)
          elsif result = Builtins.dispatch(call.func_name, args[0]?, args[1]?)
            result
          else
            raise ExecutionError.undeclared_reference(call.func_name)
          end
        end
      end
    end

    private def resolve_select(sel : AST::SelectExpr, ctx : Context) : Value
      operand = resolve_expr(sel.operand, ctx)
      case operand.type_of
      when ValueType::Map
        if entries = operand.map_entries
          if val = entries[sel.field]?
            return val
          end
        end
        raise ExecutionError.no_such_key(sel.field)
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
          val = resolve_expr(me.value, ctx)
          entries[key_val.as_string] = val
        end
      end
      Value.map(entries)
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
        key = case index.type_of
              when ValueType::String then index.as_string
              else                        index.as_string
              end
        entries[key]? || raise ExecutionError.no_such_key(key)
      else
        raise ExecutionError.no_such_overload
      end
    end
  end
end
