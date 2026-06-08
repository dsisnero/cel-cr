require "../../../spec_helper"

describe Cel::CelType do
  it "creates simple type" do
    t = Cel::CelType.simple_type(Cel::Kind::String, "string")
    t.kind.should eq(Cel::Kind::String)
    t.runtime_type_name.should eq("string")
    t.parameters.size.should eq(0)
  end

  it "creates parameterized list type" do
    param = Cel::CelType.simple_type(Cel::Kind::Unspecified, "")
    list = Cel::CelType.new_list_type(param)
    list.kind.should eq(Cel::Kind::List)
    list.parameters.size.should eq(1)
    list.parameters[0].kind.should eq(Cel::Kind::Unspecified)
  end

  it "creates parameterized map type" do
    param = Cel::CelType.simple_type(Cel::Kind::Unspecified, "")
    map = Cel::CelType.new_map_type(param, param)
    map.kind.should eq(Cel::Kind::Map)
    map.parameters.size.should eq(2)
    map.parameters[0].kind.should eq(Cel::Kind::Unspecified)
    map.parameters[1].kind.should eq(Cel::Kind::Unspecified)
  end

  it "creates opaque type" do
    t = Cel::CelType.new_opaque_type("optional_type")
    t.kind.should eq(Cel::Kind::Opaque)
    t.runtime_type_name.should eq("optional_type")
  end

  it "checks trait mask" do
    t = Cel::CelType.simple_type(Cel::Kind::Int, "int")
    t.has_trait?(Cel::COMPARER_TYPE).should be_false
    t.has_trait?(0_u16).should be_true
  end
end
