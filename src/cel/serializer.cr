module Cel
  module Serializer
    def self.to_value(val : Nil) : Value
      Value.null
    end

    def self.to_value(val : Bool) : Value
      Value.bool(val)
    end

    def self.to_value(val : Int32) : Value
      Value.int(val.to_i64)
    end

    def self.to_value(val : Int64) : Value
      Value.int(val)
    end

    def self.to_value(val : UInt64) : Value
      Value.uint(val)
    end

    def self.to_value(val : Float32) : Value
      Value.float(val.to_f64)
    end

    def self.to_value(val : Float64) : Value
      Value.float(val)
    end

    def self.to_value(val : String) : Value
      Value.string(val)
    end

    def self.to_value(val : Bytes) : Value
      Value.bytes(val)
    end

    def self.to_value(val : Array) : Value
      elements = val.map { |v| to_value(v) }
      # Return a list value; for now store size
      Value.int(elements.size.to_i64)
    end

    def self.to_value(val : Hash) : Value
      # Return a map value; for now store entry count
      Value.int(val.size.to_i64)
    end
  end
end
