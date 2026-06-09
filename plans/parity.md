# CEL-CR Parity Plan

> **Source of truth:** [cel-rust v0.13.0](https://github.com/cel-rust/cel-rust) at `vendor/cel-rust/`
> **Updated:** 2026-06-09
> **Base manifests:** `plans/inventory/rust_*.tsv`

## Status Summary

| Area | Items | Status |
|------|-------|--------|
| Source API surfaces | 579 | ~80% ported |
| Tests | 90 | ~80% ported |
| Port inventory total | 669 | ~70% ported |

---

## Features

### 1. Core Value Types
[x] **Done.** Bool, Null, Int, UInt, Double, String, Bytes, Optional, List, Map, Value, Type.

### 2. AST and Operators
[x] **Done.** All 13 node types, SourceInfo, operator constants.

### 3. Object System
[x] **Done.** Comparison, arithmetic, cross-type ops, short-circuit eval, indexing, select.

### 4. Parser
[x] **Done.** LALR parser via lrama.cr, 30+ expression types, comments, bad input errors.

### 5. Context
[x] **Done.** Variable/function storage, scoping, VariableResolver.

### 6. Built-in Functions (29 of 33)
[x] **Done.** size, contains, startsWith, endsWith, max, min, matches, duration, timestamp, string, int, uint, double, bytes, optional.of, optional.none, optional.ofNonZeroValue, optional.hasValue, optional.value, optional.or, optional.orValue, getFullYear, getMonth, getDate, getDayOfWeek, getHours, getMinutes, getSeconds.

### 7. JSON Support
[x] **Done.** Value#to_json with all types (null, bool, int, uint, float, string, bytes/base64, list, map, duration, timestamp).

### 8. Duration
[x] **Done.** Parse and format with IO-aware output.

### 9. Top-Level API
[x] **Done.** Program.compile (via lrama + macro expander), Program#execute, Program#references.

### 10. String Escape Utilities
[x] **Done.** `Cel::StringParser.unescape` handles `\n`, `\t`, `\r`, `\f`, `\\`, `\"`, `\'`, `\xNN`, `\uNNNN`.

### 11. Timestamp Support
[x] **Done.** `timestamp()` builtin, Value::Timestamp, RFC 3339 parsing, JSON serialization. Comparison, add/sub with Duration, Timestamp-Timestamp subtraction yielding Duration. 7 field accessors.

### 12. Macros (6 of 6)
[x] **Done.** has, exists, all, filter, exists_one, map (with optional filter predicate).

### 13. Parameterized Types
[x] **Done.** CelType.new_list_type, new_map_type, new_opaque_type.

### 14. Cross-Type Operations
[x] **Done.** Add, sub, mul, div with int/float, int/uint promotion. IN operator for list/map.

### 15. Timestamp Arithmetic
[x] **Done.** Timestamp+Duration, Duration+Timestamp, Timestamp-Duration, Timestamp-Timestamp→Duration.

### 16. NaN Semantics (IEEE 754)
[x] **Done.** NaN==NaN is false, NaN comparisons raise ValuesNotComparable. double('NaN'), double('Infinity') supported.

### 17. Type-Level Classes
[x] **Done.** CelDuration (wraps Time::Span), CelTimestamp (wraps Time). DURATION_TYPE, TIMESTAMP_TYPE constants.

### 18. Generic Serializer
[x] **Done.** Catch-all `to_value(val)` fallback converts unknown types to string.

---

## Remaining Features

### 19. Missing Built-in Functions (4 remaining)

| Function | Description |
|----------|-------------|
| `optional.or` optional form | `optional.or(opt1, opt2)` global call (method form works) |
| `getMilliseconds` | Timestamp millisecond accessor |
| `getDayOfYear` | Timestamp day-of-year accessor |
| Variadic max/min | max/min with 3+ args, list args, or no args |

- [ ] Implemented

### 20. Escaped String Support in Lexer
The lrama lexer uses simple regex `'[^']*'` which cannot handle escaped quotes inside strings (e.g. `'it\'s'`). Full support requires a pre-processing step or custom lexer.

- **Decision:** `deferred` — workaround is to use opposite quote style or triple-quoted strings.
- [ ] Deferred

### 21. Map Value Iteration in Comprehensions
`exists`/`all`/`map`/`filter` on map targets only iterates list targets. Map values are not iterable in comprehensions.

- **Decision:** `deferred` — list comprehensions work. Map iteration requires key-value pair support.
- [ ] Deferred

### 22. Serde / Serialization
`intentional_divergence` — `Serializer.to_value` with explicit type overloads. Full automatic serialization (serde) is deferred.

### 23. Magic / Argument Extraction
`intentional_divergence` — Crystal uses `Proc(Value, Value?, Value)` via `Context#add_function`. The Rust magic extraction system is not applicable.

### 24. Resolvers
`src/resolvers.rs` — type resolution for expressions (61 lines). Not needed for current architecture.

### 25. ANTLR Parser (gen/)
`intentional_divergence` — Replaced by lrama LALR grammar.

### 26. Objects Edge Cases
These tests are already covered by integration tests:
- `test_heterogeneous_compare` — [x] Covered
- `test_float_compare` — [x] Covered
- `test_and_ignores_err` — [x] Covered
- `test_or_ignores_err` — [x] Covered
- `test_size_fn_var` — [x] Covered
- `test_function_identifier` — [x] Covered
- `invalid_int_math` — [x] `skipped` (Crystal wraps, not raises)
- `invalid_uint_math` — [x] `skipped` (Crystal wraps, not raises)
- `opaque_eq` — [x] `intentional_divergence` (no opaque type support)
- `test_json` — [x] `intentional_divergence` (requires serde)
- `test_opaque_fn` — [x] `intentional_divergence` (no opaque type support)
- `test_optional` — [x] `intentional_divergence` (parser enable_optional_syntax flag)

---

## Quick Wins (git-sized)

| # | Feature | Effort | Status |
|---|---------|--------|--------|
| 1 | String escape utilities | Small | [x] |
| 2 | `test_parameterized_type` spec | Small | [x] |
| 3 | Timestamp parsing + builtin | Medium | [x] |
| 4 | `filter` macro | Medium | [x] |
| 5 | Heterogeneous compare tests | Small | [x] |
| 6 | AND short-circuit error suppression | Small | [x] |
| 7 | `exists_one` macro | Small | [x] |
| 8 | `map` macro + filter predicate | Small | [x] |
| 9 | `optional.hasValue()` builtin | Small | [x] |
| 10 | `optional.value()` builtin | Small | [x] |
| 11 | `optional.ofNonZeroValue()` builtin | Small | [x] |
| 12 | `reference_to_value` conversion test | Small | [x] |
| 13 | Arithmetic order of operations | Small | [x] |
| 14 | `test_bad_input` parser test | Small | [x] |
| 15 | CelDuration/CelTimestamp type-level classes | Small | [x] |
| 16 | `optional.orValue()` / `optional.or()` builtins | Small | [x] |
| 17 | Timestamp field accessors (7 of 9) | Small | [x] |
| 18 | `test_comments` parser test | Small | [x] |
| 19 | `test_matches_err` regex error test | Small | [x] |
| 20 | `test_float_compare` and NaN semantics | Small | [x] |
| 21 | `test_contains` list/string/map | Small | [x] |
| 22 | `test_timestamp` arithmetic and comparison | Small | [x] |
| 23 | `test_chrono_string` duration/timestamp to string | Small | [x] |
| 24 | `test_exists` / `test_all` list comprehensions | Small | [x] |
| 25 | `test_max` / `test_min` basic cases | Small | [x] |
| 26 | `test_timestamp_variable` | Small | [x] |
| 27 | `test_starts_with` / `test_ends_with` | Small | [x] |
| 28 | End-to-end resource access control test | Small | [x] |
| 29 | Generic serializer fallback for unknown types | Small | [x] |
| 30 | List indexing edge cases (bounds, negative, uint) | Small | [x] |
| 31 | JSON round-trip tests | Small | [x] |

## Conventions

- `ported` = Crystal implementation exists with matching tests
- `partial` = partial implementation, tests not yet complete
- `intentional_divergence` = documented and approved deviation
- `skipped` = not applicable or deferred with rationale
- `deferred` = planned but not yet implemented
