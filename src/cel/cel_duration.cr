module Cel
  class CelDuration < CelValue
    getter inner : Time::Span

    def initialize(@inner : Time::Span)
    end

    def into_inner : Time::Span
      @inner
    end

    def get_type : CelType
      DURATION_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelDuration) && @inner == other.inner
    end
  end
end
