# CEL-CR Parity Plan

> **Source of truth:** [cel-rust v0.13.0](https://github.com/cel-rust/cel-rust) at `vendor/cel-rust/`
> **Updated:** 2026-06-09
> **Base manifests:** `plans/inventory/rust_*.tsv`

## Status Summary

| Area | Items | Status |
|------|-------|--------|
| Source API surfaces | 579 | ~70% ported |
| Tests | 90 | ~70% ported |
| Port inventory total | 669 | ~60% ported |

---

## Features

### 1. Core Value Types
[x] **Done.** Bool, Null, Int, UInt, Double, String, Bytes, Optional, List, Map, Value, Type.

### 2. AST and Operators
[x] **Done.** All 13 node types, SourceInfo, operator constants.

### 3. Object System
[x] **Done.** Comparison, arithmetic, cross-type ops, short-circuit eval, indexing, select.

### 4. Parser
[x] **Done.** LALR parser via lrama.cr, 30+ expression types.

### 5. Context
[x] **Done.** Variable/function storage, scoping, VariableResolver.

### 6. Built-in Functions (20 of 27)
[x] **Done.** size, contains, startsWith, endsWith, max, min, matches, duration, timestamp, string, int, uint, double, bytes, optional.of, optional.none, optional.ofNonZeroValue, optional.hasValue, optional.value, (20 total).

### 7. JSON Support
[x] **Done.** Value#to_json with all types (null, bool, int, uint, float, string, bytes/base64, list, map, duration, timestamp).

### 8. Duration
[x] **Done.** Parse and format with IO-aware output.

### 9. Top-Level API
[x] **Done.** Program.compile (via lrama parser + macro expander), Program#execute, Program#references.

### 10. String Escape Utilities
[x] **Done.** `Cel::StringParser.unescape` handles `\n`, `\t`, `\r`, `\f`, `\\`, `\"`, `\'`, `\xNN`, `\uNNNN`.

### 11. Timestamp Support
[x] **Done.** `timestamp()` builtin, Value::Timestamp, RFC 3339 parsing, JSON serialization.

### 12. Macros (6 of 6)
[x] **Done.** has, exists, all, filter, exists_one, map (with optional filter predicate).

### 13. Parameterized Types
[x] **Done.** CelType.new_list_type, new_map_type, new_opaque_type.

### 14. Cross-Type Operations
[x] **Done.** Add, sub, mul, div with int/float, int/uint promotion. IN operator for list/map.

---

## Remaining Features

### 15. Type-Level Duration and Timestamp Classes
Port `CelDuration` and `CelTimestamp` wrapper classes for AST `LiteralValue`. Currently only handled at the runtime `Value` level.

- **Vendor:** `src/common/types/duration.rs`, `src/common/types/timestamp.rs`
- [ ] Implemented

### 16. Missing Built-in Functions (7 remaining)

| Function | Description |
|----------|-------------|
| `optional.or` / `or` | Returns first optional if set, else second |
| `optional.orValue` / `orValue` | Returns value of optional, or default |
| `getFullYear` | Timestamp year accessor |
| `getMonth` | Timestamp month accessor |
| `getDate` | Timestamp date accessor |
| `getDayOfWeek` | Timestamp weekday accessor |
| `getHours` / `getMinutes` / `getSeconds` / `getMilliseconds` | Timestamp time accessors |

- [ ] Implemented

### 17. Objects Edge Cases (remaining)

| Test | Description |
|------|-------------|
| `invalid_int_math` | Integer arithmetic overflow |
| `invalid_uint_math` | UInt arithmetic overflow |
| `opaque_eq` | Opaque value equality |
| `test_json` | JSON round-trip from objects.rs |
| `test_opaque_fn` | Opaque function evaluation |
| `test_optional` | Optional value resolution |
| `test_value_holder_dbg` | Debug output |

- [ ] Implemented

### 18. List Trait Tests

| Test | Description |
|------|-------------|
| `list_has_indexer` | List supports indexer trait |
| `steal` | Remove element by index |
| `try_into_slice` | Convert list to slice |
| `try_into_vec` | Convert list to Vec |

- [ ] Implemented

### 19. Magic / Argument Extraction
`intentional_divergence` — Crystal uses `Proc(Value, Value?, Value)` via `Context#add_function`. The Rust magic extraction system is not applicable.

### 20. Serde / Serialization
`intentional_divergence` — `Serializer.to_value` with explicit type overloads. Full automatic serialization (serde) is deferred.

### 21. Resolvers
`src/resolvers.rs` — type resolution for expressions. Low priority.

### 22. ANTLR Parser (gen/)
`intentional_divergence` — Replaced by lrama LALR grammar.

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
| 14 | `invalid_int_math` / `invalid_uint_math` tests | Small | [ ] |
| 15 | `opaque_eq` test | Small | [ ] |
| 16 | `test_json` round-trip test | Small | [ ] |
| 17 | `test_optional` test | Small | [ ] |
| 18 | `test_value_holder_dbg` test | Small | [ ] |
| 19 | `test_bad_input` parser test | Small | [ ] |
| 20 | CelDuration/CelTimestamp type-level classes | Small | [ ] |
| 21 | `list_has_indexer` / `steal` / `try_into` tests | Small | [ ] |
| 22 | `optional.orValue()` builtin | Small | [ ] |

## Conventions

- `ported` = Crystal implementation exists with matching tests
- `partial` = partial implementation, tests not yet complete
- `intentional_divergence` = documented and approved deviation
- `skipped` = not applicable or deferred with rationale
