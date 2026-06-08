require "../spec_helper"

describe "JSON conversion" do
  it "converts string to JSON" do
    Cel::Value.string("hello").to_json.should eq(%("hello"))
  end

  it "converts int to JSON" do
    Cel::Value.int(42_i64).to_json.should eq("42")
  end

  it "converts float to JSON" do
    Cel::Value.float(3.14).to_json.should eq("3.14")
  end

  it "converts bool to JSON" do
    Cel::Value.bool(true).to_json.should eq("true")
    Cel::Value.bool(false).to_json.should eq("false")
  end

  it "converts null to JSON" do
    Cel::Value.null.to_json.should eq("null")
  end

  it "converts list to JSON" do
    v = Cel::Value.list([Cel::Value.int(1_i64), Cel::Value.bool(true)])
    v.to_json.should eq("[1,true]")
  end

  it "converts map to JSON" do
    v = Cel::Value.map({"key" => Cel::Value.string("val")})
    v.to_json.should eq(%({"key":"val"}))
  end

  it "converts bytes to base64 JSON" do
    v = Cel::Value.bytes(Bytes[1_u8, 2_u8, 3_u8])
    result = v.to_json
    result.should start_with(%("))
    result.should end_with(%("))
  end

  it "raises for function type" do
    expect_raises(Cel::ExecutionError) do
      Cel::Value.new(Cel::ValueType::Function).to_json
    end
  end
end
