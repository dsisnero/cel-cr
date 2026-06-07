require "../../../spec_helper"

describe Cel::CelBytes do
  it "creates from Bytes" do
    data = Bytes[0x01_u8, 0x02_u8, 0x03_u8]
    value = Cel::CelBytes.new(data)
    value.into_inner.should eq(data)
  end

  it "inner returns the bytes slice" do
    data = Bytes[0x01_u8, 0x02_u8]
    value = Cel::CelBytes.new(data)
    value.inner.should eq(data)
  end

  it "get_type returns BYTES_TYPE with kind Bytes" do
    value = Cel::CelBytes.new(Bytes[0x01_u8])
    value.get_type.kind.should eq(Cel::Kind::Bytes)
  end

  it "get_type runtime_type_name is 'bytes'" do
    value = Cel::CelBytes.new(Bytes[0x01_u8])
    value.get_type.runtime_type_name.should eq("bytes")
  end

  it "equals returns true for equal bytes" do
    a = Cel::CelBytes.new(Bytes[1_u8, 2_u8])
    b = Cel::CelBytes.new(Bytes[1_u8, 2_u8])
    a.equals(b).should be_true
  end

  it "equals returns false for different bytes" do
    a = Cel::CelBytes.new(Bytes[1_u8, 2_u8])
    b = Cel::CelBytes.new(Bytes[3_u8, 4_u8])
    a.equals(b).should be_false
  end

  it "comparison orders lexicographically" do
    a = Cel::CelBytes.new(Bytes[1_u8])
    b = Cel::CelBytes.new(Bytes[2_u8])
    (a <=> b).should eq(-1)
    (b <=> a).should eq(1)
    (b <=> b).should eq(0)
  end
end
