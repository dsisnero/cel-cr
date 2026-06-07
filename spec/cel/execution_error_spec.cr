require "../spec_helper"

describe Cel::ExecutionError do
  it "creates no_such_overload" do
    err = Cel::ExecutionError.no_such_overload
    err.kind.should eq(Cel::ExecutionErrorKind::NoSuchOverload)
    err.error_message.should eq("No such overload")
  end

  it "creates no_such_key" do
    err = Cel::ExecutionError.no_such_key("baz")
    err.kind.should eq(Cel::ExecutionErrorKind::NoSuchKey)
    err.error_message.should eq("No such key: baz")
    err.details["key"].should eq("baz")
  end

  it "creates undeclared_reference" do
    err = Cel::ExecutionError.undeclared_reference("missing")
    err.kind.should eq(Cel::ExecutionErrorKind::UndeclaredReference)
    err.error_message.should contain("missing")
  end

  it "creates invalid_argument_count" do
    err = Cel::ExecutionError.invalid_argument_count(2, 3)
    err.kind.should eq(Cel::ExecutionErrorKind::InvalidArgumentCount)
    err.details["expected"].should eq("2")
    err.details["actual"].should eq("3")
  end

  it "creates division_by_zero" do
    err = Cel::ExecutionError.division_by_zero("42")
    err.kind.should eq(Cel::ExecutionErrorKind::DivisionByZero)
    err.error_message.should contain("42")
  end

  it "is an Exception" do
    Cel::ExecutionError.no_such_overload.should be_a(Exception)
  end
end
