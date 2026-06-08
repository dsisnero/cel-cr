# Testing

## Running Tests

```bash
# All specs
make test

# Specific spec file
crystal spec spec/cel/value_spec.cr

# Specific example
crystal spec spec/cel/value_spec.cr:42

# Parser tests only
crystal spec spec/cel/parser/

# Integration tests only
crystal spec spec/cel/integration_spec.cr
```

## Test Organization

| Directory | Contents | Count |
|-----------|----------|-------|
| `spec/cel/common/types/` | Unit tests for each CEL type (bool, int, string, etc.) | 9 files |
| `spec/cel/parser/` | Parser generation and parse error tests | 2 files |
| `spec/cel/` | Context, value, serializer, eval, duration, JSON, integration | 5 files |

## Test Patterns

### Compile + Execute

```crystal
private def compile(source : String) : Cel::Program
  Cel::Program.compile(source)
end

private def test_script(script : String, ctx = Cel::Context.default) : Cel::Value
  program = compile(script)
  program.execute(ctx)
end
```

### Assert Helpers (in integration_spec.cr)

```crystal
private def assert_output(script, expected : Cel::Value, ctx = Cel::Context.default)
private def assert_true(script, ctx = Cel::Context.default)
private def assert_false(script, ctx = Cel::Context.default)
private def assert_error(script, ctx = Cel::Context.default)
```

### Parser Tests

```crystal
private def parse(source : String) : Cel::AST::IdedExpr
  Cel::ParserHelpers.clear!
  lexer = CelParserLexer.new(source)
  parser = CelParser.new
  status = parser.parse(lexer)
  status.should eq(0)
  Cel::ParserHelpers.parse_result
end
```

## Upstream Test Parity

Upstream tests are ported in `spec/cel/integration_spec.cr` under the `upstream parity tests` describe block. Key patterns:

- `size([1,2,3]) == 3` → `assert_output("size([1, 2, 3])", Cel::Value.int(3_i64))`
- `foo.bar == 1` → `assert_true("foo.bar == 1", ctx)`
- `arr[0] == 1` → `assert_true("arr[0] == 1", ctx)`
- `str[0]` → `assert_error("str[0]", ctx)`
- `missing == 1` → `assert_error("missing == 1")`

When porting a new upstream test:

1. Read the Rust test in `vendor/cel-rust/cel/src/`
2. Translate the assertion to Crystal using the helpers above
3. Use `Cel::Value.int(...)`, `Cel::Value.string(...)`, etc. for expected values
4. Add context variables via `ctx.add_variable_from_value` or `ctx.add_value`
5. Do not weaken assertions to make Crystal pass — fix the implementation instead

## Parser Regeneration Before Test Runs

The generated parser (`src/cel/parser/cel_parser.cr`) is not committed. Before running parser-dependent tests, ensure it exists:

```bash
test -f src/cel/parser/cel_parser.cr || \
  crystal run lib/lrama/src/lrama/main.cr -- \
    src/cel/parser/cel.y -o src/cel/parser/cel_parser.cr
```

## Quality Gate Sequence

```bash
make format    # required
make lint      # required
make test      # required — 311 examples, 0 failures
```
