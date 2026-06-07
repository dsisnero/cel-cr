module Cel
  class CelInt < CelValue
    include Comparable(CelInt)

    getter inner : Int64

    def initialize(@inner : Int64)
    end

    def into_inner : Int64
      @inner
    end

    def get_type : CelType
      INT_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelInt) && @inner == other.inner
    end

    def <=>(other : CelInt) : Int32
      @inner <=> other.inner
    end

    def ==(other : CelInt) : Bool
      @inner == other.inner
    end
  end
end
