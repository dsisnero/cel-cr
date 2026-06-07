module Cel
  class CelNull < CelValue
    def get_type : CelType
      NULL_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelNull)
    end
  end
end
