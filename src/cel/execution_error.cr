module Cel
  enum ExecutionErrorKind
    InvalidArgumentCount
    UnsupportedTargetType
    NotSupportedAsMethod
    UnsupportedKeyType
    UnexpectedType
    NoSuchKey
    NoSuchOverload
    UndeclaredReference
    MissingArgumentOrTarget
    ValuesNotComparable
    UnsupportedUnaryOperator
    UnsupportedBinaryOperator
    UnsupportedMapIndex
    UnsupportedListIndex
    UnsupportedIndex
    UnsupportedFunctionCallIdentifierType
    UnsupportedFieldsConstruction
    FunctionError
    DivisionByZero
    RemainderByZero
    Overflow
    IndexOutOfBounds
  end

  class ExecutionError < Exception
    getter kind : ExecutionErrorKind
    getter details : Hash(String, String)
    getter error_message : String

    def initialize(@kind : ExecutionErrorKind, @error_message : String, @details : Hash(String, String) = {} of String => String)
      super(@error_message)
    end

    def self.no_such_overload : ExecutionError
      new(ExecutionErrorKind::NoSuchOverload, "No such overload")
    end

    def self.no_such_key(name : String) : ExecutionError
      new(ExecutionErrorKind::NoSuchKey, "No such key: #{name}", {"key" => name})
    end

    def self.undeclared_reference(name : String) : ExecutionError
      new(ExecutionErrorKind::UndeclaredReference, "Undeclared reference to '#{name}'", {"name" => name})
    end

    def self.invalid_argument_count(expected : Int32, actual : Int32) : ExecutionError
      new(
        ExecutionErrorKind::InvalidArgumentCount,
        "Invalid argument count: expected #{expected}, got #{actual}",
        {"expected" => expected.to_s, "actual" => actual.to_s}
      )
    end

    def self.missing_argument_or_target : ExecutionError
      new(ExecutionErrorKind::MissingArgumentOrTarget, "Missing argument or target")
    end

    def self.index_out_of_bounds(value : String) : ExecutionError
      new(ExecutionErrorKind::IndexOutOfBounds, "Index out of bounds: #{value}", {"value" => value})
    end

    def self.division_by_zero(value : String) : ExecutionError
      new(ExecutionErrorKind::DivisionByZero, "Division by zero of #{value}", {"value" => value})
    end

    def self.remainder_by_zero(value : String) : ExecutionError
      new(ExecutionErrorKind::RemainderByZero, "Remainder by zero of #{value}", {"value" => value})
    end

    def self.unexpected_type(got : String, want : String) : ExecutionError
      new(
        ExecutionErrorKind::UnexpectedType,
        "Unexpected type: got '#{got}', want '#{want}'",
        {"got" => got, "want" => want}
      )
    end

    def self.overflow(op : String, left : String, right : String) : ExecutionError
      new(
        ExecutionErrorKind::Overflow,
        "Overflow from binary operator '#{op}': #{left}, #{right}",
        {"op" => op, "left" => left, "right" => right}
      )
    end

    def self.values_not_comparable(left : String, right : String) : ExecutionError
      new(
        ExecutionErrorKind::ValuesNotComparable,
        "#{left} can not be compared to #{right}",
        {"left" => left, "right" => right}
      )
    end

    def self.function_error(func : String, msg : String) : ExecutionError
      new(
        ExecutionErrorKind::FunctionError,
        "Error executing function '#{func}': #{msg}",
        {"function" => func, "message" => msg}
      )
    end

    def self.unsupported_key_type(value : String) : ExecutionError
      new(ExecutionErrorKind::UnsupportedKeyType, "Unable to use value '#{value}' as a key", {"value" => value})
    end

    def self.unsupported_binary_operator(op : String, left : Value, right : Value) : ExecutionError
      new(
        ExecutionErrorKind::UnsupportedBinaryOperator,
        "Unsupported binary operator '#{op}': #{left}, #{right}",
        {"op" => op}
      )
    end

    def self.unsupported_target_type(target : Value) : ExecutionError
      new(
        ExecutionErrorKind::UnsupportedTargetType,
        "Invalid argument type: #{target}"
      )
    end
  end
end
