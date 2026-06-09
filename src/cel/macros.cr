module Cel
  module MacroExpander
    def self.expand(expr : AST::IdedExpr) : AST::IdedExpr
      expand_node(expr)
    end

    private def self.expand_node(node : AST::IdedExpr) : AST::IdedExpr
      case node.expr.kind
      when AST::ExprKind::Call
        if call = node.expr.call
          expanded = expand_macro(call)
          if expanded
            # Macro matched, use expanded result
            return expanded
          end
          # Expand child nodes
          expanded_call = AST::CallExpr.new(
            call.func_name,
            target: call.target.try { |trgt| expand_node(trgt) },
            args: call.args.map { |a| expand_node(a) }
          )
          node.expr.call = expanded_call
        end
      when AST::ExprKind::Select
        if s = node.expr.select
          node.expr.select = AST::SelectExpr.new(
            expand_node(s.operand), s.field, test: s.test
          )
        end
      when AST::ExprKind::List
        if list = node.expr.list
          list.elements = list.elements.map { |e| expand_node(e) }
        end
      when AST::ExprKind::Map
        if map = node.expr.map
          map.entries = map.entries.map do |entry|
            case entry.expr.kind
            when AST::EntryExprKind::MapEntry
              if me = entry.expr.map_entry
                me.key = expand_node(me.key)
                me.value = expand_node(me.value)
              end
            end
            entry
          end
        end
      end
      node
    end

    private def self.expand_macro(call : AST::CallExpr) : AST::IdedExpr?
      name = call.func_name
      target = call.target
      args = call.args

      case name
      when "has"
        expand_has(target, args)
      when "exists"
        expand_comprehension("exists", target, args)
      when "all"
        expand_comprehension("all", target, args)
      when "exists_one", "existsOne"
        expand_comprehension("exists_one", target, args)
      when "map"
        expand_comprehension("map", target, args)
      when "filter"
        expand_comprehension("filter", target, args)
      else
        nil
      end
    end

    private def self.expand_has(target : AST::IdedExpr?, args : Array(AST::IdedExpr)) : AST::IdedExpr?
      return nil unless args.size == 1
      sel_expr = args[0]
      return nil unless sel_expr.expr.kind == AST::ExprKind::Select
      if s = sel_expr.expr.select
        sel_expr.expr.select = AST::SelectExpr.new(s.operand, s.field, test: true)
      end
      sel_expr
    end

    private def self.expand_comprehension(name : String, target : AST::IdedExpr?, args : Array(AST::IdedExpr)) : AST::IdedExpr?
      return nil unless target
      iter_var = extract_ident(args[0]?)
      return nil unless iter_var
      pred_or_func = args[1]?

      accu_var = "@result"

      init = case name
             when "exists", "filter", "map"
               AST::Expr.list(AST::ListExpr.of([] of AST::IdedExpr))
             when "all"
               AST::Expr.literal(AST::LiteralValue.boolean(CelBool.new(true)))
             when "exists_one", "existsOne"
               AST::Expr.literal(AST::LiteralValue.int(CelInt.new(0_i64)))
             else
               AST::Expr.list(AST::ListExpr.of([] of AST::IdedExpr))
             end

      condition = case name
                  when "exists"
                    AST::Expr.call(AST::CallExpr.new(AST::NOT_STRICTLY_FALSE, args: [
                      ided(AST::Expr.call(AST::CallExpr.new(AST::LOGICAL_NOT, args: [
                        ided(AST::Expr.ident(accu_var)),
                      ] of AST::IdedExpr))),
                    ] of AST::IdedExpr))
                  when "all"
                    AST::Expr.call(AST::CallExpr.new(AST::NOT_STRICTLY_FALSE, args: [
                      ided(AST::Expr.ident(accu_var)),
                    ] of AST::IdedExpr))
                  else
                    AST::Expr.literal(AST::LiteralValue.boolean(CelBool.new(true)))
                  end

      result = case name
               when "exists_one", "existsOne"
                 AST::Expr.call(AST::CallExpr.new(AST::EQUALS, args: [
                   ided(AST::Expr.ident(accu_var)),
                   ided(AST::Expr.literal(AST::LiteralValue.int(CelInt.new(1_i64)))),
                 ] of AST::IdedExpr))
               else
                 AST::Expr.ident(accu_var)
               end

      step = case name
             when "exists"
               AST::Expr.call(AST::CallExpr.new(AST::LOGICAL_OR, args: [
                 ided(AST::Expr.ident(accu_var)),
                 pred_or_func.not_nil!,
               ] of AST::IdedExpr))
             when "all"
               AST::Expr.call(AST::CallExpr.new(AST::LOGICAL_AND, args: [
                 ided(AST::Expr.ident(accu_var)),
                 pred_or_func.not_nil!,
               ] of AST::IdedExpr))
             when "filter"
               element = ided(AST::Expr.ident(iter_var))
               add_call = ided(AST::Expr.call(AST::CallExpr.new(AST::ADD, args: [
                 ided(AST::Expr.ident(accu_var)),
                 ided(AST::Expr.list(AST::ListExpr.of([element]))),
               ] of AST::IdedExpr)))
               AST::Expr.call(AST::CallExpr.new(AST::CONDITIONAL,
                 target: pred_or_func.not_nil!,
                 args: [add_call, ided(AST::Expr.ident(accu_var))] of AST::IdedExpr))
             when "exists_one", "existsOne"
               add_one = ided(AST::Expr.call(AST::CallExpr.new(AST::ADD, args: [
                 ided(AST::Expr.ident(accu_var)),
                 ided(AST::Expr.literal(AST::LiteralValue.int(CelInt.new(1_i64)))),
               ] of AST::IdedExpr)))
               AST::Expr.call(AST::CallExpr.new(AST::CONDITIONAL,
                 target: pred_or_func.not_nil!,
                 args: [add_one, ided(AST::Expr.ident(accu_var))] of AST::IdedExpr))
             when "map"
               add_call = ided(AST::Expr.call(AST::CallExpr.new(AST::ADD, args: [
                 ided(AST::Expr.ident(accu_var)),
                 ided(AST::Expr.list(AST::ListExpr.of([pred_or_func.not_nil!]))),
               ] of AST::IdedExpr)))
               if filter = args[2]?
                 # map with filter: CONDITIONAL(filter, ADD(@result, [func]), @result)
                 AST::Expr.call(AST::CallExpr.new(AST::CONDITIONAL,
                   target: filter,
                   args: [add_call, ided(AST::Expr.ident(accu_var))] of AST::IdedExpr))
               else
                 add_call.expr
               end
             else
               pred_or_func.try(&.expr) || AST::Expr.literal(AST::LiteralValue.boolean(CelBool.new(false)))
             end

      comp = AST::ComprehensionExpr.new(
        iter_range: target.not_nil!,
        iter_var: iter_var,
        accu_var: accu_var,
        accu_init: ided(init),
        loop_cond: ided(condition),
        loop_step: ided(step),
        result: ided(result),
      )

      ided(AST::Expr.comprehension(comp))
    end

    private def self.extract_ident(expr : AST::IdedExpr?) : String?
      expr.try(&.expr.ident)
    end

    private def self.ided(expr : AST::Expr) : AST::IdedExpr
      AST::IdedExpr.new(0_u64, expr)
    end
  end
end
