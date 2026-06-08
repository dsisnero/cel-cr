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

describe "Expression Evaluation" do
  describe "short-circuit evaluation" do
    it "AND short-circuits on false" do
      ctx = Cel::Context.empty
      ctx.add_variable_from_value("x", 1_i64)
      program = compile("false && (x == 0)")
      result = program.execute(ctx)
      result.as_bool.should be_false
    end

    it "AND evaluates right side when left is true" do
      ctx = Cel::Context.empty
      ctx.add_variable_from_value("x", 42_i64)
      program = compile("true && x == 42")
      result = program.execute(ctx)
      result.as_bool.should be_true
    end

    it "OR short-circuits on true" do
      ctx = Cel::Context.empty
      program = compile("true || (1 / 0)")
      result = program.execute(ctx)
      result.as_bool.should be_true
    end

    it "OR evaluates right side when left is false" do
      ctx = Cel::Context.empty
      program = compile("false || true")
      result = program.execute(ctx)
      result.as_bool.should be_true
    end
  end

  describe "string concatenation" do
    it "concatenates two strings" do
      program = compile("'hello' + ' world'")
      result = program.execute(Cel::Context.empty)
      result.as_string.should eq("hello world")
    end
  end

  describe "nested expressions" do
    it "evaluates nested arithmetic" do
      program = compile("2 * (3 + 4)")
      result = program.execute(Cel::Context.empty)
      result.should eq(Cel::Value.int(14_i64))
    end

    it "evaluates comparison chain" do
      program = compile("1 < 2 && 2 < 3")
      result = program.execute(Cel::Context.empty)
      result.as_bool.should be_true
    end
  end
end
