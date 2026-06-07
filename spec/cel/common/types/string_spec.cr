require "../../../spec_helper"

describe Cel::CelString do
  it "creates from string" do
    value = Cel::CelString.new("hello")
    value.into_inner.should eq("hello")
  end

  it "inner returns the string" do
    value = Cel::CelString.new("hello")
    value.inner.should eq("hello")
  end

  it "get_type returns STRING_TYPE with kind String" do
    value = Cel::CelString.new("hello")
    value.get_type.kind.should eq(Cel::Kind::String)
  end

  it "get_type runtime_type_name is 'string'" do
    value = Cel::CelString.new("hello")
    value.get_type.runtime_type_name.should eq("string")
  end

  it "equals returns true for equal strings" do
    a = Cel::CelString.new("hello")
    b = Cel::CelString.new("hello")
    a.equals(b).should be_true
  end

  it "equals returns false for different strings" do
    a = Cel::CelString.new("hello")
    b = Cel::CelString.new("world")
    a.equals(b).should be_false
  end

  it "comparison orders lexicographically" do
    a = Cel::CelString.new("a")
    b = Cel::CelString.new("b")
    (a <=> b).should eq(-1)
    (b <=> a).should eq(1)
    (b <=> b).should eq(0)
  end
end
