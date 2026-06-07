module Cel
  class CelOptional < CelValue
    @value : CelValue?

    def initialize(@value : CelValue? = nil)
    end

    def self.none : CelOptional
      new(nil)
    end

    def self.of(value : CelValue) : CelOptional
      new(value)
    end

    def inner? : CelValue?
      @value
    end

    def option : CelValue?
      @value
    end

    def map(& : CelValue -> CelValue) : CelOptional
      if val = @value
        CelOptional.of(yield val)
      else
        CelOptional.none
      end
    end

    def get_type : CelType
      OPTIONAL_TYPE
    end

    def equals(other : CelValue) : Bool
      false
    end
  end
end
