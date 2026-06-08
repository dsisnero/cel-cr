require "../spec_helper"

describe Cel::StringParser do
  describe ".unescape" do
    it "passes through plain strings" do
      Cel::StringParser.unescape("hello").should eq("hello")
    end

    it "handles newline escape" do
      Cel::StringParser.unescape("hello\\nworld").should eq("hello\nworld")
    end

    it "handles tab escape" do
      Cel::StringParser.unescape("hello\\tworld").should eq("hello\tworld")
    end

    it "handles backslash escape" do
      Cel::StringParser.unescape("hello\\\\world").should eq("hello\\world")
    end

    it "handles quote escape" do
      Cel::StringParser.unescape("hello\\\"world").should eq("hello\"world")
    end

    it "handles hex escape" do
      Cel::StringParser.unescape("\\x41").should eq("A")
    end

    it "handles unicode escape" do
      Cel::StringParser.unescape("\\u0041").should eq("A")
    end

    it "returns empty for empty" do
      Cel::StringParser.unescape("").should eq("")
    end
  end
end
