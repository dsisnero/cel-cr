module Cel
  abstract class CelValue
    abstract def get_type : CelType
    abstract def equals(other : CelValue) : Bool

    def to_value : Value
      case self
      when CelBool   then Value.bool(self.into_inner)
      when CelInt    then Value.int(self.into_inner)
      when CelUInt   then Value.uint(self.into_inner)
      when CelDouble then Value.float(self.into_inner)
      when CelString then Value.string(self.into_inner)
      when CelNull   then Value.null
      when CelBytes  then Value.bytes(self.into_inner)
      else
        raise ExecutionError.new(ExecutionErrorKind::NoSuchOverload, "Cannot convert #{self.class} to Value")
      end
    end
  end
end
