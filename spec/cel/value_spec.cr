require "../spec_helper"

describe Cel::Value do
  describe "construction and accessors" do
    it "creates int value" do
      v = Cel::Value.int(42_i64)
      v.type_of.should eq(Cel::ValueType::Int)
      v.as_i64.should eq(42_i64)
    end

    it "creates uint value" do
      v = Cel::Value.uint(100_u64)
      v.type_of.should eq(Cel::ValueType::UInt)
      v.as_u64.should eq(100_u64)
    end

    it "creates float value" do
      v = Cel::Value.float(3.14)
      v.type_of.should eq(Cel::ValueType::Float)
      v.as_f64.should eq(3.14)
    end

    it "creates string value" do
      v = Cel::Value.string("hello")
      v.type_of.should eq(Cel::ValueType::String)
      v.as_string.should eq("hello")
    end

    it "creates bool value" do
      v = Cel::Value.bool(true)
      v.type_of.should eq(Cel::ValueType::Bool)
      v.as_bool.should be_true
    end

    it "creates null value" do
      v = Cel::Value.null
      v.type_of.should eq(Cel::ValueType::Null)
    end

    it "creates bytes value" do
      data = Bytes[0x01_u8, 0x02_u8]
      v = Cel::Value.bytes(data)
      v.type_of.should eq(Cel::ValueType::Bytes)
      v.as_bytes.should eq(data)
    end
  end

  describe "equality" do
    it "equal ints" do
      (Cel::Value.int(1_i64) == Cel::Value.int(1_i64)).should be_true
    end

    it "different ints" do
      (Cel::Value.int(1_i64) == Cel::Value.int(2_i64)).should be_false
    end

    it "equal strings" do
      (Cel::Value.string("a") == Cel::Value.string("a")).should be_true
    end

    it "equal bools" do
      (Cel::Value.bool(true) == Cel::Value.bool(true)).should be_true
    end

    it "different types are not equal" do
      (Cel::Value.int(1_i64) == Cel::Value.string("1")).should be_false
    end
  end

  describe "conversion to CelValue" do
    it "converts int to CelInt" do
      v = Cel::Value.int(42_i64)
      cv = v.to_cel_value
      cv.should be_a(Cel::CelInt)
      cv.as(Cel::CelInt).into_inner.should eq(42_i64)
    end

    it "converts bool to CelBool" do
      v = Cel::Value.bool(true)
      cv = v.to_cel_value
      cv.should be_a(Cel::CelBool)
    end

    it "converts null to CelNull" do
      v = Cel::Value.null
      cv = v.to_cel_value
      cv.should be_a(Cel::CelNull)
    end
  end
end
