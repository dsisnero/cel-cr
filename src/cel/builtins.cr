module Cel
  module Builtins
    alias Func = Value, Value? -> Value

    def self.size(target : Value, arg : Value?) : Value
      size_val = target.type_of == ValueType::Null ? (arg || Value.null) : target
      count = case size_val.type_of
              when ValueType::String then size_val.as_string.size
              when ValueType::Bytes  then size_val.as_bytes.size
              when ValueType::List   then (size_val.list_elements || [] of Value).size
              when ValueType::Map    then (size_val.map_entries || {} of String => Value).size
              else
                raise ExecutionError.function_error("size", "cannot determine size of #{size_val.type_of}")
              end
      Value.int(count.to_i64)
    end

    def self.matches(target : Value, arg : Value?) : Value
      str = target.as_string
      pattern = arg.try(&.as_string) || ""
      result = !!(str =~ Regex.new(pattern))
      Value.bool(result)
    rescue ex
      raise ExecutionError.function_error("matches", ex.message || "invalid regex")
    end

    def self.duration(target : Value, arg : Value?) : Value
      s = (target.type_of == ValueType::String) ? target.as_string : arg.try(&.as_string) || ""
      span = Duration.parse(s)
      raise ExecutionError.function_error("duration", "invalid duration: #{s}") if span.nil?
      Value.duration(span)
    end

    def self.timestamp(target : Value, arg : Value?) : Value
      s = (target.type_of == ValueType::String) ? target.as_string : arg.try(&.as_string) || ""
      begin
        time = Time.parse_rfc3339(s)
        Value.timestamp(time)
      rescue ex
        raise ExecutionError.function_error("timestamp", ex.message || "invalid timestamp: #{s}")
      end
    end

    def self.optional_of(target : Value, arg : Value?) : Value
      val = arg || target
      val
    end

    def self.optional_of_non_zero_value(target : Value, arg : Value?) : Value
      val = arg || target
      val.is_zero? ? Value.null : val
    end

    def self.optional_none(target : Value, arg : Value?) : Value
      Value.null
    end

    def self.optional_has_value(target : Value, arg : Value?) : Value
      val = target.type_of == ValueType::Null ? (arg || Value.null) : target
      Value.bool(val.type_of != ValueType::Null)
    end

    def self.optional_value(target : Value, arg : Value?) : Value
      val = target.type_of == ValueType::Null ? (arg || Value.null) : target
      val
    end

    def self.optional_or(target : Value, arg : Value?) : Value
      return target unless target.type_of == ValueType::Null
      arg || Value.null
    end

    def self.optional_or_value(target : Value, arg : Value?) : Value
      return target unless target.type_of == ValueType::Null
      arg || Value.null
    end

    # Timestamp accessors
    def self.timestamp_field(target : Value, arg : Value?, field : String) : Value
      time = case target.type_of
             when ValueType::Timestamp then target.timestamp_val
             when ValueType::Duration  then return Value.int(0_i64)
             else
               raise ExecutionError.function_error(field, "expected timestamp or duration")
             end
      raise ExecutionError.function_error(field, "no timestamp value") unless time

      result = case field
               when "getFullYear"     then time.year
               when "getMonth"        then time.month
               when "getDate"         then time.day
               when "getDayOfWeek"    then time.day_of_week.value
               when "getDayOfMonth"   then time.day
               when "getDayOfYear"    then time.day_of_year
               when "getHours"        then time.hour
               when "getMinutes"      then time.minute
               when "getSeconds"      then time.second
               when "getMilliseconds" then time.millisecond
               else
                 raise ExecutionError.function_error(field, "unknown field")
               end
      Value.int(result.to_i64)
    end

    def self.max(target : Value, arg : Value?) : Value
      a = target.type_of == ValueType::Null ? arg : target
      b = arg
      if a.nil? || b.nil?
        raise ExecutionError.function_error("max", "requires two arguments")
      end
      cmp = a <=> b
      Value.int(cmp == -1 ? b.as_i64 : a.as_i64)
    end

    def self.max_v(args : Array(Value)) : Value
      return Value.null if args.empty?
      if args[0].type_of == ValueType::List
        elems = args[0].list_elements || [] of Value
        return Value.null if elems.empty?
        result = elems[0]
        elems[1..].each do |v|
          cmp = result <=> v
          result = v if cmp == -1
        end
        return result
      end
      result = args[0]
      args[1..].each do |v|
        cmp = result <=> v
        result = v if cmp == -1
      end
      result
    end

    def self.min_v(args : Array(Value)) : Value
      return Value.null if args.empty?
      if args[0].type_of == ValueType::List
        elems = args[0].list_elements || [] of Value
        return Value.null if elems.empty?
        result = elems[0]
        elems[1..].each do |v|
          cmp = result <=> v
          result = v if cmp == 1
        end
        return result
      end
      result = args[0]
      args[1..].each do |v|
        cmp = result <=> v
        result = v if cmp == 1
      end
      result
    end

    def self.min(target : Value, arg : Value?) : Value
      a = target.type_of == ValueType::Null ? arg : target
      b = arg
      if a.nil? || b.nil?
        raise ExecutionError.function_error("min", "requires two arguments")
      end
      cmp = a <=> b
      Value.int(cmp == -1 ? a.as_i64 : b.as_i64)
    end

    def self.contains(target : Value, arg : Value?) : Value
      return Value.bool(false) if arg.nil?
      val = target.type_of == ValueType::Null ? (arg || Value.null) : target
      result = case val.type_of
               when ValueType::String
                 val.as_string.includes?(arg.as_string)
               when ValueType::Bytes
                 target_bytes = val.as_bytes
                 arg_bytes = arg.as_bytes
                 target_bytes.each_cons(arg_bytes.size).any? { |win| win == arg_bytes }
               when ValueType::List
                 if elems = val.list_elements
                   elems.any? { |e| e == arg }
                 else
                   false
                 end
               when ValueType::Map
                 if entries = val.map_entries
                   entries.has_key?(arg.as_string)
                 else
                   false
                 end
               else
                 false
               end
      Value.bool(result)
    end

    def self.starts_with(target : Value, arg : Value?) : Value
      return Value.bool(false) if arg.nil?
      str = target.type_of == ValueType::Null ? (arg.try(&.as_string) || "") : target.as_string
      Value.bool(str.starts_with?(arg.as_string))
    end

    def self.ends_with(target : Value, arg : Value?) : Value
      return Value.bool(false) if arg.nil?
      str = target.type_of == ValueType::Null ? (arg.try(&.as_string) || "") : target.as_string
      Value.bool(str.ends_with?(arg.as_string))
    end

    def self.string_convert(target : Value, arg : Value?) : Value
      val = target.type_of == ValueType::Null ? (arg || Value.null) : target
      Value.string(val.to_s)
    end

    def self.int_convert(target : Value, arg : Value?) : Value
      val = target
      i = case val.type_of
          when ValueType::String then val.as_string.to_i64
          when ValueType::Int    then val.as_i64
          when ValueType::UInt   then val.as_u64.to_i64
          when ValueType::Float  then val.as_f64.to_i64
          when ValueType::Bool   then (val.as_bool ? 1_i64 : 0_i64)
          else
            raise ExecutionError.function_error("int", "cannot convert to int")
          end
      Value.int(i)
    end

    def self.uint_convert(target : Value, arg : Value?) : Value
      val = target
      u = case val.type_of
          when ValueType::String then val.as_string.to_u64
          when ValueType::Int    then val.as_i64.to_u64
          when ValueType::UInt   then val.as_u64
          when ValueType::Float  then val.as_f64.to_u64
          else
            raise ExecutionError.function_error("uint", "cannot convert to uint")
          end
      Value.uint(u)
    end

    def self.double_convert(target : Value, arg : Value?) : Value
      val = target.type_of == ValueType::Null ? (arg || Value.null) : target
      f = case val.type_of
          when ValueType::String
            s = val.as_string
            case s
            when "NaN"                   then Float64::NAN
            when "Infinity", "+Infinity" then Float64::INFINITY
            when "-Infinity"             then -Float64::INFINITY
            else                              s.to_f64
            end
          when ValueType::Int   then val.as_i64.to_f64
          when ValueType::UInt  then val.as_u64.to_f64
          when ValueType::Float then val.as_f64
          else
            raise ExecutionError.function_error("double", "cannot convert to double")
          end
      Value.float(f)
    end

    def self.bytes_convert(target : Value, arg : Value?) : Value
      val = target.type_of == ValueType::Null ? (arg || Value.null) : target
      Value.bytes(case val.type_of
      when ValueType::Bytes  then val.as_bytes
      when ValueType::String then val.as_string.to_slice
      else
        raise ExecutionError.function_error("bytes", "cannot convert to bytes")
      end)
    end

    FUNCTION_REGISTRY = {
      "size"                    => ->size(Value, Value?),
      "contains"                => ->contains(Value, Value?),
      "startsWith"              => ->starts_with(Value, Value?),
      "endsWith"                => ->ends_with(Value, Value?),
      "string"                  => ->string_convert(Value, Value?),
      "int"                     => ->int_convert(Value, Value?),
      "uint"                    => ->uint_convert(Value, Value?),
      "double"                  => ->double_convert(Value, Value?),
      "bytes"                   => ->bytes_convert(Value, Value?),
      "max"                     => ->max(Value, Value?),
      "min"                     => ->min(Value, Value?),
      "matches"                 => ->matches(Value, Value?),
      "duration"                => ->duration(Value, Value?),
      "optional.of"             => ->optional_of(Value, Value?),
      "optional.none"           => ->optional_none(Value, Value?),
      "optional.ofNonZeroValue" => ->optional_of_non_zero_value(Value, Value?),
      "hasValue"                => ->optional_has_value(Value, Value?),
      "value"                   => ->optional_value(Value, Value?),
      "or"                      => ->optional_or(Value, Value?),
      "orValue"                 => ->optional_or_value(Value, Value?),
      "optional.or"             => ->optional_or(Value, Value?),
      "optional.orValue"        => ->optional_or_value(Value, Value?),
      "getFullYear"             => ->(t : Value, a : Value?) { timestamp_field(t, a, "getFullYear") },
      "getMonth"                => ->(t : Value, a : Value?) { timestamp_field(t, a, "getMonth") },
      "getDate"                 => ->(t : Value, a : Value?) { timestamp_field(t, a, "getDate") },
      "getDayOfWeek"            => ->(t : Value, a : Value?) { timestamp_field(t, a, "getDayOfWeek") },
      "getHours"                => ->(t : Value, a : Value?) { timestamp_field(t, a, "getHours") },
      "getMinutes"              => ->(t : Value, a : Value?) { timestamp_field(t, a, "getMinutes") },
      "getSeconds"              => ->(t : Value, a : Value?) { timestamp_field(t, a, "getSeconds") },
      "getMilliseconds"         => ->(t : Value, a : Value?) { timestamp_field(t, a, "getMilliseconds") },
      "getDayOfYear"            => ->(t : Value, a : Value?) { timestamp_field(t, a, "getDayOfYear") },
      "timestamp"               => ->timestamp(Value, Value?),
    }

    def self.dispatch(name : String, target : Value?, arg : Value?) : Value?
      func = FUNCTION_REGISTRY[name]?
      return nil unless func
      func.call(target || Value.null, arg)
    rescue ex : ExecutionError
      raise ex
    rescue ex
      raise ExecutionError.function_error(name, ex.message || "unknown error")
    end
  end
end
