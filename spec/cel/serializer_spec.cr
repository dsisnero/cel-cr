require "../spec_helper"

describe Cel::Serializer do
  describe ".to_value" do
    it "converts Nil" do
      Cel::Serializer.to_value(nil).type_of.should eq(Cel::ValueType::Null)
    end

    it "converts Bool (true)" do
      v = Cel::Serializer.to_value(true)
      v.type_of.should eq(Cel::ValueType::Bool)
      v.as_bool.should be_true
    end

    it "converts Bool (false)" do
      v = Cel::Serializer.to_value(false)
      v.as_bool.should be_false
    end

    it "converts Int32" do
      v = Cel::Serializer.to_value(42_i32)
      v.should eq(Cel::Value.int(42_i64))
    end

    it "converts Int64" do
      v = Cel::Serializer.to_value(42_i64)
      v.should eq(Cel::Value.int(42_i64))
    end

    it "converts UInt64" do
      v = Cel::Serializer.to_value(100_u64)
      v.should eq(Cel::Value.uint(100_u64))
    end

    it "converts Float64" do
      v = Cel::Serializer.to_value(3.14)
      v.should eq(Cel::Value.float(3.14))
    end

    it "converts String" do
      v = Cel::Serializer.to_value("hello")
      v.should eq(Cel::Value.string("hello"))
    end

    it "converts Bytes" do
      v = Cel::Serializer.to_value(Bytes[1_u8, 2_u8, 3_u8])
      v.as_bytes.should eq(Bytes[1_u8, 2_u8, 3_u8])
    end

    it "converts Array" do
      v = Cel::Serializer.to_value([1, 2, 3])
      v.type_of.should eq(Cel::ValueType::Int)
    end

    it "converts Hash" do
      v = Cel::Serializer.to_value({"a" => 1, "b" => 2})
      v.type_of.should eq(Cel::ValueType::Int)
    end
  end
end
