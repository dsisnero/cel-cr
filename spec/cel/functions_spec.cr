require "../spec_helper"
require "../../src/cel/parser/cel_parser"

private def compile(source : String) : Cel::Program
  Cel::ParserHelpers.clear!
  lexer = CelParserLexer.new(source)
  parser = CelParser.new
  status = parser.parse(lexer)
  status.should eq(0), "Parse failed: #{source}"
  Cel::Program.new(Cel::ParserHelpers.parse_result)
end

describe "Built-in Functions" do
  describe "size" do
    it "returns size of a string" do
      program = compile("'hello'.size()")
      result = program.execute(Cel::Context.default)
      result.should eq(Cel::Value.int(5_i64))
    end

    it "returns size of bytes" do
      program = compile("b'abc'.size()")
      result = program.execute(Cel::Context.default)
      result.should eq(Cel::Value.int(3_i64))
    end
  end

  describe "contains" do
    it "checks string contains substring" do
      program = compile("'hello'.contains('ell')")
      result = program.execute(Cel::Context.default)
      result.as_bool.should be_true
    end

    it "returns false for missing substring" do
      program = compile("'hello'.contains('xyz')")
      result = program.execute(Cel::Context.default)
      result.as_bool.should be_false
    end
  end

  describe "startsWith" do
    it "checks prefix" do
      program = compile("'hello'.startsWith('hel')")
      result = program.execute(Cel::Context.default)
      result.as_bool.should be_true
    end

    it "returns false for wrong prefix" do
      program = compile("'hello'.startsWith('xyz')")
      result = program.execute(Cel::Context.default)
      result.as_bool.should be_false
    end
  end

  describe "endsWith" do
    it "checks suffix" do
      program = compile("'hello'.endsWith('llo')")
      result = program.execute(Cel::Context.default)
      result.as_bool.should be_true
    end

    it "returns false for wrong suffix" do
      program = compile("'hello'.endsWith('xyz')")
      result = program.execute(Cel::Context.default)
      result.as_bool.should be_false
    end
  end

  describe "type conversions" do
    it "int converts string to int" do
      program = compile("int('42')")
      result = program.execute(Cel::Context.default)
      result.should eq(Cel::Value.int(42_i64))
    end

    it "double converts string to double" do
      program = compile("double('3.14')")
      result = program.execute(Cel::Context.default)
      result.as_f64.should eq(3.14)
    end

    it "string converts int to string" do
      program = compile("string(42)")
      result = program.execute(Cel::Context.default)
      result.as_string.should eq("42")
    end
  end
end
