require "../../../spec_helper"

describe Cel::CelBool do
  it "constructs from bool and extracts inner value" do
    value = Cel::CelBool.new(true)
    value.inner.should be_true
    value.into_inner.should be_true
  end

  it "get_type returns BOOL_TYPE" do
    value = Cel::CelBool.new(true)
    t = value.get_type
    t.kind.should eq(Cel::Kind::Boolean)
  end

  it "get_type runtime_type_name is 'bool'" do
    value = Cel::CelBool.new(true)
    value.get_type.runtime_type_name.should eq("bool")
  end

  it "negates true to false" do
    value = Cel::CelBool.new(true)
    negated = value.negate
    negated.into_inner.should be_false
  end

  it "negates false to true" do
    value = Cel::CelBool.new(false)
    negated = value.negate
    negated.into_inner.should be_true
  end

  it "equals returns true for equal values" do
    a = Cel::CelBool.new(true)
    b = Cel::CelBool.new(true)
    a.equals(b).should be_true
  end

  it "equals returns false for different values" do
    a = Cel::CelBool.new(true)
    b = Cel::CelBool.new(false)
    a.equals(b).should be_false
  end

  it "compares equal using Comparable" do
    a = Cel::CelBool.new(true)
    b = Cel::CelBool.new(true)
    (a <=> b).should eq(0)
  end

  it "compares true greater than false" do
    a = Cel::CelBool.new(true)
    b = Cel::CelBool.new(false)
    (a <=> b).should eq(1)
  end
end
