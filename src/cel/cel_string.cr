module Cel
  class CelString < CelValue
    include Comparable(CelString)

    getter inner : ::String

    def initialize(@inner : ::String)
    end

    def into_inner : ::String
      @inner
    end

    def get_type : CelType
      STRING_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelString) && @inner == other.inner
    end

    def <=>(other : CelString) : Int32
      @inner <=> other.inner
    end

    def ==(other : CelString) : Bool
      @inner == other.inner
    end
  end
end
