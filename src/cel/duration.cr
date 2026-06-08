module Cel
  module Duration
    NANOS_PER_SECOND = 1_000_000_000_i64
    NANOS_PER_MILLI  =     1_000_000_i64
    NANOS_PER_MICRO  =         1_000_i64
    NANOS_PER_MINUTE = 60_i64 * NANOS_PER_SECOND
    NANOS_PER_HOUR   = 60_i64 * NANOS_PER_MINUTE

    def self.parse(input : String) : Time::Span?
      return Time::Span.new if input == "0"

      s = input
      negative = false
      if s.starts_with?('-')
        negative = true
        s = s[1..]
      end

      total_nanos = 0_i64
      scanner = s

      while !scanner.empty?
        # Parse number
        match = scanner.match(/^(\d+(?:\.\d+)?)/)
        return nil unless match
        num_str = match[1]
        num = num_str.to_f64
        scanner = scanner[num_str.size..]

        # Parse unit
        unit_match = scanner.match(/^(h|ms|m|us|s|ns)/)
        return nil unless unit_match
        unit = unit_match[1]
        scanner = scanner[unit.size..]

        nanos = case unit
                when "h"  then (num * NANOS_PER_HOUR).to_i64
                when "m"  then (num * NANOS_PER_MINUTE).to_i64
                when "s"  then (num * NANOS_PER_SECOND).to_i64
                when "ms" then (num * NANOS_PER_MILLI).to_i64
                when "us" then (num * NANOS_PER_MICRO).to_i64
                when "ns" then num.to_i64
                else           return nil
                end
        total_nanos += nanos
      end

      total_nanos = -total_nanos if negative
      Time::Span.new(nanoseconds: total_nanos)
    end

    def self.format(span : Time::Span) : String
      String.build { |io| format(span, io) }
    end

    def self.format(span : Time::Span, io : IO) : Nil
      if span.zero?
        io << "0s"
        return
      end

      total_seconds = span.total_seconds.abs
      hours = (total_seconds / 3600).to_i
      minutes = ((total_seconds % 3600) / 60).to_i
      seconds = (total_seconds % 60).to_i

      io << '-' if span.total_seconds < 0
      parts = [] of String
      parts << "#{hours}h" if hours > 0
      parts << "#{minutes}m" if minutes > 0
      io << parts.join
      io << "#{seconds}s"
    end
  end
end
