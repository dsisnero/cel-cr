module Cel
  module StringParser
    # Unescape a CEL string literal. Handles common escape sequences.
    def self.unescape(raw : String) : String
      return raw unless raw.includes?('\\')
      result = String.build(raw.bytesize) do |io|
        i = 0
        while i < raw.bytesize
          byte = raw.to_unsafe[i]
          if byte == '\\'.ord && i + 1 < raw.bytesize
            i += 1
            case raw.to_unsafe[i].unsafe_chr
            when 'n'  then io << '\n'
            when 't'  then io << '\t'
            when 'r'  then io << '\r'
            when 'f'  then io << '\f'
            when '\\' then io << '\\'
            when '"'  then io << '"'
            when '\'' then io << '\''
            when '`'  then io << '`'
            when 'x'
              if i + 2 < raw.bytesize
                hex = raw[i + 1, 2]
                io << hex.to_u8(base: 16).unsafe_chr
                i += 2
              else
                io << '\\'
              end
            when 'u'
              if i + 4 < raw.bytesize
                hex = raw[i + 1, 4]
                codepoint = hex.to_u32(base: 16)
                io << codepoint.unsafe_chr
                i += 4
              else
                io << '\\'
              end
            else
              io << '\\'
              io << raw.to_unsafe[i].unsafe_chr
            end
          else
            io.write_byte(byte)
          end
          i += 1
        end
      end
      result
    end
  end
end
