module Cel
  module AST
    class Ast
      property expr : IdedExpr

      def initialize(@expr : IdedExpr)
      end
    end

    enum ExprKind
      Unspecified
      Call
      Comprehension
      Ident
      List
      Literal
      Map
      Select
      Struct
    end

    enum LiteralValueKind
      Boolean
      Bytes
      Double
      Int
      Null
      String
      UInt
    end

    class IdedExpr
      property id : UInt64
      property expr : Expr

      def initialize(@id : UInt64 = 0_u64, @expr : Expr = Expr.new)
      end
    end

    class Expr
      property kind : ExprKind
      property ident : ::String?
      property call : CallExpr?
      property comprehension : ComprehensionExpr?
      property list : ListExpr?
      property literal : LiteralValue?
      property map : MapExpr?
      property select : SelectExpr?
      property struct : StructExpr?

      def self.ident(name : ::String) : Expr
        new(kind: ExprKind::Ident, ident: name)
      end

      def self.literal(value : LiteralValue) : Expr
        new(kind: ExprKind::Literal, literal: value)
      end

      def self.call(call : CallExpr) : Expr
        new(kind: ExprKind::Call, call: call)
      end

      def self.list(list : ListExpr) : Expr
        new(kind: ExprKind::List, list: list)
      end

      def self.map(map : MapExpr) : Expr
        new(kind: ExprKind::Map, map: map)
      end

      def self.select(sel : SelectExpr) : Expr
        new(kind: ExprKind::Select, select: sel)
      end

      def self.struct(strukt : StructExpr) : Expr
        new(kind: ExprKind::Struct, struct: strukt)
      end

      def self.comprehension(comp : ComprehensionExpr) : Expr
        new(kind: ExprKind::Comprehension, comprehension: comp)
      end

      def initialize(
        @kind : ExprKind = ExprKind::Unspecified,
        @ident : ::String? = nil,
        @call : CallExpr? = nil,
        @comprehension : ComprehensionExpr? = nil,
        @list : ListExpr? = nil,
        @literal : LiteralValue? = nil,
        @map : MapExpr? = nil,
        @select : SelectExpr? = nil,
        @struct : StructExpr? = nil,
      )
      end

      def ==(other : Expr)
        @kind == other.kind &&
          @ident == other.ident &&
          @call == other.call &&
          @comprehension == other.comprehension &&
          @list == other.list &&
          @literal == other.literal &&
          @map == other.map &&
          @select == other.select &&
          @struct == other.struct
      end
    end

    struct LiteralValue
      property kind : LiteralValueKind
      property bool_val : CelBool?
      property bytes_val : CelBytes?
      property double_val : CelDouble?
      property int_val : CelInt?
      property string_val : CelString?
      property uint_val : CelUInt?

      def self.boolean(val : CelBool) : LiteralValue
        new(kind: LiteralValueKind::Boolean, bool_val: val)
      end

      def self.bytes(val : CelBytes) : LiteralValue
        new(kind: LiteralValueKind::Bytes, bytes_val: val)
      end

      def self.double(val : CelDouble) : LiteralValue
        new(kind: LiteralValueKind::Double, double_val: val)
      end

      def self.int(val : CelInt) : LiteralValue
        new(kind: LiteralValueKind::Int, int_val: val)
      end

      def self.null : LiteralValue
        new(kind: LiteralValueKind::Null)
      end

      def self.string(val : CelString) : LiteralValue
        new(kind: LiteralValueKind::String, string_val: val)
      end

      def self.uint(val : CelUInt) : LiteralValue
        new(kind: LiteralValueKind::UInt, uint_val: val)
      end

      def initialize(
        @kind : LiteralValueKind = LiteralValueKind::Null,
        @bool_val : CelBool? = nil,
        @bytes_val : CelBytes? = nil,
        @double_val : CelDouble? = nil,
        @int_val : CelInt? = nil,
        @string_val : CelString? = nil,
        @uint_val : CelUInt? = nil,
      )
      end

      def to_val : CelValue
        case @kind
        in .boolean? then @bool_val.not_nil!
        in .bytes?   then @bytes_val.not_nil!
        in .double?  then @double_val.not_nil!
        in .int?     then @int_val.not_nil!
        in .null?    then CelNull.new
        in .string?  then @string_val.not_nil!
        in .u_int?   then @uint_val.not_nil!
        end
      end

      def ==(other : LiteralValue)
        @kind == other.kind &&
          @bool_val == other.bool_val &&
          @bytes_val == other.bytes_val &&
          @double_val == other.double_val &&
          @int_val == other.int_val &&
          @string_val == other.string_val &&
          @uint_val == other.uint_val
      end
    end

    class CallExpr
      property func_name : ::String
      property target : IdedExpr?
      property args : Array(IdedExpr)

      def initialize(@func_name : ::String, @target : IdedExpr? = nil, @args : Array(IdedExpr) = [] of IdedExpr)
      end

      def ==(other : CallExpr)
        @func_name == other.func_name && @target == other.target && @args == other.args
      end
    end

    class SelectExpr
      property operand : IdedExpr
      property field : ::String
      property test : Bool

      def initialize(@operand : IdedExpr, @field : ::String, @test : Bool = false)
      end

      def ==(other : SelectExpr)
        @operand == other.operand && @field == other.field && @test == other.test
      end
    end

    class StructExpr
      property type_name : ::String
      property entries : Array(IdedEntryExpr)

      def initialize(@type_name : ::String, @entries : Array(IdedEntryExpr) = [] of IdedEntryExpr)
      end

      def ==(other : StructExpr)
        @type_name == other.type_name && @entries == other.entries
      end
    end

    class MapExpr
      property entries : Array(IdedEntryExpr)

      def initialize(@entries : Array(IdedEntryExpr) = [] of IdedEntryExpr)
      end

      def ==(other : MapExpr)
        @entries == other.entries
      end
    end

    class ListExpr
      property elements : Array(IdedExpr)
      property optional_indices : Array(Int32)

      def self.of(elements : Array(IdedExpr)) : ListExpr
        new(elements, [] of Int32)
      end

      def initialize(@elements : Array(IdedExpr), @optional_indices : Array(Int32) = [] of Int32)
      end

      def ==(other : ListExpr)
        @elements == other.elements && @optional_indices == other.optional_indices
      end
    end

    class StructFieldExpr
      property field : ::String
      property value : IdedExpr
      property optional : Bool

      def initialize(@field : ::String, @value : IdedExpr, @optional : Bool = false)
      end

      def ==(other : StructFieldExpr)
        @field == other.field && @value == other.value && @optional == other.optional
      end
    end

    class MapEntryExpr
      property key : IdedExpr
      property value : IdedExpr
      property optional : Bool

      def initialize(@key : IdedExpr, @value : IdedExpr, @optional : Bool = false)
      end

      def ==(other : MapEntryExpr)
        @key == other.key && @value == other.value && @optional == other.optional
      end
    end

    class IdedEntryExpr
      property id : UInt64
      property expr : EntryExpr

      def initialize(@id : UInt64, @expr : EntryExpr)
      end

      def ==(other : IdedEntryExpr)
        @id == other.id && @expr == other.expr
      end
    end

    enum EntryExprKind
      StructField
      MapEntry
    end

    class EntryExpr
      property kind : EntryExprKind
      property struct_field : StructFieldExpr?
      property map_entry : MapEntryExpr?

      def self.struct_field(field : StructFieldExpr) : EntryExpr
        new(kind: EntryExprKind::StructField, struct_field: field)
      end

      def self.map_entry(entry : MapEntryExpr) : EntryExpr
        new(kind: EntryExprKind::MapEntry, map_entry: entry)
      end

      def initialize(
        @kind : EntryExprKind = EntryExprKind::MapEntry,
        @struct_field : StructFieldExpr? = nil,
        @map_entry : MapEntryExpr? = nil,
      )
      end

      def ==(other : EntryExpr)
        @kind == other.kind &&
          @struct_field == other.struct_field &&
          @map_entry == other.map_entry
      end
    end

    class ComprehensionExpr
      property iter_range : IdedExpr
      property iter_var : ::String
      property iter_var2 : ::String?
      property accu_var : ::String
      property accu_init : IdedExpr
      property loop_cond : IdedExpr
      property loop_step : IdedExpr
      property result : IdedExpr

      def initialize(
        @iter_range : IdedExpr,
        @iter_var : ::String,
        @accu_var : ::String,
        @accu_init : IdedExpr,
        @loop_cond : IdedExpr,
        @loop_step : IdedExpr,
        @result : IdedExpr,
        @iter_var2 : ::String? = nil,
      )
      end

      def ==(other : ComprehensionExpr)
        @iter_range == other.iter_range &&
          @iter_var == other.iter_var &&
          @iter_var2 == other.iter_var2 &&
          @accu_var == other.accu_var &&
          @accu_init == other.accu_init &&
          @loop_cond == other.loop_cond &&
          @loop_step == other.loop_step &&
          @result == other.result
      end
    end

    struct OffsetRange
      property start : UInt32
      property stop : UInt32

      def initialize(@start : UInt32 = 0_u32, @stop : UInt32 = 0_u32)
      end

      def ==(other : OffsetRange)
        @start == other.start && @stop == other.stop
      end
    end

    class SourceInfo
      property source : ::String
      @offsets : Hash(UInt64, OffsetRange)

      def initialize(@source : ::String = "")
        @offsets = {} of UInt64 => OffsetRange
      end

      def add_offset(id : UInt64, start : UInt32, stop : UInt32)
        @offsets[id] = OffsetRange.new(start, stop)
      end

      def offset_for(id : UInt64) : {UInt32, UInt32}?
        range = @offsets[id]?
        range.try { |rng| {rng.start, rng.stop} }
      end

      def pos_for(id : UInt64) : {Int64, Int64}?
        return nil unless offset = offset_for(id)
        start = offset[0].to_i64
        offset_acc = 0_i64
        line = 0_i64
        lines = @source.split('\n')
        lines.each_with_index do |line_str, idx|
          line += 1
          line_len = line_str.bytesize.to_i64 + (idx < lines.size - 1 ? 1_i64 : 0_i64)
          offset_acc += line_len
          if start < offset_acc
            return {line, start + line_len - offset_acc + 1}
          end
        end
        nil
      end

      def snippet(line : Int64) : ::String?
        lines = @source.lines
        lines[line]? if line >= 0
      end
    end
  end
end
