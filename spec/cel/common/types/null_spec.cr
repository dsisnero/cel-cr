require "../../../spec_helper"

describe Cel::CelNull do
  it "get_type returns NULL_TYPE with kind NullType" do
    value = Cel::CelNull.new
    t = value.get_type
    t.kind.should eq(Cel::Kind::NullType)
  end

  it "get_type runtime_type_name is 'null_type'" do
    value = Cel::CelNull.new
    value.get_type.runtime_type_name.should eq("null_type")
  end

  it "two null values are equal" do
    a = Cel::CelNull.new
    b = Cel::CelNull.new
    a.equals(b).should be_true
  end
end
