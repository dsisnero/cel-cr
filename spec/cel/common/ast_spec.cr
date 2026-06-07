require "../../spec_helper"

describe Cel::AST::Expr do
  it "creates unspecified by default" do
    expr = Cel::AST::Expr.new
    expr.kind.should eq(Cel::AST::ExprKind::Unspecified)
  end

  it "creates ident expression" do
    expr = Cel::AST::Expr.ident("foo")
    expr.kind.should eq(Cel::AST::ExprKind::Ident)
    expr.ident.should eq("foo")
  end

  it "creates literal expression" do
    lit = Cel::AST::LiteralValue.int(Cel::CelInt.new(42_i64))
    expr = Cel::AST::Expr.literal(lit)
    expr.kind.should eq(Cel::AST::ExprKind::Literal)
  end

  it "creates call expression" do
    call = Cel::AST::CallExpr.new("size")
    expr = Cel::AST::Expr.call(call)
    expr.kind.should eq(Cel::AST::ExprKind::Call)
  end

  it "creates list expression" do
    list = Cel::AST::ListExpr.of([] of Cel::AST::IdedExpr)
    expr = Cel::AST::Expr.list(list)
    expr.kind.should eq(Cel::AST::ExprKind::List)
  end

  it "creates select expression" do
    operand = Cel::AST::IdedExpr.new(1_u64)
    sel = Cel::AST::SelectExpr.new(operand, "bar")
    expr = Cel::AST::Expr.select(sel)
    expr.kind.should eq(Cel::AST::ExprKind::Select)
  end
end

describe Cel::AST::LiteralValue do
  it "creates null literal" do
    lit = Cel::AST::LiteralValue.null
    lit.kind.should eq(Cel::AST::LiteralValueKind::Null)
  end

  it "to_val returns CelValue" do
    lit = Cel::AST::LiteralValue.int(Cel::CelInt.new(42_i64))
    val = lit.to_val
    val.should be_a(Cel::CelInt)
  end
end

describe Cel::AST::SourceInfo do
  it "stores and retrieves offsets" do
    info = Cel::AST::SourceInfo.new("")
    info.add_offset(1_u64, 0_u32, 5_u32)
    offset = info.offset_for(1_u64)
    offset.should eq({0_u32, 5_u32})
  end

  it "returns nil for unknown id" do
    info = Cel::AST::SourceInfo.new("")
    info.offset_for(99_u64).should be_nil
  end

  it "computes position from offset" do
    info = Cel::AST::SourceInfo.new("hello\nworld")
    info.add_offset(1_u64, 6_u32, 10_u32)
    pos = info.pos_for(1_u64)
    pos.should eq({2_i64, 1_i64})
  end

  it "returns snippet by line" do
    info = Cel::AST::SourceInfo.new("line1\nline2\nline3")
    info.snippet(1_i64).should eq("line2")
  end
end

describe "Cel::AST Operators" do
  it "finds known operator" do
    Cel::AST.find_operator("+").should eq(Cel::AST::ADD)
  end

  it "returns nil for unknown operator" do
    Cel::AST.find_operator("??").should be_nil
  end

  it "has all standard operators" do
    Cel::AST.find_operator("-").should eq(Cel::AST::SUBTRACT)
    Cel::AST.find_operator("==").should eq(Cel::AST::EQUALS)
    Cel::AST.find_operator("in").should eq(Cel::AST::IN)
  end
end
