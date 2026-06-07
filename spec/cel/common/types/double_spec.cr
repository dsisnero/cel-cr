require "../../../spec_helper"

describe Cel::CelDouble do
  it "creates from Float64" do
    value = Cel::CelDouble.new(3.14)
    value.into_inner.should eq(3.14)
  end

  it "exposes inner reference" do
    value = Cel::CelDouble.new(2.5)
    value.inner.should eq(2.5)
  end

  it "get_type returns DOUBLE_TYPE with kind Double" do
    value = Cel::CelDouble.new(1.0)
    value.get_type.kind.should eq(Cel::Kind::Double)
  end

  it "get_type runtime_type_name is 'double'" do
    value = Cel::CelDouble.new(1.0)
    value.get_type.runtime_type_name.should eq("double")
  end

  it "equals returns true for equal values" do
    a = Cel::CelDouble.new(1.5)
    b = Cel::CelDouble.new(1.5)
    a.equals(b).should be_true
  end

  it "equals returns false for different values" do
    a = Cel::CelDouble.new(1.5)
    b = Cel::CelDouble.new(2.5)
    a.equals(b).should be_false
  end

  it "comparison orders by value" do
    a = Cel::CelDouble.new(1.0)
    b = Cel::CelDouble.new(2.0)
    (a <=> b).should eq(-1)
    (b <=> a).should eq(1)
  end

  it "negate returns negative value" do
    value = Cel::CelDouble.new(3.0)
    negated = value.negate
    negated.into_inner.should eq(-3.0)
  end
end
