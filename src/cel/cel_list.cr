module Cel
  class CelList < CelValue
    getter inner : Array(CelValue)

    def initialize(@inner : Array(CelValue) = [] of CelValue)
    end

    def into_inner : Array(CelValue)
      @inner
    end

    def size : Int32
      @inner.size
    end

    def empty? : Bool
      @inner.empty?
    end

    def [](index : Int32) : CelValue
      @inner[index]
    end

    def []?(index : Int32) : CelValue?
      @inner[index]?
    end

    def get_type : CelType
      LIST_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelList) && @inner == other.inner
    end
  end
end
