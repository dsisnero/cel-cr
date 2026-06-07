require "../../../spec_helper"

describe Cel::CelInt do
  describe "construction" do
    it "creates from Int64" do
      value = Cel::CelInt.new(42_i64)
      value.into_inner.should eq(42_i64)
    end

    it "exposes inner reference" do
      value = Cel::CelInt.new(42_i64)
      value.inner.should eq(42_i64)
    end
  end

  describe "#get_type" do
    it "returns INT_TYPE with kind Int" do
      value = Cel::CelInt.new(1_i64)
      value.get_type.kind.should eq(Cel::Kind::Int)
    end

    it "runtime_type_name is 'int'" do
      value = Cel::CelInt.new(1_i64)
      value.get_type.runtime_type_name.should eq("int")
    end
  end

  describe "#equals" do
    it "returns true for equal values" do
      a = Cel::CelInt.new(1_i64)
      b = Cel::CelInt.new(1_i64)
      a.equals(b).should be_true
    end

    it "returns false for different values" do
      a = Cel::CelInt.new(1_i64)
      b = Cel::CelInt.new(2_i64)
      a.equals(b).should be_false
    end
  end

  describe "compare" do
    it "1 less than 2" do
      one = Cel::CelInt.new(1_i64)
      two = Cel::CelInt.new(2_i64)
      (one <=> two).should eq(-1)
    end

    it "2 greater than 1" do
      one = Cel::CelInt.new(1_i64)
      two = Cel::CelInt.new(2_i64)
      (two <=> one).should eq(1)
    end

    it "2 equal to 2" do
      a = Cel::CelInt.new(2_i64)
      b = Cel::CelInt.new(2_i64)
      (a <=> b).should eq(0)
    end
  end
end
