module Cel
  module AST
    CONDITIONAL    = "_?_:_"
    LOGICAL_AND    = "_&&_"
    LOGICAL_OR     = "_||_"
    LOGICAL_NOT    = "!_"
    SUBTRACT       = "_-_"
    ADD            = "_+_"
    MULTIPLY       = "_*_"
    DIVIDE         = "_/_"
    MODULO         = "_%_"
    EQUALS         = "_==_"
    NOT_EQUALS     = "_!=_"
    GREATER_EQUALS = "_>=_"
    LESS_EQUALS    = "_<=_"
    GREATER        = "_>_"
    LESS           = "_<_"
    NEGATE         = "-_"
    INDEX          = "_[_]"
    OPT_INDEX      = "_[?_]"
    OPT_SELECT     = "_?._"

    EXISTS_ONE         = "exists_one"
    HAS                = "has"
    ALL                = "all"
    EXISTS             = "exists"
    MAP                = "map"
    FILTER             = "filter"
    NOT_STRICTLY_FALSE = "@not_strictly_false"
    IN                 = "@in"

    OPERATORS = {
      "-"  => SUBTRACT,
      "+"  => ADD,
      "*"  => MULTIPLY,
      "/"  => DIVIDE,
      "%"  => MODULO,
      "==" => EQUALS,
      "!=" => NOT_EQUALS,
      ">=" => GREATER_EQUALS,
      "<=" => LESS_EQUALS,
      ">"  => GREATER,
      "<"  => LESS,
      "in" => IN,
    }

    def self.find_operator(input : ::String) : ::String?
      OPERATORS[input]?
    end
  end
end
