require "../../spec_helper"

describe Cel::ParseError do
  it "creates with message" do
    err = Cel::ParseError.new("syntax error")
    err.message.should eq("syntax error")
  end

  it "creates with position" do
    err = Cel::ParseError.new("error", pos: {1_i64, 5_i64})
    err.pos.should eq({1_i64, 5_i64})
  end

  it "renders to string" do
    err = Cel::ParseError.new("bad token", pos: {2_i64, 3_i64})
    err.to_s.should contain("ParseError")
    err.to_s.should contain("2:3")
    err.to_s.should contain("bad token")
  end
end

describe Cel::ParseErrors do
  it "starts empty" do
    errors = Cel::ParseErrors.new
    errors.empty?.should be_true
  end

  it "collects errors" do
    errors = Cel::ParseErrors.new
    errors << Cel::ParseError.new("error 1")
    errors << Cel::ParseError.new("error 2")
    errors.size.should eq(2)
    errors.empty?.should be_false
  end

  it "is an Exception" do
    Cel::ParseErrors.new.should be_a(Exception)
  end
end

describe Cel::ExpressionReferences do
  it "detects variables" do
    refs = Cel::ExpressionReferences.new(Set{"foo"}, Set(String).new)
    refs.has_variable?("foo").should be_true
    refs.has_variable?("bar").should be_false
  end

  it "detects functions" do
    refs = Cel::ExpressionReferences.new(Set(String).new, Set{"size"})
    refs.has_function?("size").should be_true
    refs.has_function?("unknown").should be_false
  end

  it "lists variables" do
    refs = Cel::ExpressionReferences.new(Set{"foo", "bar"}, Set(String).new)
    vars = refs.variables
    vars.should contain("foo")
    vars.should contain("bar")
  end
end

describe "IdedExpr#references" do
  it "finds variables in ident expressions" do
    expr = Cel::AST::Expr.ident("foo")
    ided = Cel::AST::IdedExpr.new(1_u64, expr)
    refs = ided.references
    refs.has_variable?("foo").should be_true
  end

  it "ignores @-prefixed idents" do
    expr = Cel::AST::Expr.ident("@not_strictly_false")
    ided = Cel::AST::IdedExpr.new(1_u64, expr)
    refs = ided.references
    refs.has_variable?("@not_strictly_false").should be_false
  end

  it "finds functions in call expressions" do
    call = Cel::AST::CallExpr.new("size")
    expr = Cel::AST::Expr.call(call)
    ided = Cel::AST::IdedExpr.new(1_u64, expr)
    refs = ided.references
    refs.has_function?("size").should be_true
  end

  it "finds variables in nested select expressions" do
    operand = Cel::AST::IdedExpr.new(1_u64, Cel::AST::Expr.ident("foo"))
    sel = Cel::AST::SelectExpr.new(operand, "bar")
    expr = Cel::AST::Expr.select(sel)
    ided = Cel::AST::IdedExpr.new(2_u64, expr)
    refs = ided.references
    refs.has_variable?("foo").should be_true
  end
end
