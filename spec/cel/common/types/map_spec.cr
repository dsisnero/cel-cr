require "../../../spec_helper"

describe Cel::CelMap do
  it "creates from pairs" do
    map = Cel::CelMap.of([
      {Cel::CelString.new("key").as(Cel::CelValue), Cel::CelInt.new(42_i64).as(Cel::CelValue)},
    ])
    map.size.should eq(1)
  end

  it "empty? returns true for empty map" do
    map = Cel::CelMap.empty
    map.empty?.should be_true
  end

  it "get_type returns MAP_TYPE with kind Map" do
    map = Cel::CelMap.empty
    map.get_type.kind.should eq(Cel::Kind::Map)
  end

  it "get_type runtime_type_name is 'map'" do
    map = Cel::CelMap.empty
    map.get_type.runtime_type_name.should eq("map")
  end

  it "[] accesses value by key" do
    key = Cel::CelString.new("key").as(Cel::CelValue)
    val = Cel::CelInt.new(42_i64).as(Cel::CelValue)
    map = Cel::CelMap.of([{key, val}])
    map[key].should eq(val)
  end

  it "[]? returns nil for missing key" do
    map = Cel::CelMap.empty
    key = Cel::CelString.new("missing").as(Cel::CelValue)
    map[key]?.should be_nil
  end

  it "has_key? returns true for existing key" do
    key = Cel::CelString.new("key").as(Cel::CelValue)
    map = Cel::CelMap.of([{key, Cel::CelNull.new.as(Cel::CelValue)}])
    map.has_key?(key).should be_true
  end

  it "equals returns true for equal maps" do
    k = Cel::CelString.new("k").as(Cel::CelValue)
    v = Cel::CelInt.new(1_i64).as(Cel::CelValue)
    a = Cel::CelMap.of([{k, v}])
    b = Cel::CelMap.of([{k, v}])
    a.equals(b).should be_true
  end
end
