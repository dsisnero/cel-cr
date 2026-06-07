module Cel
  class CelBool < CelValue
    include Comparable(CelBool)

    getter inner : Bool

    def initialize(@inner : Bool)
    end

    def into_inner : Bool
      @inner
    end

    def negate : CelBool
      CelBool.new(!@inner)
    end

    def get_type : CelType
      BOOL_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelBool) && @inner == other.inner
    end

    def <=>(other : CelBool) : Int32
      @inner.to_unsafe <=> other.inner.to_unsafe
    end

    def ==(other : CelBool) : Bool
      @inner == other.inner
    end
  end
end
