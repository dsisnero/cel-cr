module Cel
  class CelTimestamp < CelValue
    getter inner : Time

    def initialize(@inner : Time)
    end

    def into_inner : Time
      @inner
    end

    def get_type : CelType
      TIMESTAMP_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelTimestamp) && @inner == other.inner
    end
  end
end
