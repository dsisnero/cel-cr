module Cel
  class ParseError
    getter source : Exception?
    getter pos : {Int64, Int64}
    getter message : String
    getter expr_id : UInt64
    getter source_info : AST::SourceInfo?

    def initialize(
      @message : String,
      @pos : {Int64, Int64} = {0_i64, 0_i64},
      @expr_id : UInt64 = 0_u64,
      @source_info : AST::SourceInfo? = nil,
      @source : Exception? = nil,
    )
    end

    def to_s(io : IO) : Nil
      io << "ParseError"
      io << " at #{@pos[0]}:#{@pos[1]}" if @pos != {0_i64, 0_i64}
      io << ": " << @message
    end
  end

  class ParseErrors < Exception
    getter errors : Array(ParseError)

    def initialize(@errors : Array(ParseError) = [] of ParseError)
      super(errors.empty? ? "No parse errors" : @errors.map(&.message).join("\n"))
    end

    def empty? : Bool
      @errors.empty?
    end

    def size : Int32
      @errors.size
    end

    def <<(error : ParseError) : self
      @errors << error
      self
    end
  end
end
