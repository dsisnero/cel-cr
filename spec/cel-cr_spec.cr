require "./spec_helper"

describe Cel do
  it "has a version" do
    Cel::VERSION.should be_a(String)
    Cel::VERSION.should_not be_empty
  end
end
