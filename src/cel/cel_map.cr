module Cel
  class CelMap < CelValue
    record Entry, key : CelValue, value : CelValue

    getter inner : Array(Entry)

    def self.of(pairs : Array({CelValue, CelValue})) : CelMap
      entries = pairs.map { |k, v| Entry.new(k, v) }
      new(entries)
    end

    def self.empty : CelMap
      new([] of Entry)
    end

    def initialize(@inner : Array(Entry) = [] of Entry)
    end

    def size : Int32
      @inner.size
    end

    def empty? : Bool
      @inner.empty?
    end

    def each(& : Entry ->) : Nil
      @inner.each { |e| yield e }
    end

    def [](key : CelValue) : CelValue
      @inner.each do |e|
        return e.value if e.key.equals(key)
      end
      raise KeyError.new("Key not found")
    end

    def []?(key : CelValue) : CelValue?
      @inner.each do |e|
        return e.value if e.key.equals(key)
      end
      nil
    end

    def has_key?(key : CelValue) : Bool
      @inner.any?(&.key.equals(key))
    end

    def get_type : CelType
      MAP_TYPE
    end

    def equals(other : CelValue) : Bool
      other.is_a?(CelMap) && @inner == other.inner
    end

    def ==(other : CelMap) : Bool
      @inner == other.inner
    end
  end
end
