module Cel
  enum ValueType
    List
    Map
    Function
    Int
    UInt
    Float
    String
    Bytes
    Bool
    Duration
    Timestamp
    Opaque
    Null
  end

  struct Value
    getter type : ValueType
    @i64_val : Int64
    @u64_val : UInt64
    @f64_val : Float64
    @string_val : String
    @bool_val : Bool
    @bytes_val : Bytes

    def self.int(val : Int64) : Value
      new(ValueType::Int, i64_val: val)
    end

    def self.uint(val : UInt64) : Value
      new(ValueType::UInt, u64_val: val)
    end

    def self.float(val : Float64) : Value
      new(ValueType::Float, f64_val: val)
    end

    def self.string(val : String) : Value
      new(ValueType::String, string_val: val)
    end

    def self.bool(val : Bool) : Value
      new(ValueType::Bool, bool_val: val)
    end

    def self.null : Value
      new(ValueType::Null)
    end

    def self.bytes(val : Bytes) : Value
      new(ValueType::Bytes, bytes_val: val)
    end

    def initialize(
      @type : ValueType = ValueType::Null,
      @i64_val : Int64 = 0_i64,
      @u64_val : UInt64 = 0_u64,
      @f64_val : Float64 = 0.0,
      @string_val : String = "",
      @bool_val : Bool = false,
      @bytes_val : Bytes = Bytes.empty,
    )
    end

    def type_of : ValueType
      @type
    end

    def as_i64 : Int64
      @i64_val
    end

    def as_u64 : UInt64
      @u64_val
    end

    def as_f64 : Float64
      @f64_val
    end

    def as_string : String
      @string_val
    end

    def as_bool : Bool
      @bool_val
    end

    def as_bytes : Bytes
      @bytes_val
    end

    def to_cel_value : CelValue
      case @type
      when .bool?   then CelBool.new(@bool_val)
      when .int?    then CelInt.new(@i64_val)
      when .u_int?  then CelUInt.new(@u64_val)
      when .float?  then CelDouble.new(@f64_val)
      when .string? then CelString.new(@string_val)
      when .null?   then CelNull.new
      when .bytes?  then CelBytes.new(@bytes_val)
      else
        raise ExecutionError.new(
          ExecutionErrorKind::UnsupportedTargetType,
          "Cannot convert #{@type} to CelValue (not yet supported)"
        )
      end
    end

    def ==(other : Value) : Bool
      return false unless @type == other.@type
      case @type
      when .int?    then @i64_val == other.@i64_val
      when .u_int?  then @u64_val == other.@u64_val
      when .float?  then @f64_val == other.@f64_val
      when .string? then @string_val == other.@string_val
      when .bool?   then @bool_val == other.@bool_val
      when .bytes?  then @bytes_val == other.@bytes_val
      when .null?   then true
      else
        false
      end
    end
  end
end
