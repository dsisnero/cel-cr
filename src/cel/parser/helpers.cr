module Cel
  module ParserHelpers
    @@next_id : UInt64 = 0_u64
    @@node_store = [] of AST::IdedExpr
    @@parse_result : Int32 = 0

    def self.alloc_id : UInt64
      id = @@next_id
      @@next_id += 1
      id
    end

    def self.reset! : Nil
      @@next_id = 0_u64
      @@node_store.clear
      @@parse_result = 0
    end

    def self.store(node : AST::IdedExpr) : Int32
      idx = @@node_store.size
      @@node_store << node
      idx
    end

    def self.get(idx : Int32) : AST::IdedExpr
      @@node_store[idx]
    end

    def self.get(idx : Int64) : AST::IdedExpr
      @@node_store[idx.to_i32]
    end

    def self.set_result(idx : Int32) : Nil
      @@parse_result = idx
    end

    def self.parse_result : AST::IdedExpr
      @@node_store[@@parse_result]
    end

    def self.clear! : Nil
      @@next_id = 0_u64
      @@node_store.clear
      @@parse_result = 0
    end

    def self.nodes : Array(AST::IdedExpr)
      @@node_store
    end
  end
end
