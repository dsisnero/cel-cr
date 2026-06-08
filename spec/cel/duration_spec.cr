require "../spec_helper"

describe "Duration" do
  describe "parse_duration" do
    it "parses hours" do
      d = Cel::Duration.parse("1h")
      d.should_not be_nil
      d.not_nil!.total_hours.should be_close(1.0, 0.01)
    end

    it "parses minutes" do
      d = Cel::Duration.parse("30m")
      d.should_not be_nil
      d.not_nil!.total_minutes.should be_close(30.0, 0.01)
    end

    it "parses seconds" do
      d = Cel::Duration.parse("45s")
      d.should_not be_nil
      d.not_nil!.total_seconds.should be_close(45.0, 0.01)
    end

    it "parses combined duration" do
      d = Cel::Duration.parse("1h30m")
      d.should_not be_nil
      d.not_nil!.total_seconds.should be_close(5400.0, 0.1)
    end

    it "parses fractional hours" do
      d = Cel::Duration.parse("1.5h")
      d.should_not be_nil
      d.not_nil!.total_seconds.should be_close(5400.0, 0.1)
    end

    it "parses milliseconds" do
      d = Cel::Duration.parse("500ms")
      d.should_not be_nil
      d.not_nil!.total_milliseconds.should be_close(500.0, 1.0)
    end

    it "parses negative duration" do
      d = Cel::Duration.parse("-1h")
      d.should_not be_nil
      d.not_nil!.total_hours.should be_close(-1.0, 0.01)
    end

    it "parses zero" do
      d = Cel::Duration.parse("0")
      d.should_not be_nil
      d.not_nil!.total_seconds.should eq(0.0)
    end
  end

  describe "format_duration" do
    it "formats hours" do
      Cel::Duration.format(Time::Span.new(hours: 1, minutes: 30)).should eq("1h30m0s")
    end

    it "formats zero" do
      Cel::Duration.format(Time::Span.new).should eq("0s")
    end
  end
end
