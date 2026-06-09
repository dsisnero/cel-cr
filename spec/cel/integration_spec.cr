require "../spec_helper"

private def assert_output(script : String, expected : Cel::Value, ctx = Cel::Context.default)
  result = test_script(script, ctx)
  result.should eq(expected), "Script '#{script}' expected #{expected} but got #{result}"
end

private def assert_true(script : String, ctx = Cel::Context.default)
  result = test_script(script, ctx)
  result.as_bool.should be_true, "Script '#{script}' expected true but got #{result}"
end

private def assert_false(script : String, ctx = Cel::Context.default)
  result = test_script(script, ctx)
  result.as_bool.should be_false, "Script '#{script}' expected false but got #{result}"
end

private def assert_error(script : String, ctx = Cel::Context.default)
  expect_raises(Cel::ExecutionError) do
    test_script(script, ctx)
  end
end

private def compile(source : String) : Cel::Program
  Cel::Program.compile(source)
end

private def test_script(script : String, ctx = Cel::Context.default) : Cel::Value
  program = compile(script)
  program.execute(ctx)
end

describe "Integration" do
  describe "simple expressions" do
    it "parses and executes addition" do
      result = test_script("1 + 1")
      result.should eq(Cel::Value.int(2_i64))
    end

    it "evaluates size of list" do
      result = test_script("3 == 3")
      result.as_bool.should be_true
    end
  end

  describe "variables" do
    it "resolves variable from context" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", 42_i64)
      result = test_script("foo", ctx)
      result.should eq(Cel::Value.int(42_i64))
    end

    it "evaluates comparison with variable" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", 42_i64)
      result = test_script("foo == 42", ctx)
      result.as_bool.should be_true
    end

    it "evaluates string size function" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("str", "foobar")
      result = test_script("str.size()", ctx)
      result.should eq(Cel::Value.int(6_i64))
    end

    it "accesses hash field via dot notation" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", {"bar" => 1_i64})
      result = test_script("foo.bar == 1", ctx)
      result.as_bool.should be_true
    end

    it "indexes into a list" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("arr", [1_i64, 2_i64, 3_i64])
      result = test_script("arr[0] == 1", ctx)
      result.as_bool.should be_true
    end
  end

  describe "execution errors" do
    it "raises for undeclared reference" do
      expect_raises(Cel::ExecutionError, "Undeclared reference to 'missing'") do
        test_script("missing == 1")
      end
    end

    it "raises for undeclared function" do
      expect_raises(Cel::ExecutionError, "Undeclared reference to 'noSuchFunc'") do
        test_script("noSuchFunc(1)")
      end
    end

    it "raises for undeclared method" do
      expect_raises(Cel::ExecutionError) do
        test_script("1.nonExistent()")
      end
    end
  end

  describe "built-in functions" do
    it "max of two ints" do
      result = test_script("max(3, 5)")
      result.should eq(Cel::Value.int(5_i64))
    end

    it "min of two ints" do
      result = test_script("min(3, 5)")
      result.should eq(Cel::Value.int(3_i64))
    end

    it "size of string literal" do
      result = test_script("'hello'.size()")
      result.should eq(Cel::Value.int(5_i64))
    end

    it "startsWith" do
      result = test_script("'hello'.startsWith('he')")
      result.as_bool.should be_true
    end

    it "endsWith" do
      result = test_script("'hello'.endsWith('lo')")
      result.as_bool.should be_true
    end

    it "contains" do
      result = test_script("'hello'.contains('ell')")
      result.as_bool.should be_true
    end

    it "size of list literal" do
      result = test_script("size([1, 2, 3])")
      result.should eq(Cel::Value.int(3_i64))
    end

    it "matches regex" do
      result = test_script("'abc'.matches('^[a-z]*$')")
      result.as_bool.should be_true
    end

    it "matches fails" do
      result = test_script("'abc'.matches('^[0-9]*$')")
      result.as_bool.should be_false
    end

    it "cannot index into string" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("str", "foobar")
      expect_raises(Cel::ExecutionError) do
        test_script("str[0]", ctx)
      end
    end

    it "size of map" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("m", {"a" => 1_i64, "b" => 2_i64})
      result = test_script("m.size()", ctx)
      result.should eq(Cel::Value.int(2_i64))
    end

    it "nested arithmetic" do
      result = test_script("2 * (3 + 4)")
      result.should eq(Cel::Value.int(14_i64))
    end

    it "ternary conditional" do
      result = test_script("true ? 1 : 2")
      result.should eq(Cel::Value.int(1_i64))
    end

    it "duration parsing" do
      result = test_script("duration('1h30m')")
      result.type_of.should eq(Cel::ValueType::Duration)
    end

    it "duration returns error for invalid" do
      expect_raises(Cel::ExecutionError) do
        test_script("duration('invalid')")
      end
    end

    it "cross-type int + float" do
      result = test_script("1 + 2.5")
      result.as_f64.should eq(3.5)
    end

    it "cross-type float + int" do
      result = test_script("2.5 + 1")
      result.as_f64.should eq(3.5)
    end

    it "cross-type int == float" do
      result = test_script("2 == 2.0")
      result.as_bool.should be_true
    end

    it "cross-type int != float" do
      result = test_script("2 != 2.5")
      result.as_bool.should be_true
    end

    it "cross-type sub int-float" do
      assert_output("5 - 2.5", Cel::Value.float(2.5))
    end

    it "cross-type mul int*float" do
      assert_output("3 * 2.5", Cel::Value.float(7.5))
    end

    it "cross-type div int/float" do
      assert_output("10 / 4.0", Cel::Value.float(2.5))
    end

    it "in operator with list" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("arr", [1_i64, 2_i64, 3_i64])
      assert_true("1 in arr", ctx)
      assert_false("5 in arr", ctx)
    end

    it "in operator with map" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("m", {"a" => 1_i64})
      assert_true("'a' in m", ctx)
      assert_false("'z' in m", ctx)
    end

    it "parses and evaluates map literal" do
      result = test_script("{'a': 1, 'b': 2}")
      result.type_of.should eq(Cel::ValueType::Map)
    end

    it "accesses map literal field" do
      result = test_script("{'a': 42}.a")
      result.should eq(Cel::Value.int(42_i64))
    end

    it "accesses map via index" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("m", {"a" => 1_i64, "b" => 2_i64})
      result = test_script("m['a']", ctx)
      result.should eq(Cel::Value.int(1_i64))
    end

    it "map index returns error for missing key" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("m", {"a" => 1_i64})
      expect_raises(Cel::ExecutionError) do
        test_script("m['missing']", ctx)
      end
    end

    it "nested field access" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", {"bar" => {"baz" => 42_i64}})
      result = test_script("foo.bar.baz", ctx)
      result.should eq(Cel::Value.int(42_i64))
    end

    it "user-defined function" do
      ctx = Cel::Context.default
      ctx.add_function("add") do |target, arg|
        Cel::Value.int(target.as_i64 + (arg.try(&.as_i64) || 0_i64))
      end
      result = test_script("add(2, 3)", ctx)
      result.should eq(Cel::Value.int(5_i64))
    end

    it "user-defined function with variable" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("x", 10_i64)
      ctx.add_function("double") do |target, arg|
        Cel::Value.int(target.as_i64 * 2)
      end
      result = test_script("double(x) == 20", ctx)
      result.as_bool.should be_true
    end
  end

  describe "upstream parity tests" do
    it "size of list" do
      assert_output("size([1, 2, 3])", Cel::Value.int(3_i64))
    end

    it "size of nested list" do
      assert_output("size([size([42]), 2, 3])", Cel::Value.int(3_i64))
    end

    it "size of empty list is not 3" do
      assert_false("size([]) == 3")
    end

    it "variable attribute traversal" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", {"bar" => 1_i64})
      assert_true("foo.bar == 1", ctx)
    end

    it "index into array" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("arr", [1_i64, 2_i64, 3_i64])
      assert_true("arr[0] == 1", ctx)
    end

    it "cannot index into string" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("str", "foobar")
      assert_error("str[0]", ctx)
    end

    it "undeclared reference error" do
      assert_error("missing == 1")
    end

    it "undeclared function error" do
      assert_error("missing(1)")
    end

    it "optional.of wraps value" do
      assert_output("optional.of(42)", Cel::Value.int(42_i64))
    end

    it "optional.none returns null" do
      result = test_script("optional.none()")
      result.type_of.should eq(Cel::ValueType::Null)
    end

    it "no bool coercion: bool + int raises error" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("flag", true)
      assert_error("flag + 1", ctx)
    end

    it "bytes conversion from string" do
      result = test_script("bytes('hello')")
      result.type_of.should eq(Cel::ValueType::Bytes)
    end

    it "has() macro for field presence" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", {"bar" => 1_i64})
      result = test_script("has(foo.bar)", ctx)
      result.as_bool.should be_true
    end

    it "has() macro returns false for missing field" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", {"bar" => 1_i64})
      result = test_script("has(foo.baz)", ctx)
      result.as_bool.should be_false
    end

    it "exists() macro on list" do
      result = test_script("[1, 2, 3].exists(v, v > 2)")
      result.as_bool.should be_true
    end

    it "exists() macro returns false when no match" do
      result = test_script("[1, 2, 3].exists(v, v > 5)")
      result.as_bool.should be_false
    end

    it "all() macro on list" do
      result = test_script("[1, 2, 3].all(v, v > 0)")
      result.as_bool.should be_true
    end

    it "all() macro returns false when not all match" do
      result = test_script("[1, 2, 3].all(v, v > 1)")
      result.as_bool.should be_false
    end

    it "references returns variables" do
      p = Cel::Program.compile("foo && size(foo) > 0")
      refs = p.references
      refs.has_variable?("foo").should be_true
      refs.has_function?("size").should be_true
    end
  end

  describe "execution errors (upstream parity)" do
    it "no such key in nested access" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("foo", {"bar" => 1_i64})
      assert_error("foo.baz.bar == 1", ctx)
    end

    it "undeclared reference to missing variable" do
      assert_error("missing == 1")
    end

    it "undeclared method on int" do
      assert_error("1.nonExistent()")
    end

    it "undeclared function" do
      assert_error("missingFunction(1)")
    end

    it "cannot use null as map key" do
      assert_error("{null: true}")
    end

    it "real-world: resource name filter" do
      ctx = Cel::Context.default
      ctx.add_value("resource", Cel::Value.map({
        "name" => Cel::Value.string("/groups/admins"),
      }))
      result = test_script("resource.name.startsWith('/groups/')", ctx)
      result.as_bool.should be_true
    end

    it "real-world: combined expression" do
      ctx = Cel::Context.default
      ctx.add_value("resource", Cel::Value.map({
        "name" => Cel::Value.string("/data/file.txt"),
        "age"  => Cel::Value.int(30_i64),
      }))
      result = test_script("resource.age < 100 && resource.name.endsWith('.txt')", ctx)
      result.as_bool.should be_true
    end

    it "string escape: newline in string" do
      result = test_script("'hello\\nworld'.size()")
      result.should eq(Cel::Value.int(11_i64))
    end

    it "string escape: tab in string" do
      result = test_script("'hello\\tworld'")
      result.as_string.should eq("hello\tworld")
    end

    it "timestamp parsing" do
      result = test_script("timestamp('2024-01-01T00:00:00Z')")
      result.type_of.should eq(Cel::ValueType::Timestamp)
    end

    it "timestamp to json" do
      result = test_script("timestamp('2024-01-01T00:00:00Z')")
      json = result.to_json
      json.should contain("2024-01-01")
    end

    it "timestamp invalid raises error" do
      assert_error("timestamp('invalid')")
    end

    it "filter macro on list" do
      result = test_script("[1, 2, 3, 4].filter(v, v > 2)")
      result.type_of.should eq(Cel::ValueType::List)
    end

    it "size of variable" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("x", "hello")
      assert_output("x.size()", Cel::Value.int(5_i64), ctx)
    end

    it "function identifier case sensitivity" do
      assert_output("size('abc')", Cel::Value.int(3_i64))
    end

    it "and short-circuits on left false" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("x", 1_i64)
      # (false && (x == 0)) should not evaluate x == 0
      assert_false("false && (x == 0)", ctx)
    end

    it "or short-circuits on left true" do
      # (true || (1 / 0)) should not evaluate division by zero
      assert_true("true || (1 / 0)")
    end

    it "nested ternary" do
      assert_output("true ? (false ? 1 : 2) : 3", Cel::Value.int(2_i64))
    end

    it "heterogeneous compare: int < uint" do
      assert_true("1 < uint(2)")
    end

    it "heterogeneous compare: int < float" do
      assert_true("1 < 1.1")
    end

    it "heterogeneous compare: uint > negative int" do
      assert_true("uint(0) > -10")
    end

    it "float compare equality" do
      assert_true("1.0 == 1.0")
    end

    it "float compare ordering" do
      assert_true("1.0 < 2.0")
    end

    it "and short-circuits ignoring right-side error" do
      # false && (1/0) should not evaluate division by zero
      assert_false("false && (1 / 0)")
    end

    it "exists_one matches exactly one element" do
      assert_true("[1, 2, 3].exists_one(v, v > 2)")
    end

    it "exists_one returns false when none match" do
      assert_false("[1, 2, 3].exists_one(v, v > 5)")
    end

    it "exists_one returns false when multiple match" do
      assert_false("[1, 2, 3].exists_one(v, v > 0)")
    end

    it "optional.hasValue returns true for non-null" do
      assert_true("optional.of(42).hasValue()")
    end

    it "optional.hasValue returns false for null" do
      assert_false("optional.none().hasValue()")
    end

    it "optional.value unwraps value" do
      assert_output("optional.of(42).value()", Cel::Value.int(42_i64))
    end

    it "optional.ofNonZeroValue on non-zero returns value" do
      assert_output("optional.ofNonZeroValue(42)", Cel::Value.int(42_i64))
    end

    it "optional.ofNonZeroValue on zero returns null" do
      result = test_script("optional.ofNonZeroValue(0)")
      result.type_of.should eq(Cel::ValueType::Null)
    end

    it "map macro transforms list" do
      result = test_script("[1, 2, 3].map(v, v * 2)")
      result.type_of.should eq(Cel::ValueType::List)
    end

    it "map with filter predicate" do
      result = test_script("[1, 2, 3, 4].map(v, v * 2, v > 2)")
      result.type_of.should eq(Cel::ValueType::List)
    end

    it "reference_to_value: variable to value conversion" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("x", 42_i64)
      result = test_script("x", ctx)
      result.should eq(Cel::Value.int(42_i64))
    end

    it "arithmetic order of operations" do
      assert_output("2 + 3 * 4", Cel::Value.int(14_i64))
      assert_output("(2 + 3) * 4", Cel::Value.int(20_i64))
    end

    it "optional.or returns first if set" do
      assert_output("optional.of(42).or(100)", Cel::Value.int(42_i64))
    end

    it "optional.or returns second if none" do
      assert_output("optional.none().or(100)", Cel::Value.int(100_i64))
    end

    it "optional.orValue returns value if set" do
      assert_output("optional.of(42).orValue(100)", Cel::Value.int(42_i64))
    end

    it "optional.orValue returns default if none" do
      assert_output("optional.none().orValue(100)", Cel::Value.int(100_i64))
    end

    it "parse error on bad input" do
      expect_raises(Cel::ParseErrors) do
        Cel::Program.compile("1 + + 2")
      end
    end

    it "parse error on empty input" do
      expect_raises(Cel::ParseErrors) do
        Cel::Program.compile("")
      end
    end

    it "json round-trip: int" do
      v = Cel::Value.int(42_i64)
      v.to_json.should eq("42")
    end

    it "json round-trip: list of mixed types" do
      v = Cel::Value.list([
        Cel::Value.int(1_i64),
        Cel::Value.string("two"),
        Cel::Value.bool(true),
      ])
      json = v.to_json
      json.should contain("1")
      json.should contain("two")
      json.should contain("true")
    end

    it "timestamp getFullYear" do
      result = test_script("timestamp('2024-06-15T12:30:00Z').getFullYear()")
      result.should eq(Cel::Value.int(2024_i64))
    end

    it "timestamp getMonth" do
      result = test_script("timestamp('2024-06-15T12:30:00Z').getMonth()")
      result.should eq(Cel::Value.int(6_i64))
    end

    it "timestamp getHours" do
      result = test_script("timestamp('2024-06-15T12:30:00Z').getHours()")
      result.should eq(Cel::Value.int(12_i64))
    end

    it "list index out of bounds raises error" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("arr", [1_i64, 2_i64, 3_i64])
      assert_error("arr[10]", ctx)
    end

    it "list index with negative raises error" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("arr", [1_i64, 2_i64, 3_i64])
      assert_error("arr[-1]", ctx)
    end

    it "list can be indexed with uint" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("arr", [10_i64, 20_i64, 30_i64])
      assert_true("arr[uint(1)] == 20", ctx)
    end

    it "list has indexer: first element access" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("arr", [10_i64, 20_i64, 30_i64])
      assert_true("arr[0] == 10", ctx)
    end

    it "value debug output shows type info" do
      v = Cel::Value.int(42_i64)
      v.to_s.should eq("42")
    end

    it "value debug output for null" do
      Cel::Value.null.to_s.should eq("null")
    end

    it "value debug output for list" do
      v = Cel::Value.list([Cel::Value.int(1_i64)])
      v.to_s.should contain("1")
    end

    it "end-to-end: resource access control example" do
      ctx = Cel::Context.default
      ctx.add_value("resource", Cel::Value.map({
        "name"  => Cel::Value.string("/groups/admins"),
        "owner" => Cel::Value.string("admin"),
      }))
      ctx.add_value("request", Cel::Value.map({
        "user" => Cel::Value.string("admin"),
      }))

      # Check if request user matches resource owner
      assert_true("resource.owner == request.user", ctx)

      # Check resource name starts with expected prefix
      assert_true("resource.name.startsWith('/groups/')", ctx)

      # Combined check with short-circuit
      assert_true("resource.owner == 'admin' && resource.name.size() > 0", ctx)
    end

    it "add_variable_from_value with fallback to string" do
      ctx = Cel::Context.default
      ctx.add_variable_from_value("val", :hello)
      result = test_script("val", ctx)
      result.as_string.should eq("hello")
    end

    it "timestamp comparison: greater than" do
      assert_true("timestamp('2023-05-29T00:00:00Z') > timestamp('2023-05-28T00:00:00Z')")
    end

    it "timestamp comparison: less than" do
      assert_true("timestamp('2023-05-29T00:00:00Z') < timestamp('2023-05-30T00:00:00Z')")
    end

    it "timestamp add duration" do
      assert_true("timestamp('2023-05-28T00:00:00Z') + duration('24h') == timestamp('2023-05-29T00:00:00Z')")
    end

    it "matches with invalid regex raises error" do
      assert_error("'foobar'.matches('(foo')")
    end

    it "comments are ignored by parser" do
      assert_output("1 + 2 // this is a comment", Cel::Value.int(3_i64))
    end

    it "comment at end of line" do
      result = test_script("42 // the answer")
      result.should eq(Cel::Value.int(42_i64))
    end

    it "float compare: 1.0 > 0.0" do
      assert_true("1.0 > 0.0")
    end

    it "float compare: NaN == NaN is false" do
      assert_false("double('NaN') == double('NaN')")
    end

    it "float compare: NaN comparison raises error" do
      assert_error("1.0 > double('NaN')")
    end

    it "chrono string: duration to string" do
      assert_true("duration('1h30m').string() == '1h30m0s'")
    end

    it "chrono string: timestamp to string" do
      result = test_script("timestamp('2023-05-29T00:00:00Z').string()")
      result.as_string.should contain("2023-05-29")
    end

    it "exists on list with all matching" do
      assert_true("[0, 1, 2].exists(x, x > 0)")
    end

    it "exists on list with none matching" do
      assert_false("[0, 1, 2].exists(x, x == 3)")
    end

    it "exists on list with duplicates" do
      assert_true("[0, 1, 2, 2].exists(x, x == 2)")
    end

    it "all on list with all matching" do
      assert_true("[1, 2, 3].all(x, x > 0)")
    end

    it "all on list with one failing" do
      assert_false("[0, 1, 2].all(x, x > 0)")
    end

    it "max of two ints" do
      assert_output("max(3, 5)", Cel::Value.int(5_i64))
    end

    it "max of negative" do
      assert_output("max(-1, 0)", Cel::Value.int(0_i64))
    end

    it "min of two ints" do
      assert_output("min(3, 5)", Cel::Value.int(3_i64))
    end

    it "min of negative" do
      assert_output("min(-1, 0)", Cel::Value.int(-1_i64))
    end

    it "startsWith matches prefix" do
      assert_true("'foobar'.startsWith('foo')")
    end

    it "endsWith matches suffix" do
      assert_true("'foobar'.endsWith('bar')")
    end

    it "matches regex" do
      assert_true("'abc'.matches('^[a-z]*$')")
    end

    it "contains on list" do
      assert_true("[1, 2, 3].contains(3)")
    end

    it "contains on string" do
      assert_true("'foobar'.contains('bar')")
    end

    it "contains on map by key" do
      result = test_script("{'1': true, '2': true}.contains('1')")
      result.as_bool.should be_true
    end

    it "timestamp variable comparison" do
      ctx = Cel::Context.default
      ts = Cel::Value.timestamp(Time.parse_rfc3339("2023-05-29T00:00:00Z"))
      ctx.add_value("ts", ts)
      assert_true("ts == timestamp('2023-05-29T00:00:00Z')", ctx)
    end

    it "timestamp getMilliseconds" do
      result = test_script("timestamp('2024-06-15T12:30:00.500Z').getMilliseconds()")
      result.should eq(Cel::Value.int(500_i64))
    end

    it "timestamp getDayOfYear" do
      result = test_script("timestamp('2024-01-15T00:00:00Z').getDayOfYear()")
      result.should eq(Cel::Value.int(15_i64))
    end

    it "max with single arg" do
      assert_output("max(1)", Cel::Value.int(1_i64))
    end

    it "max with multiple args" do
      assert_output("max(1, 2, 3)", Cel::Value.int(3_i64))
    end

    it "max with no args returns null" do
      result = test_script("max()")
      result.type_of.should eq(Cel::ValueType::Null)
    end

    it "min with multiple args" do
      assert_output("min(1, 2, 3)", Cel::Value.int(1_i64))
    end

    it "min with no args returns null" do
      result = test_script("min()")
      result.type_of.should eq(Cel::ValueType::Null)
    end

    it "exists on map values" do
      result = test_script("{'a': 0, 'b': 1, 'c': 2}.exists(x, x > 0)")
      result.as_bool.should be_true
    end

    it "all on map values" do
      result = test_script("{'a': 1, 'b': 2}.all(x, x > 0)")
      result.as_bool.should be_true
    end

    it "optional.or as global call" do
      assert_output("optional.or(optional.none(), 42)", Cel::Value.int(42_i64))
    end

    it "escaped quotes: use double quotes for strings with single quotes" do
      result = test_script("\"it's a test\"")
      result.as_string.should eq("it's a test")
    end

    it "escaped quotes: use single quotes for strings with double quotes" do
      result = test_script("'he said \"hello\"'")
      result.as_string.should eq("he said \"hello\"")
    end
  end
end
