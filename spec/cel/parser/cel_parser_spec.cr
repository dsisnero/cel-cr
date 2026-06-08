require "../../spec_helper"
require "../../../src/cel/parser/cel_parser"

describe "CelParser" do
  before_each { Cel::ParserHelpers.clear! }

  it "parses an integer literal" do
    result = parse("42")
    result.expr.kind.should eq(Cel::AST::ExprKind::Literal)
  end

  it "parses a simple ident" do
    result = parse("foo")
    result.expr.kind.should eq(Cel::AST::ExprKind::Ident)
    result.expr.ident.should eq("foo")
  end

  it "parses a string literal" do
    result = parse("'hello'")
    result.expr.kind.should eq(Cel::AST::ExprKind::Literal)
  end

  it "parses addition" do
    result = parse("1 + 2")
    result.expr.kind.should eq(Cel::AST::ExprKind::Call)
  end

  it "parses parenthesized expression" do
    result = parse("(1 + 2)")
    result.expr.kind.should eq(Cel::AST::ExprKind::Call)
  end

  it "parses member access" do
    result = parse("foo.bar")
    result.expr.kind.should eq(Cel::AST::ExprKind::Select)
  end

  it "parses index access" do
    result = parse("foo[0]")
    result.expr.kind.should eq(Cel::AST::ExprKind::Call)
  end

  it "parses function call" do
    result = parse("size(foo)")
    result.expr.kind.should eq(Cel::AST::ExprKind::Call)
  end

  it "parses boolean literals" do
    parse("true").expr.kind.should eq(Cel::AST::ExprKind::Literal)
    parse("false").expr.kind.should eq(Cel::AST::ExprKind::Literal)
  end

  it "parses null literal" do
    parse("null").expr.kind.should eq(Cel::AST::ExprKind::Literal)
  end

  it "parses logical expression" do
    result = parse("true || false")
    result.expr.kind.should eq(Cel::AST::ExprKind::Call)
  end

  it "parses comparison" do
    result = parse("1 < 2")
    result.expr.kind.should eq(Cel::AST::ExprKind::Call)
  end
end

private def parse(source : String) : Cel::AST::IdedExpr
  Cel::ParserHelpers.clear!
  lexer = CelParserLexer.new(source)
  parser = CelParser.new
  status = parser.parse(lexer)
  status.should eq(0), "Parse failed with status #{status}"
  result = Cel::ParserHelpers.parse_result
  Cel::ParserHelpers.clear!
  result
end
