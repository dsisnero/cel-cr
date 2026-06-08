module Cel
  module VariableResolver
    abstract def resolve(name : String) : Value?
  end

  class Context
    @variables : Hash(String, CelValue)
    @resolver : VariableResolver?
    @parent : Context?

    def initialize(@parent : Context? = nil, @resolver : VariableResolver? = nil)
      @variables = {} of String => CelValue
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
      @variables[name] = value
    end

    def add_variable_from_value(name : String, value) : Nil
      @variables[name] = Serializer.to_value(value).to_cel_value
    end

    def set_variable_resolver(resolver : VariableResolver) : Nil
      @resolver = resolver
    end

    def get_variable(name : String) : CelValue?
      # Check resolver first
      if r = @resolver
        if val = r.resolve(name)
          return val.to_cel_value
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
