module Cel
  class CelUInt < CelValue
    include Comparable(CelUInt)

    getter inner : UInt64

    def initialize(@inner : UInt64)
    end

    def into_inner : UInt64
      @inner
    end

    def get_type : CelType
      UINT_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelUInt) && @inner == other.inner
    end

    def <=>(other : CelUInt) : Int32
      @inner <=> other.inner
    end

    def ==(other : CelUInt) : Bool
      @inner == other.inner
    end
  end
end
