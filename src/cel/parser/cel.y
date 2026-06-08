/*
 * CEL Parser for lrama.cr
 * Uses Int32 indices to work around Lrama::Runtime::Value union limitation.
 */
%{

require "lrama/runtime"
  require "../../cel-cr"
  require "./helpers"

# Shortcut helpers
def sid(expr : Cel::AST::Expr) : Int32
  node = Cel::AST::IdedExpr.new(Cel::ParserHelpers.alloc_id, expr)
  Cel::ParserHelpers.store(node)
end

def get(idx : Int32) : Cel::AST::IdedExpr
  Cel::ParserHelpers.get(idx)
end

def get(idx : Int64) : Cel::AST::IdedExpr
  Cel::ParserHelpers.get(idx)
end

def get(idx : Lrama::Runtime::Value) : Cel::AST::IdedExpr
  case idx
  when Int32 then Cel::ParserHelpers.get(idx)
  when Int64 then Cel::ParserHelpers.get(idx.to_i32)
  else
    raise "Expected Int32 index, got #{idx.class}: #{idx.inspect}"
  end
end

def set_result(val : Lrama::Runtime::Value)
  case val
  when Int32 then Cel::ParserHelpers.set_result(val)
  when Int64 then Cel::ParserHelpers.set_result(val.to_i32)
  else
    raise "Expected Int32, got #{val.class}"
  end
end
def call_op(op : String, left : Cel::AST::IdedExpr, right : Cel::AST::IdedExpr) : Cel::AST::Expr
  Cel::AST::Expr.call(Cel::AST::CallExpr.new(op, args: [left, right]))
end

def s(val : Lrama::Runtime::Value) : String
  case val
  when String    then val
  when Slice(UInt8) then String.new(val)
  when Int32     then val.to_s
  else val.to_s
  end
end

def binop(op : String, left : Int32 | Int64, right : Int32 | Int64) : Int32
  l = left.is_a?(Int32) ? left : left.to_i32
  r = right.is_a?(Int32) ? right : right.to_i32
  sid(Cel::AST::Expr.call(
    Cel::AST::CallExpr.new(op, args: [get(l), get(r)])
  ))
end

def extract_args(node : Cel::AST::IdedExpr) : Array(Cel::AST::IdedExpr)
  # Args are stored in a ListExpr
  node.expr.list.try(&.elements) || [node]
end

def extract_args_from_list(node : Cel::AST::IdedExpr) : Array(Cel::AST::IdedExpr)
  node.expr.list.try(&.elements) || [] of Cel::AST::IdedExpr
end

def parse_uint(s : String) : UInt64
  s.rchop('u').rchop('U').to_u64(base: 10, prefix: true)
end
%}

%token IDENTIFIER INT_LIT UINT_LIT FLOAT_LIT STRING_LIT BYTES_LIT
%token TRUE_KW FALSE_KW NULL_KW IN_KW
%token LPAREN RPAREN LBRACKET RBRACKET LBRACE RBRACE
%token DOT COMMA COLON
%token QUESTION EXCLAM
%token PLUS MINUS STAR SLASH PERCENT
%token EQ NE LT LE GT GE
%token AND_OP OR_OP

%left OR_OP
%left AND_OP
%left EQ NE LT LE GT GE IN_KW
%left PLUS MINUS
%left STAR SLASH PERCENT
%right EXCLAM
%left DOT LBRACKET LPAREN

%lexer {
  skip /[ \t\r\n]+/
  skip /\/\/[^\n]*/

  token TRUE_KW "true"
  token FALSE_KW "false"
  token NULL_KW "null"
  token IN_KW "in"

  token LPAREN "("
  token RPAREN ")"
  token LBRACKET "["
  token RBRACKET "]"
  token LBRACE "{"
  token RBRACE "}"
  token DOT "."
  token COMMA ","
  token COLON ":"
  token QUESTION "?"
  token EXCLAM "!"
  token PLUS "+"
  token MINUS "-"
  token STAR "*"
  token SLASH "/"
  token PERCENT "%"
  token AND_OP "&&"
  token OR_OP "||"

  token LE "<="
  token GE ">="
  token NE "!="
  token EQ "=="
  token LT "<"
  token GT ">"

  token STRING_LIT /'[^']*'/ slice
  token STRING_LIT /\"[^\"]*\"/ slice
  token BYTES_LIT /[bB]'[^']*'/ slice
  token BYTES_LIT /[bB]\"[^\"]*\"/ slice
  token FLOAT_LIT /[0-9]+[.][0-9]+/ slice
  token INT_LIT /[0-9]+/ int
  token UINT_LIT /[0-9]+[uU]/ slice
  token IDENTIFIER /[A-Za-z_][A-Za-z0-9_]*/ slice
}

%%

start : expr
        {
          set_result($1)
        }
      ;

expr : conditional_or { $$ = $1 }
     | conditional_or QUESTION conditional_or COLON expr
        {
          target = get($1)
          $$ = sid(Cel::AST::Expr.call(
            Cel::AST::CallExpr.new(Cel::AST::CONDITIONAL, target: target, args: [get($3), get($5)])
          ))
        }
     ;

conditional_or : conditional_and { $$ = $1 }
               | conditional_or OR_OP conditional_and
                  {
                    $$ = sid(Cel::AST::Expr.call(
                      Cel::AST::CallExpr.new(Cel::AST::LOGICAL_OR, args: [get($1), get($3)])
                    ))
                  }
               ;

conditional_and : relation { $$ = $1 }
                | conditional_and AND_OP relation
                   {
                     $$ = sid(Cel::AST::Expr.call(
                       Cel::AST::CallExpr.new(Cel::AST::LOGICAL_AND, args: [get($1), get($3)])
                     ))
                   }
                ;

relation : calc { $$ = $1 }
         | relation LT relation  { $$ = sid(call_op(Cel::AST::LESS, get($1), get($3))) }
         | relation LE relation  { $$ = sid(call_op(Cel::AST::LESS_EQUALS, get($1), get($3))) }
         | relation GT relation  { $$ = sid(call_op(Cel::AST::GREATER, get($1), get($3))) }
         | relation GE relation  { $$ = sid(call_op(Cel::AST::GREATER_EQUALS, get($1), get($3))) }
         | relation EQ relation  { $$ = sid(call_op(Cel::AST::EQUALS, get($1), get($3))) }
         | relation NE relation  { $$ = sid(call_op(Cel::AST::NOT_EQUALS, get($1), get($3))) }
         | relation IN_KW relation { $$ = sid(call_op(Cel::AST::IN, get($1), get($3))) }
         ;

calc : unary { $$ = $1 }
     | calc STAR calc   { $$ = sid(call_op(Cel::AST::MULTIPLY, get($1), get($3))) }
     | calc SLASH calc  { $$ = sid(call_op(Cel::AST::DIVIDE, get($1), get($3))) }
     | calc PERCENT calc { $$ = sid(call_op(Cel::AST::MODULO, get($1), get($3))) }
     | calc PLUS calc   { $$ = sid(call_op(Cel::AST::ADD, get($1), get($3))) }
     | calc MINUS calc  { $$ = sid(call_op(Cel::AST::SUBTRACT, get($1), get($3))) }
     ;

unary : member { $$ = $1 }
      | EXCLAM member
         {
           $$ = sid(Cel::AST::Expr.call(
             Cel::AST::CallExpr.new(Cel::AST::LOGICAL_NOT, args: [get($2)])
           ))
         }
      | MINUS member
         {
           $$ = sid(Cel::AST::Expr.call(
             Cel::AST::CallExpr.new(Cel::AST::NEGATE, args: [get($2)])
           ))
         }
      ;

member : primary { $$ = $1 }
       | member DOT IDENTIFIER
          {
            $$ = sid(Cel::AST::Expr.select(Cel::AST::SelectExpr.new(get($1), s($3))))
          }
       | member LBRACKET expr RBRACKET
          {
            $$ = sid(Cel::AST::Expr.call(
              Cel::AST::CallExpr.new(Cel::AST::INDEX, target: get($1), args: [get($3)])
            ))
          }
       | member DOT IDENTIFIER LPAREN RPAREN
          {
            $$ = sid(Cel::AST::Expr.call(
              Cel::AST::CallExpr.new(s($3), target: get($1))
            ))
          }
       | member DOT IDENTIFIER LPAREN expr_list RPAREN
          {
            args = get($5)
            args_arr = extract_args(args)
            $$ = sid(Cel::AST::Expr.call(
              Cel::AST::CallExpr.new(s($3), target: get($1), args: args_arr)
            ))
          }
       ;

primary : IDENTIFIER
           {
             $$ = sid(Cel::AST::Expr.ident(s($1)))
           }
        | IDENTIFIER LPAREN RPAREN
           {
             $$ = sid(Cel::AST::Expr.call(Cel::AST::CallExpr.new(s($1))))
           }
        | IDENTIFIER LPAREN expr_list RPAREN
           {
             args = get($3)
             args_arr = extract_args(args)
             $$ = sid(Cel::AST::Expr.call(Cel::AST::CallExpr.new(s($1), args: args_arr)))
           }
        | LPAREN expr RPAREN { $$ = $2 }
        | LBRACKET list_items RBRACKET
           {
             elems = get($2)
             elements = extract_args_from_list(elems)
             $$ = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of(elements)))
           }
        | LBRACKET RBRACKET
           {
             $$ = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of([] of Cel::AST::IdedExpr)))
           }
        | LBRACE map_entries RBRACE
           {
             entries_node = get($2)
             kv_pairs = entries_node.expr.list.try(&.elements) || [] of Cel::AST::IdedExpr
             # Build IdedEntryExpr pairs
             ided_entries = [] of Cel::AST::IdedEntryExpr
             kv_pairs.each_slice(2) do |slice|
               if slice.size == 2
                 entry = Cel::AST::IdedEntryExpr.new(Cel::ParserHelpers.alloc_id,
                   Cel::AST::EntryExpr.map_entry(Cel::AST::MapEntryExpr.new(slice[0], slice[1])))
                 ided_entries << entry
               end
             end
             $$ = sid(Cel::AST::Expr.map(Cel::AST::MapExpr.new(ided_entries)))
           }
        | LBRACE RBRACE
           {
             $$ = sid(Cel::AST::Expr.map(Cel::AST::MapExpr.new))
           }
        | literal { $$ = $1 }
        ;

expr_list : expr
            {
              # Store single arg wrapped in a list marker
              arg_node = get($1)
              list_node = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of([arg_node])))
              $$ = list_node
            }
          | expr_list COMMA expr
            {
              prev = get($1)
              prev_elems = prev.expr.list.try(&.elements) || [] of Cel::AST::IdedExpr
              new_elems = prev_elems + [get($3)]
              new_node = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of(new_elems)))
              $$ = new_node
            }
          ;

list_items
          : expr
            {
              $$ = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of([get($1)])))
            }
          | list_items COMMA expr
            {
              prev = get($1)
              prev_elems = prev.expr.list.try(&.elements) || [] of Cel::AST::IdedExpr
              new_elems = prev_elems + [get($3)]
              new_node = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of(new_elems)))
              $$ = new_node
            }
          ;

map_entries
          : expr COLON expr
            {
              # Store key-value pair as a 2-element list in the node store
              key_node = get($1)
              val_node = get($3)
              $$ = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of([key_node, val_node])))
            }
          | map_entries COMMA expr COLON expr
            {
              prev = get($1)
              key_node = get($3)
              val_node = get($5)
              prev_elems = prev.expr.list.try(&.elements) || [] of Cel::AST::IdedExpr
              new_elems = prev_elems + [key_node, val_node]
              $$ = sid(Cel::AST::Expr.list(Cel::AST::ListExpr.of(new_elems)))
            }
          ;

literal : INT_LIT
           {
             val = case v = $1
                   when Int32 then v.to_i64
                   when Int64 then v
                   else 0_i64
                   end
             lit = Cel::AST::LiteralValue.int(::Cel::CelInt.new(val))
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        | UINT_LIT
           {
             val = parse_uint(s($1))
             lit = Cel::AST::LiteralValue.uint(::Cel::CelUInt.new(val))
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        | FLOAT_LIT
           {
             raw = s($1)
             val = raw.to_f64
             lit = Cel::AST::LiteralValue.double(::Cel::CelDouble.new(val))
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        | STRING_LIT
           {
             raw = s($1)
             val = raw[1...raw.size - 1]
             val = Cel::StringParser.unescape(val)
             lit = Cel::AST::LiteralValue.string(::Cel::CelString.new(val))
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        | BYTES_LIT
           {
             raw = s($1)
             # Remove b/B prefix and quotes
             val = raw[2...raw.size - 1]
             lit = Cel::AST::LiteralValue.bytes(::Cel::CelBytes.new(val.to_slice))
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        | TRUE_KW
           {
             lit = Cel::AST::LiteralValue.boolean(::Cel::CelBool.new(true))
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        | FALSE_KW
           {
             lit = Cel::AST::LiteralValue.boolean(::Cel::CelBool.new(false))
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        | NULL_KW
           {
             lit = Cel::AST::LiteralValue.null
             $$ = sid(Cel::AST::Expr.literal(lit))
           }
        ;

%%
