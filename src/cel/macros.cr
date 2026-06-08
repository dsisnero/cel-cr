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
  end
end
