require "../../../spec_helper"

describe Cel::CelList do
  it "creates from array of CelValue" do
    vals = [
      Cel::CelInt.new(1_i64).as(Cel::CelValue),
      Cel::CelInt.new(2_i64).as(Cel::CelValue),
    ]
    list = Cel::CelList.new(vals)
    list.size.should eq(2)
  end

  it "inner returns the array" do
    vals = [Cel::CelInt.new(1_i64).as(Cel::CelValue)]
    list = Cel::CelList.new(vals)
    list.inner.size.should eq(1)
  end

  it "into_inner consumes the list" do
    vals = [Cel::CelInt.new(1_i64).as(Cel::CelValue)]
    list = Cel::CelList.new(vals)
    inner = list.into_inner
    inner.size.should eq(1)
  end

  it "get_type returns LIST_TYPE with kind List" do
    list = Cel::CelList.new([] of Cel::CelValue)
    list.get_type.kind.should eq(Cel::Kind::List)
  end

  it "get_type runtime_type_name is 'list'" do
    list = Cel::CelList.new([] of Cel::CelValue)
    list.get_type.runtime_type_name.should eq("list")
  end

  it "equals returns true for equal lists" do
    vals = [Cel::CelInt.new(1_i64).as(Cel::CelValue)]
    a = Cel::CelList.new(vals)
    b = Cel::CelList.new(vals)
    a.equals(b).should be_true
  end

  it "empty? returns true for empty list" do
    list = Cel::CelList.new([] of Cel::CelValue)
    list.empty?.should be_true
  end

  it "[] accesses element by index" do
    vals = [Cel::CelInt.new(42_i64).as(Cel::CelValue)]
    list = Cel::CelList.new(vals)
    list[0].should be_a(Cel::CelInt)
  end
end
