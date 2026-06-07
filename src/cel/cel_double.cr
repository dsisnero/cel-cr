module Cel
  class CelDouble < CelValue
    getter inner : Float64

    def initialize(@inner : Float64)
    end

    def into_inner : Float64
      @inner
    end

    def negate : CelDouble
      CelDouble.new(-@inner)
    end

    def get_type : CelType
      DOUBLE_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelDouble) && @inner == other.inner
    end

    def <=>(other : CelDouble) : Int32
      a, b = @inner, other.inner
      return 0 if a == b
      return -1 if a < b
      1
    end

    def ==(other : CelDouble) : Bool
      @inner == other.inner
    end
  end
end
