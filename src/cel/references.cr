module Cel
  class ExpressionReferences
    @variables : Set(String)
    @functions : Set(String)

    def initialize(@variables : Set(String) = Set(String).new, @functions : Set(String) = Set(String).new)
    end

    def has_variable?(name : String) : Bool
      @variables.includes?(name)
    end

    def has_function?(name : String) : Bool
      @functions.includes?(name)
    end

    def variables : Array(String)
      @variables.to_a
    end

    def functions : Array(String)
      @functions.to_a
    end
  end

  class AST::IdedExpr
    def references : ExpressionReferences
      variables = Set(String).new
      functions = Set(String).new
      _references(variables, functions)
      ExpressionReferences.new(variables, functions)
    end

    protected def _references(variables : Set(String), functions : Set(String)) : Nil
      case @expr.kind
      when AST::ExprKind::Unspecified
        # nothing
      when AST::ExprKind::Call
        if call = @expr.call
          functions << call.func_name
          if t = call.target
            t._references(variables, functions)
          end
          call.args.each(&._references(variables, functions))
        end
      when AST::ExprKind::Comprehension
        if comp = @expr.comprehension
          comp.iter_range._references(variables, functions)
          comp.accu_init._references(variables, functions)
          comp.loop_cond._references(variables, functions)
          comp.loop_step._references(variables, functions)
          comp.result._references(variables, functions)
        end
      when AST::ExprKind::Ident
        if (name = @expr.ident) && !name.starts_with?('@')
          variables << name
        end
      when AST::ExprKind::List
        if list = @expr.list
          list.elements.each(&._references(variables, functions))
        end
      when AST::ExprKind::Literal
        # nothing
      when AST::ExprKind::Map
        if map = @expr.map
          map.entries.each { |e| entry_references(e, variables, functions) }
        end
      when AST::ExprKind::Select
        if sel = @expr.select
          sel.operand._references(variables, functions)
        end
      when AST::ExprKind::Struct
        if strukt = @expr.struct
          strukt.entries.each { |e| entry_references(e, variables, functions) }
        end
      end
    end

    protected def entry_references(entry : AST::IdedEntryExpr, variables : Set(String), functions : Set(String)) : Nil
      case entry.expr.kind
      when AST::EntryExprKind::StructField
        if sf = entry.expr.struct_field
          sf.value._references(variables, functions)
        end
      when AST::EntryExprKind::MapEntry
        if me = entry.expr.map_entry
          me.key._references(variables, functions)
          me.value._references(variables, functions)
        end
      end
    end
  end
end
