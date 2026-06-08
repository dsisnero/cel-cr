module Cel
  module VariableResolver
    abstract def resolve(name : String) : Value?
  end

  class Context
    @variables : Hash(String, Value)
    @functions : Hash(String, Proc(Value, Value?, Value))
    @resolver : VariableResolver?
    @parent : Context?

    def initialize(@parent : Context? = nil, @resolver : VariableResolver? = nil)
      @variables = {} of String => Value
      @functions = {} of String => Proc(Value, Value?, Value)
    end

    def self.empty : Context
      new
    end

    def self.default : Context
      new
    end

    def new_inner_scope : Context
      Context.new(parent: self)
    end

    def add_variable(name : String, value : CelValue) : Nil
      @variables[name] = value.to_value
    end

    def add_value(name : String, value : Value) : Nil
      @variables[name] = value
    end

    def add_variable_from_value(name : String, value) : Nil
      @variables[name] = Serializer.to_value(value)
    end

    def add_function(name : String, func : Proc(Value, Value?, Value)) : Nil
      @functions[name] = func
    end

    def add_function(name : String, &func : Value, Value? -> Value) : Nil
      @functions[name] = func
    end

    def get_function(name : String) : Proc(Value, Value?, Value)?
      if func = @functions[name]?
        return func
      end
      @parent.try(&.get_function(name))
    end

    def set_variable_resolver(resolver : VariableResolver) : Nil
      @resolver = resolver
    end

    def get_variable(name : String) : Value?
      # Check resolver first
      if r = @resolver
        if val = r.resolve(name)
          return val
        end
      end
      # Check local variables
      if val = @variables[name]?
        return val
      end
      # Check parent
      @parent.try(&.get_variable(name))
    end
  end
end
