require "../spec_helper"

describe Cel::Context do
  describe ".empty" do
    it "creates an empty context" do
      ctx = Cel::Context.empty
      ctx.get_variable("missing").should be_nil
    end
  end

  describe "#add_variable" do
    it "adds and retrieves a string variable" do
      ctx = Cel::Context.empty
      val = Cel::CelString.new("hello")
      ctx.add_variable("foo", val)
      result = ctx.get_variable("foo")
      result.should_not be_nil
      result.not_nil!.should be_a(Cel::CelString)
      result.not_nil!.as(Cel::CelString).into_inner.should eq("hello")
    end

    it "adds and retrieves an int variable" do
      ctx = Cel::Context.empty
      val = Cel::CelInt.new(42_i64)
      ctx.add_variable("bar", val)
      result = ctx.get_variable("bar")
      result.should_not be_nil
    end

    it "adds from primitive value via add_variable_from_value" do
      ctx = Cel::Context.empty
      ctx.add_variable_from_value("count", 42_i64)
      result = ctx.get_variable("count")
      result.should_not be_nil
      result.not_nil!.should be_a(Cel::CelInt)
      result.not_nil!.as(Cel::CelInt).into_inner.should eq(42_i64)
    end
  end

  describe "#new_inner_scope" do
    it "creates a child that inherits from parent" do
      parent = Cel::Context.empty
      val = Cel::CelInt.new(10_i64)
      parent.add_variable("x", val)

      child = parent.new_inner_scope
      result = child.get_variable("x")
      result.should_not be_nil
    end

    it "child can override parent variable" do
      parent = Cel::Context.empty
      parent.add_variable("x", Cel::CelInt.new(10_i64))

      child = parent.new_inner_scope
      child.add_variable("x", Cel::CelInt.new(20_i64))

      result = child.get_variable("x")
      result.should_not be_nil
      result.not_nil!.as(Cel::CelInt).into_inner.should eq(20_i64)
    end

    it "parent retains original value" do
      parent = Cel::Context.empty
      parent.add_variable("x", Cel::CelInt.new(10_i64))

      child = parent.new_inner_scope
      child.add_variable("x", Cel::CelInt.new(20_i64))

      parent.get_variable("x").not_nil!.as(Cel::CelInt).into_inner.should eq(10_i64)
    end
  end

  describe "VariableResolver" do
    it "resolves through a resolver" do
      ctx = Cel::Context.empty
      resolver = TestResolver.new
      ctx.set_variable_resolver(resolver)
      result = ctx.get_variable("request")
      result.should_not be_nil
    end
  end
end

class TestResolver
  include Cel::VariableResolver

  def resolve(name : String) : Cel::Value?
    Cel::Value.string("resolved:#{name}")
  end
end
