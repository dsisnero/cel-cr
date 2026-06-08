require "../spec_helper"
require "../../src/cel/parser/cel_parser"

private def compile(source : String) : Cel::Program
  Cel::ParserHelpers.clear!
  lexer = CelParserLexer.new(source)
  parser = CelParser.new
  status = parser.parse(lexer)
  status.should eq(0), "Parse failed: #{source}"
  expr = Cel::ParserHelpers.parse_result
  Cel::Program.new(expr)
end

describe Cel::Program do
  describe ".compile" do
    it "compiles a simple expression" do
      program = compile("1 + 2")
      program.should be_a(Cel::Program)
    end

    it "compiles an identifier" do
      program = compile("foo")
      program.should be_a(Cel::Program)
    end
  end

  describe "#execute" do
    it "evaluates a literal integer" do
      program = compile("42")
      result = program.execute(Cel::Context.empty)
      result.should eq(Cel::Value.int(42_i64))
    end

    it "evaluates a literal string" do
      program = compile("'hello'")
      result = program.execute(Cel::Context.empty)
      result.as_string.should eq("hello")
    end

    it "evaluates a literal bool (true)" do
      program = compile("true")
      result = program.execute(Cel::Context.empty)
      result.as_bool.should be_true
    end

    it "evaluates a literal bool (false)" do
      program = compile("false")
      result = program.execute(Cel::Context.empty)
      result.as_bool.should be_false
    end

    it "evaluates null" do
      program = compile("null")
      result = program.execute(Cel::Context.empty)
      result.type_of.should eq(Cel::ValueType::Null)
    end

    it "resolves a variable from context" do
      ctx = Cel::Context.empty
      ctx.add_variable("foo", Cel::CelInt.new(42_i64))
      program = compile("foo")
      result = program.execute(ctx)
      result.should eq(Cel::Value.int(42_i64))
    end

    it "evaluates addition" do
      program = compile("1 + 2")
      result = program.execute(Cel::Context.empty)
      result.should eq(Cel::Value.int(3_i64))
    end

    it "evaluates subtraction" do
      program = compile("5 - 3")
      result = program.execute(Cel::Context.empty)
      result.should eq(Cel::Value.int(2_i64))
    end

    it "evaluates multiplication" do
      program = compile("3 * 4")
      result = program.execute(Cel::Context.empty)
      result.should eq(Cel::Value.int(12_i64))
    end

    it "evaluates division" do
      program = compile("10 / 2")
      result = program.execute(Cel::Context.empty)
      result.should eq(Cel::Value.int(5_i64))
    end
  end
end
