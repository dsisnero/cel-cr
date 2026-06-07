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

  describe "comparison" do
    it "compares ints" do
      (Cel::Value.int(1_i64) <=> Cel::Value.int(2_i64)).should eq(-1)
      (Cel::Value.int(2_i64) <=> Cel::Value.int(1_i64)).should eq(1)
      (Cel::Value.int(2_i64) <=> Cel::Value.int(2_i64)).should eq(0)
    end

    it "compares uints" do
      (Cel::Value.uint(1_u64) <=> Cel::Value.uint(2_u64)).should eq(-1)
      (Cel::Value.uint(2_u64) <=> Cel::Value.uint(1_u64)).should eq(1)
    end

    it "compares floats" do
      (Cel::Value.float(1.0) <=> Cel::Value.float(2.0)).should eq(-1)
      (Cel::Value.float(2.0) <=> Cel::Value.float(1.0)).should eq(1)
      (Cel::Value.float(1.0) <=> Cel::Value.float(1.0)).should eq(0)
    end

    it "compares strings" do
      (Cel::Value.string("a") <=> Cel::Value.string("b")).should eq(-1)
    end

    it "compares bools" do
      (Cel::Value.bool(false) <=> Cel::Value.bool(true)).should eq(-1)
      (Cel::Value.bool(true) <=> Cel::Value.bool(false)).should eq(1)
    end

    it "null equals null" do
      (Cel::Value.null <=> Cel::Value.null).should eq(0)
    end

    it "cross-type: int compared to uint" do
      (Cel::Value.int(1_i64) <=> Cel::Value.uint(2_u64)).should eq(-1)
      (Cel::Value.int(3_i64) <=> Cel::Value.uint(2_u64)).should eq(1)
    end

    it "cross-type: int compared to float" do
      (Cel::Value.int(1_i64) <=> Cel::Value.float(2.0)).should eq(-1)
      (Cel::Value.int(2_i64) <=> Cel::Value.float(1.0)).should eq(1)
      (Cel::Value.int(2_i64) <=> Cel::Value.float(2.0)).should eq(0)
    end

    it "cross-type equality: int == uint" do
      (Cel::Value.int(1_i64) == Cel::Value.uint(1_u64)).should be_true
      (Cel::Value.int(1_i64) == Cel::Value.uint(2_u64)).should be_false
    end

    it "cross-type equality: int == float" do
      (Cel::Value.int(2_i64) == Cel::Value.float(2.0)).should be_true
      (Cel::Value.int(2_i64) == Cel::Value.float(2.5)).should be_false
    end
  end

  describe "#is_zero?" do
    it "int 0 is zero" do
      Cel::Value.int(0_i64).is_zero?.should be_true
    end

    it "int 5 is not zero" do
      Cel::Value.int(5_i64).is_zero?.should be_false
    end

    it "null is zero" do
      Cel::Value.null.is_zero?.should be_true
    end

    it "false is zero" do
      Cel::Value.bool(false).is_zero?.should be_true
    end

    it "true is not zero" do
      Cel::Value.bool(true).is_zero?.should be_false
    end

    it "empty string is zero" do
      Cel::Value.string("").is_zero?.should be_true
    end
  end

  describe "arithmetic" do
    describe "#add" do
      it "adds ints" do
        result = Cel::Value.int(1_i64).add(Cel::Value.int(2_i64))
        result.should be_a(Cel::Value)
        result.as_i64.should eq(3_i64)
      end

      it "adds uints" do
        result = Cel::Value.uint(1_u64).add(Cel::Value.uint(2_u64))
        result.as_u64.should eq(3_u64)
      end

      it "adds floats" do
        result = Cel::Value.float(1.5).add(Cel::Value.float(2.5))
        result.as_f64.should eq(4.0)
      end

      it "concatenates strings" do
        result = Cel::Value.string("hello").add(Cel::Value.string(" world"))
        result.as_string.should eq("hello world")
      end

      it "returns error for incompatible types" do
        expect_raises(Cel::ExecutionError) do
          Cel::Value.int(1_i64).add(Cel::Value.string("x"))
        end
      end
    end

    describe "#sub" do
      it "subtracts ints" do
        result = Cel::Value.int(5_i64).sub(Cel::Value.int(3_i64))
        result.as_i64.should eq(2_i64)
      end

      it "subtracts floats" do
        result = Cel::Value.float(5.0).sub(Cel::Value.float(3.0))
        result.as_f64.should eq(2.0)
      end
    end

    describe "#mul" do
      it "multiplies ints" do
        result = Cel::Value.int(3_i64).mul(Cel::Value.int(4_i64))
        result.as_i64.should eq(12_i64)
      end

      it "multiplies floats" do
        result = Cel::Value.float(2.5).mul(Cel::Value.float(2.0))
        result.as_f64.should eq(5.0)
      end
    end

    describe "#div" do
      it "divides ints" do
        result = Cel::Value.int(10_i64).div(Cel::Value.int(2_i64))
        result.as_i64.should eq(5_i64)
      end

      it "divides floats" do
        result = Cel::Value.float(10.0).div(Cel::Value.float(4.0))
        result.as_f64.should eq(2.5)
      end

      it "division by zero raises error" do
        expect_raises(Cel::ExecutionError) do
          Cel::Value.int(10_i64).div(Cel::Value.int(0_i64))
        end
      end
    end

    describe "#rem" do
      it "remainder of ints" do
        result = Cel::Value.int(10_i64).rem(Cel::Value.int(3_i64))
        result.as_i64.should eq(1_i64)
      end

      it "remainder by zero raises error" do
        expect_raises(Cel::ExecutionError) do
          Cel::Value.int(10_i64).rem(Cel::Value.int(0_i64))
        end
      end
    end
  end
end
