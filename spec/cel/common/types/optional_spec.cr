require "../../../spec_helper"

describe Cel::CelOptional do
  describe ".none" do
    it "returns an empty optional" do
      opt = Cel::CelOptional.none
      opt.inner?.should be_nil
    end
  end

  describe ".of" do
    it "wraps a value" do
      inner = Cel::CelInt.new(42_i64)
      opt = Cel::CelOptional.of(inner)
      opt.inner?.should_not be_nil
    end
  end

  describe "#get_type" do
    it "returns OPTIONAL_TYPE with kind Opaque" do
      opt = Cel::CelOptional.none
      opt.get_type.kind.should eq(Cel::Kind::Opaque)
    end

    it "runtime_type_name is 'optional_type'" do
      opt = Cel::CelOptional.none
      opt.get_type.runtime_type_name.should eq("optional_type")
    end
  end

  describe "#option" do
    it "returns nil for none" do
      Cel::CelOptional.none.option.should be_nil
    end

    it "returns inner value for of" do
      inner = Cel::CelInt.new(42_i64)
      opt = Cel::CelOptional.of(inner)
      opt.option.should be_a(Cel::CelInt)
    end
  end

  describe "#map" do
    it "returns none for none" do
      result = Cel::CelOptional.none.map { |v| Cel::CelInt.new(1_i64) }
      result.option.should be_nil
    end

    it "applies function to inner value" do
      inner = Cel::CelInt.new(2_i64)
      result = Cel::CelOptional.of(inner).map { |_v|
        Cel::CelInt.new(6_i64)
      }
      result.option.should_not be_nil
    end
  end
end
