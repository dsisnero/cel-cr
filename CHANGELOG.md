# Changelog

All notable changes to cel-cr.

## [Unreleased]

### Added
- LALR CEL parser via lrama.cr (replaces ANTLR)
- Full CEL expression evaluation engine
- 15 built-in functions: size, contains, startsWith, endsWith, max, min, matches, duration, string, int, uint, double, bytes, optional.of, optional.none
- Macro expansion: has(), exists(), all()
- Comprehension evaluation with iteration and accumulator variables
- Cross-type numeric arithmetic: int+float, float-int, int*uint, etc.
- IN operator for list containment and map key checking
- Short-circuit evaluation for && and ||
- Lazy ternary conditional evaluation
- JSON serialization for all value types
- Duration parsing and formatting
- Map field access via dot notation: `foo.bar`
- List indexing: `arr[0]`, `arr[?0]`
- Map indexing: `m['key']`
- Map literal expressions: `{'a': 42}`
- List literal expressions: `[1, 2, 3]`
- User-defined functions via `Context#add_function`
- Variable scoping with parent-child contexts
- Expression reference extraction: `Program#references`
- Crystal primitive serialization: `Serializer.to_value`
- All 22 ExecutionError variants
- ParseError and ParseErrors types
- Runtime Value type with all 10 CEL value kinds

### Ported Modules
- `src/cel/kind.cr` — Type kind enum (20 variants)
- `src/cel/cel_type.cr` — Type descriptor struct
- `src/cel/traits.cr` — Trait bitmask constants and type definitions
- `src/cel/cel_value.cr` — Abstract base CelValue class
- `src/cel/cel_bool.cr` — Boolean type
- `src/cel/cel_null.cr` — Null type
- `src/cel/cel_int.cr` — Signed integer type
- `src/cel/cel_uint.cr` — Unsigned integer type
- `src/cel/cel_double.cr` — Double precision float
- `src/cel/cel_string.cr` — String type
- `src/cel/cel_bytes.cr` — Bytes/binary type
- `src/cel/cel_list.cr` — List container type
- `src/cel/cel_map.cr` — Map container type
- `src/cel/cel_optional.cr` — Optional wrapper
- `src/cel/value.cr` — Runtime Value (class, not struct)
- `src/cel/execution_error.cr` — All 22 error variants
- `src/cel/ast.cr` — Full AST node types and operators
- `src/cel/operators.cr` — Operator constants and lookup
- `src/cel/context.cr` — Variable/function context with scoping
- `src/cel/builtins.cr` — 15 built-in function implementations
- `src/cel/serializer.cr` — Crystal type to CEL Value conversion
- `src/cel/duration.cr` — Duration string parse/format
- `src/cel/macros.cr` — Macro expander (has, exists, all)
- `src/cel/references.cr` — Expression reference extraction
- `src/cel/program.cr` — Program.compile/execute API
- `src/cel/parser_errors.cr` — Parser error types
- `src/cel/parser/cel.y` — LALR grammar for lrama.cr
- `src/cel/parser/helpers.cr` — Parser node storage helpers

### Tests
- 311 specs, 0 failures, 0 lint issues
- 67 integration tests matching upstream patterns
- Unit tests for all core types, Value, Context, Duration, Serializer
