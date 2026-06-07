module Cel
  class CelBytes < CelValue
    include Comparable(CelBytes)

    getter inner : Bytes

    def initialize(@inner : Bytes)
    end

    def into_inner : Bytes
      @inner
    end

    def get_type : CelType
      BYTES_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelBytes) && @inner == other.inner
    end

    def <=>(other : CelBytes) : Int32
      # Lexicographic comparison
      min_len = {@inner.size, other.inner.size}.min
      min_len.times do |i|
        cmp = @inner[i] <=> other.inner[i]
        return cmp if cmp != 0
      end
      @inner.size <=> other.inner.size
    end

    def ==(other : CelBytes) : Bool
      @inner == other.inner
    end
  end
end
