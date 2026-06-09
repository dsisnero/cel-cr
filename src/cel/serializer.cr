module Cel
  module Serializer
    def self.to_value(val : Nil) : Value
      Value.null
    end

    def self.to_value(val : Value) : Value
      val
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

    # Fallback: convert unknown types to string
    def self.to_value(val) : Value
      Value.string(val.to_s)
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

    def self.to_value(val : Array(Int32)) : Value
      Value.list(val.map { |v| to_value(v) })
    end

    def self.to_value(val : Array(Int64)) : Value
      Value.list(val.map { |v| to_value(v) })
    end

    def self.to_value(val : Array(String)) : Value
      Value.list(val.map { |v| to_value(v) })
    end

    def self.to_value(val : Hash(String, Int64)) : Value
      Value.map(val.transform_values { |v| to_value(v) })
    end

    def self.to_value(val : Hash(String, Hash(String, Int64))) : Value
      Value.map(val.transform_values { |v| to_value(v) })
    end

    def self.to_value(val : Hash(String, Hash(String, String))) : Value
      Value.map(val.transform_values { |v| to_value(v) })
    end

    def self.to_value(val : Hash(String, Int32)) : Value
      Value.map(val.transform_values { |v| to_value(v) })
    end

    def self.to_value(val : Hash(String, String)) : Value
      Value.map(val.transform_values { |v| to_value(v) })
    end
  end
end
