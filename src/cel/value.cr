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

  class Value
    getter type : ValueType
    getter i64_val : Int64
    getter u64_val : UInt64
    getter f64_val : Float64
    getter string_val : String
    getter bool_val : Bool
    getter bytes_val : Bytes
    getter list_elements : Array(Value)?
    getter map_entries : Hash(String, Value)?
    getter duration_val : Time::Span?
    getter timestamp_val : Time?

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

    def self.list(vals : Array(Value)) : Value
      new(ValueType::List, list_elements: vals)
    end

    def self.map(entries : Hash(String, Value)) : Value
      new(ValueType::Map, map_entries: entries)
    end

    def self.duration(span : Time::Span) : Value
      new(ValueType::Duration, duration_val: span)
    end

    def self.timestamp(time : Time) : Value
      new(ValueType::Timestamp, timestamp_val: time)
    end

    def initialize(
      @type : ValueType = ValueType::Null,
      @i64_val : Int64 = 0_i64,
      @u64_val : UInt64 = 0_u64,
      @f64_val : Float64 = 0.0,
      @string_val : String = "",
      @bool_val : Bool = false,
      @bytes_val : Bytes = Bytes.empty,
      @list_elements : Array(Value)? = nil,
      @map_entries : Hash(String, Value)? = nil,
      @duration_val : Time::Span? = nil,
      @timestamp_val : Time? = nil,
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

    def to_json : String
      String.build { |io| to_json(io) }
    end

    def to_json(io : IO) : Nil
      case @type
      when .null?   then io << "null"
      when .bool?   then io << @bool_val
      when .int?    then io << @i64_val
      when .u_int?  then io << @u64_val
      when .float?  then io << @f64_val
      when .string? then @string_val.inspect(io)
      when .bytes?
        encoded = Base64.strict_encode(@bytes_val)
        io << '"' << encoded << '"'
      when .list?
        io << "["
        if elems = @list_elements
          elems.each_with_index do |e, i|
            io << "," if i > 0
            e.to_json(io)
          end
        end
        io << "]"
      when .map?
        io << "{"
        if entries = @map_entries
          entries.each_with_index do |(k, v), i|
            io << "," if i > 0
            k.inspect(io)
            io << ":"
            v.to_json(io)
          end
        end
        io << "}"
      when .duration?
        if span = @duration_val
          io << span.total_nanoseconds
        else
          io << "0"
        end
      when .timestamp?
        if time = @timestamp_val
          io << '"' << time.to_rfc3339 << '"'
        else
          io << "null"
        end
      else
        raise ExecutionError.new(ExecutionErrorKind::NoSuchOverload, "Cannot convert #{@type} to JSON")
      end
    end

    def to_s(io : IO) : Nil
      case @type
      when .int?    then io << @i64_val
      when .u_int?  then io << @u64_val
      when .float?  then io << @f64_val
      when .string? then io << @string_val.inspect
      when .bool?   then io << @bool_val
      when .null?   then io << "null"
      when .bytes?  then io << "Bytes"
      when .list?
        io << "["
        if elems = @list_elements
          elems.each_with_index do |e, i|
            io << ", " if i > 0
            e.to_s(io)
          end
        end
        io << "]"
      when .map?
        io << "{"
        if entries = @map_entries
          entries.each_with_index do |(k, v), i|
            io << ", " if i > 0
            io << k.inspect << ": "
            v.to_s(io)
          end
        end
        io << "}"
      when .duration?
        if span = @duration_val
          Duration.format(span, io)
        else
          io << "0s"
        end
      when .timestamp?
        if time = @timestamp_val
          time.to_rfc3339(io)
        else
          io << "null"
        end
      else
        io << @type.to_s
      end
    end

    def ==(other : Value) : Bool
      return same_type_eq(other) if @type == other.@type

      # Cross-type numeric equality
      case {@type, other.@type}
      when {ValueType::Int, ValueType::UInt}
        return false if @i64_val < 0
        @i64_val.to_u64 == other.@u64_val
      when {ValueType::Int, ValueType::Float}
        @i64_val.to_f64 == other.@f64_val
      when {ValueType::UInt, ValueType::Int}
        return false if other.@i64_val < 0
        @u64_val == other.@i64_val.to_u64
      when {ValueType::UInt, ValueType::Float}
        @u64_val.to_f64 == other.@f64_val
      when {ValueType::Float, ValueType::Int}
        @f64_val == other.@i64_val.to_f64
      when {ValueType::Float, ValueType::UInt}
        @f64_val == other.@u64_val.to_f64
      else
        false
      end
    end

    def <=>(other : Value) : Int32?
      return same_type_cmp(other) if @type == other.@type

      case {@type, other.@type}
      when {ValueType::Int, ValueType::UInt}
        return -1 if @i64_val < 0
        @i64_val.to_u64 <=> other.@u64_val
      when {ValueType::Int, ValueType::Float}
        @i64_val.to_f64 <=> other.@f64_val
      when {ValueType::UInt, ValueType::Int}
        return 1 if other.@i64_val < 0
        @u64_val <=> other.@i64_val.to_u64
      when {ValueType::UInt, ValueType::Float}
        @u64_val.to_f64 <=> other.@f64_val
      when {ValueType::Float, ValueType::Int}
        @f64_val <=> other.@i64_val.to_f64
      when {ValueType::Float, ValueType::UInt}
        @f64_val <=> other.@u64_val.to_f64
      else
        nil
      end
    end

    def is_zero? : Bool
      case @type
      when .int?    then @i64_val == 0
      when .u_int?  then @u64_val == 0
      when .float?  then @f64_val == 0.0
      when .string? then @string_val.empty?
      when .bool?   then !@bool_val
      when .null?   then true
      when .bytes?  then @bytes_val.empty?
      else
        false
      end
    end

    def add(other : Value) : Value
      case {@type, other.@type}
      when {ValueType::Int, ValueType::Int}
        Value.int(checked_i64_op("add", @i64_val, other.@i64_val) { |a, b| a &+ b })
      when {ValueType::UInt, ValueType::UInt}
        Value.uint(checked_u64_op("add", @u64_val, other.@u64_val) { |a, b| a &+ b })
      when {ValueType::Float, ValueType::Float}
        Value.float(@f64_val + other.@f64_val)
      when {ValueType::String, ValueType::String}
        Value.string(@string_val + other.@string_val)
      when {ValueType::List, ValueType::List}
        my_elems = @list_elements || [] of Value
        other_elems = other.list_elements || [] of Value
        Value.list(my_elems + other_elems)
      when {ValueType::Timestamp, ValueType::Duration}
        if t = @timestamp_val
          Value.timestamp(t + (other.duration_val || Time::Span.new))
        else
          raise ExecutionError.unsupported_binary_operator("add", self, other)
        end
      when {ValueType::Duration, ValueType::Timestamp}
        if t = other.timestamp_val
          Value.timestamp(t + (@duration_val || Time::Span.new))
        else
          raise ExecutionError.unsupported_binary_operator("add", self, other)
        end
        # Cross-type numeric promotion
      when {ValueType::Int, ValueType::Float}
        Value.float(@i64_val.to_f64 + other.@f64_val)
      when {ValueType::Float, ValueType::Int}
        Value.float(@f64_val + other.@i64_val.to_f64)
      when {ValueType::Int, ValueType::UInt}
        if @i64_val < 0
          Value.int(@i64_val &+ other.@u64_val.to_i64)
        else
          Value.uint(@i64_val.to_u64 &+ other.@u64_val)
        end
      when {ValueType::UInt, ValueType::Int}
        if other.@i64_val < 0
          Value.int(@u64_val.to_i64 &+ other.@i64_val)
        else
          Value.uint(@u64_val &+ other.@i64_val.to_u64)
        end
      else
        raise ExecutionError.unsupported_binary_operator("add", self, other)
      end
    end

    def sub(other : Value) : Value
      case {@type, other.@type}
      when {ValueType::Int, ValueType::Int}
        Value.int(checked_i64_op("sub", @i64_val, other.@i64_val) { |a, b| a &- b })
      when {ValueType::UInt, ValueType::UInt}
        Value.uint(checked_u64_op("sub", @u64_val, other.@u64_val) { |a, b| a &- b })
      when {ValueType::Float, ValueType::Float}
        Value.float(@f64_val - other.@f64_val)
      when {ValueType::Int, ValueType::Float}
        Value.float(@i64_val.to_f64 - other.@f64_val)
      when {ValueType::Float, ValueType::Int}
        Value.float(@f64_val - other.@i64_val.to_f64)
      when {ValueType::Timestamp, ValueType::Duration}
        if t = @timestamp_val
          Value.timestamp(t - (other.duration_val || Time::Span.new))
        else
          raise ExecutionError.unsupported_binary_operator("sub", self, other)
        end
      when {ValueType::Timestamp, ValueType::Timestamp}
        a = @timestamp_val || Time.utc
        b = other.timestamp_val || Time.utc
        Value.duration(a - b)
      when {ValueType::Duration, ValueType::Duration}
        a = @duration_val || Time::Span.new
        b = other.duration_val || Time::Span.new
        Value.duration(a - b)
      else
        raise ExecutionError.unsupported_binary_operator("sub", self, other)
      end
    end

    def mul(other : Value) : Value
      case {@type, other.@type}
      when {ValueType::Int, ValueType::Int}
        Value.int(checked_i64_op("mul", @i64_val, other.@i64_val) { |a, b| a &* b })
      when {ValueType::UInt, ValueType::UInt}
        Value.uint(checked_u64_op("mul", @u64_val, other.@u64_val) { |a, b| a &* b })
      when {ValueType::Float, ValueType::Float}
        Value.float(@f64_val * other.@f64_val)
      when {ValueType::Int, ValueType::Float}
        Value.float(@i64_val.to_f64 * other.@f64_val)
      when {ValueType::Float, ValueType::Int}
        Value.float(@f64_val * other.@i64_val.to_f64)
      else
        raise ExecutionError.unsupported_binary_operator("mul", self, other)
      end
    end

    def div(other : Value) : Value
      case {@type, other.@type}
      when {ValueType::Int, ValueType::Int}
        if other.@i64_val == 0
          raise ExecutionError.division_by_zero(@i64_val.to_s)
        end
        Value.int(@i64_val // other.@i64_val)
      when {ValueType::UInt, ValueType::UInt}
        if other.@u64_val == 0
          raise ExecutionError.division_by_zero(@u64_val.to_s)
        end
        Value.uint(@u64_val // other.@u64_val)
      when {ValueType::Float, ValueType::Float}
        Value.float(@f64_val / other.@f64_val)
      when {ValueType::Int, ValueType::Float}
        Value.float(@i64_val.to_f64 / other.@f64_val)
      when {ValueType::Float, ValueType::Int}
        if other.@i64_val == 0
          raise ExecutionError.division_by_zero(@f64_val.to_s)
        end
        Value.float(@f64_val / other.@i64_val.to_f64)
      else
        raise ExecutionError.unsupported_binary_operator("div", self, other)
      end
    end

    def rem(other : Value) : Value
      case {@type, other.@type}
      when {ValueType::Int, ValueType::Int}
        if other.@i64_val == 0
          raise ExecutionError.remainder_by_zero(@i64_val.to_s)
        end
        Value.int(@i64_val % other.@i64_val)
      when {ValueType::UInt, ValueType::UInt}
        if other.@u64_val == 0
          raise ExecutionError.remainder_by_zero(@u64_val.to_s)
        end
        Value.uint(@u64_val % other.@u64_val)
      else
        raise ExecutionError.unsupported_binary_operator("rem", self, other)
      end
    end

    private def same_type_eq(other : Value) : Bool
      case @type
      when .int?    then @i64_val == other.@i64_val
      when .u_int?  then @u64_val == other.@u64_val
      when .float?  then @f64_val == other.@f64_val
      when .string? then @string_val == other.@string_val
      when .bool?   then @bool_val == other.@bool_val
      when .bytes?  then @bytes_val == other.@bytes_val
      when .null?   then true
      when .duration?
        (@duration_val || Time::Span.new) == (other.duration_val || Time::Span.new)
      when .timestamp?
        (@timestamp_val || Time.utc) == (other.timestamp_val || Time.utc)
      else
        false
      end
    end

    private def same_type_cmp(other : Value) : Int32?
      case @type
      when .int?    then @i64_val <=> other.@i64_val
      when .u_int?  then @u64_val <=> other.@u64_val
      when .float?  then @f64_val <=> other.@f64_val
      when .string? then @string_val <=> other.@string_val
      when .bool?   then @bool_val.to_unsafe <=> other.@bool_val.to_unsafe
      when .null?   then 0
      when .duration?
        a = @duration_val || Time::Span.new
        b = other.duration_val || Time::Span.new
        a <=> b
      when .timestamp?
        a = @timestamp_val || Time.utc
        b = other.timestamp_val || Time.utc
        a <=> b
      else
        nil
      end
    end

    private def checked_i64_op(op : String, a : Int64, b : Int64, & : Int64, Int64 -> Int64) : Int64
      yield a, b
    rescue ex : OverflowError
      raise ExecutionError.overflow(op, a.to_s, b.to_s)
    end

    private def checked_u64_op(op : String, a : UInt64, b : UInt64, & : UInt64, UInt64 -> UInt64) : UInt64
      yield a, b
    rescue ex : OverflowError
      raise ExecutionError.overflow(op, a.to_s, b.to_s)
    end
  end
end
