# Changelog

All notable changes to cel-cr.

## [0.2.0] — 2026-06-09

### Added
- Single `require "cel"` entry point (auto-loads parser)
- LALR CEL parser via lrama.cr (replaces ANTLR)
- Full CEL expression evaluation engine with short-circuit &&, ||, lazy ternary
- 31 built-in functions: size, contains, startsWith, endsWith, max, min, matches, duration, timestamp, string, int, uint, double, bytes, optional.of, optional.none, optional.ofNonZeroValue, optional.hasValue, optional.value, optional.or, optional.orValue, getFullYear, getMonth, getDate, getDayOfWeek, getDayOfYear, getHours, getMinutes, getSeconds, getMilliseconds
- 6 macros: has(), exists(), all(), filter(), exists_one(), map() with optional filter predicate
- Comprehension evaluation with iteration, accumulator variables, and map value support
- Cross-type numeric arithmetic: int+float, float-int, int*uint, etc.
- IN operator for list containment and map key checking
- Timestamp support: RFC 3339 parsing, comparison, Duration arithmetic, 9 field accessors
- Duration parsing and formatting
- JSON serialization for all 12 value types (null through timestamp)
- String escape utilities (\n, \t, \r, \f, \\, \", \', \xNN, \uNNNN)
- NaN semantics matching IEEE 754 (NaN != NaN, NaN comparisons raise error)
- Map field access via dot notation: `foo.bar`, `foo.bar.baz`
- List indexing: `arr[0]`, `arr[?0]` with bounds checking
- Map indexing: `m['key']`
- Map literal expressions: `{'a': 42}`
- List literal expressions: `[1, 2, 3]`
- User-defined functions via `Context#add_function`
- Variable scoping with parent-child contexts
- Expression reference extraction: `Program#references`
- Crystal primitive serialization: `Serializer.to_value` with generic fallback
- All 22 ExecutionError variants
- ParseError and ParseErrors types
- CelDuration and CelTimestamp type-level wrapper classes
- CelType parameterized types (new_list_type, new_map_type, new_opaque_type)

### Ported Modules (32 files)
- `src/cel.cr` — Shard entry point
- `src/cel-cr.cr` — Core requires
- `src/cel/kind.cr` — Type kind enum (20 variants)
- `src/cel/cel_type.cr` — Type descriptor struct
- `src/cel/traits.cr` — Trait bitmask constants and type definitions
- `src/cel/cel_value.cr` — Abstract base CelValue class
- `src/cel/cel_bool.cr`, `cel_null.cr`, `cel_int.cr`, `cel_uint.cr`, `cel_double.cr` — Core types
- `src/cel/cel_string.cr`, `cel_bytes.cr`, `cel_list.cr`, `cel_map.cr` — Container types
- `src/cel/cel_optional.cr`, `cel_duration.cr`, `cel_timestamp.cr` — Wrapper types
- `src/cel/value.cr` — Runtime Value class with 12 variants
- `src/cel/execution_error.cr` — 22 error variants with factory methods
- `src/cel/ast.cr` — 13 AST node types, SourceInfo, operators
- `src/cel/operators.cr` — Operator constants and lookup
- `src/cel/context.cr` — Variable/function context with scoping
- `src/cel/builtins.cr` — 31 built-in function implementations
- `src/cel/serializer.cr` — Crystal type to CEL Value conversion
- `src/cel/duration.cr` — Duration string parse/format
- `src/cel/string_parser.cr` — String escape utility
- `src/cel/macros.cr` — Macro expander for 6 CEL macros
- `src/cel/references.cr` — Expression reference extraction
- `src/cel/program.cr` — Program.compile/execute API
- `src/cel/parser_errors.cr` — Parser error types
- `src/cel/parser/cel.y` — LALR grammar for lrama.cr
- `src/cel/parser/helpers.cr` — Parser node storage helpers
- `src/cel/parser/cel_parser.cr` — Generated LALR parser

### Tests
- 412 specs, 0 failures, 0 lint issues
- 157 integration tests matching upstream cel-rust test patterns
- Unit tests for all core types, Value, Context, Duration, Serializer, AST, StringParser

### Tooling
- `make format` / `make lint` / `make test` / `make fmt-docs`
- `.ameba.yml` with upstream-parity naming rule exceptions
- `.rumdl.toml` with line_length=180, code block linting enabled
- Parity plan tracking 669 upstream items across 82 commits
