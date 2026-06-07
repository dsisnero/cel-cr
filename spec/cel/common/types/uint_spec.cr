require "../../../spec_helper"

describe Cel::CelUInt do
  it "creates from UInt64" do
    value = Cel::CelUInt.new(42_u64)
    value.into_inner.should eq(42_u64)
  end

  it "exposes inner reference" do
    value = Cel::CelUInt.new(42_u64)
    value.inner.should eq(42_u64)
  end

  it "get_type returns UINT_TYPE with kind UInt" do
    value = Cel::CelUInt.new(1_u64)
    value.get_type.kind.should eq(Cel::Kind::UInt)
  end

  it "get_type runtime_type_name is 'uint'" do
    value = Cel::CelUInt.new(1_u64)
    value.get_type.runtime_type_name.should eq("uint")
  end

  it "equals returns true for equal values" do
    a = Cel::CelUInt.new(1_u64)
    b = Cel::CelUInt.new(1_u64)
    a.equals(b).should be_true
  end

  it "equals returns false for different values" do
    a = Cel::CelUInt.new(1_u64)
    b = Cel::CelUInt.new(2_u64)
    a.equals(b).should be_false
  end

  it "1 less than 2" do
    one = Cel::CelUInt.new(1_u64)
    two = Cel::CelUInt.new(2_u64)
    (one <=> two).should eq(-1)
  end

  it "2 greater than 1" do
    one = Cel::CelUInt.new(1_u64)
    two = Cel::CelUInt.new(2_u64)
    (two <=> one).should eq(1)
  end

  it "2 equal to 2" do
    a = Cel::CelUInt.new(2_u64)
    b = Cel::CelUInt.new(2_u64)
    (a <=> b).should eq(0)
  end
end
