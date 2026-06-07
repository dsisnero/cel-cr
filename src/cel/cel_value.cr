module Cel
  abstract class CelValue
    abstract def get_type : CelType
    abstract def equals(other : CelValue) : Bool
  end
end
