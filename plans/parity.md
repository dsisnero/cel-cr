# CEL-CR Parity Plan

> **Source of truth:** [cel-rust v0.13.0](https://github.com/cel-rust/cel-rust) at `vendor/cel-rust/`
> **Updated:** 2026-06-08
> **Base manifests:** `plans/inventory/rust_*.tsv`

## Status Summary

| Area | Items | Status |
|------|-------|--------|
| Source API surfaces | 579 | ~60% ported |
| Tests | 90 | ~50% ported |
| Port inventory total | 669 | ~50% ported |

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

### 6. Built-in Functions
[x] **Done.** 15 functions + 3 macros (has, exists, all).

### 7. JSON Support
[x] **Done.** Value#to_json with all types.

### 8. Duration
[x] **Done.** Parse and format.

### 9. Top-Level API
[x] **Done.** Program.compile, execute, references.

---

## Remaining Features

### 10. String Escape Utilities
Port string unescaping from `src/parser/parse.rs`. Handle escape sequences in string literals (quoted, raw, bytes).

- **Upstream tests:** `double_quotes_interprets_escapes`, `raw_string_does_not_interpret_escapes`, `single_quotes_interprets_escapes`, `parses_bytes`
- [ ] Implemented

### 11. Serialization (ser.rs)
Port full `to_value` with struct/tuple/option/newtype support. The basic serializer exists; needs struct field mapping and full serde-equivalent coverage.

- **Upstream tests:** `test_json_data_conversion`, `test_maps`, `test_newtype`, `test_options`, `test_structs`, `test_time_json`, `test_time_types`, `test_tuples`, `test_unit`
- [ ] Implemented

### 12. Timestamp Support
Port timestamp parsing (RFC 3339) and formatting. Add `timestamp` built-in function. Wire into Value type.

- **Upstream tests:** `test_timestamp`, `test_timestamp_variable`, `test_chrono_string`, `test_time_json`, `test_time_types`
- [ ] Implemented

### 13. Remaining Built-in Functions
Port `filter`, `map`, `exists_one` macros. These create comprehension nodes but need proper loop-step logic for list accumulation (map) and conditional filtering (filter).

- **Upstream tests:** `test_exists_one`, `test_filter`, `test_map`
- [ ] Implemented

### 14. Objects Edge Cases
Port remaining objects.rs tests: `invalid_int_math`, `invalid_uint_math`, `opaque_eq`, `reference_to_value`, `test_json`, `test_opaque_fn`, `test_optional`, `test_size_fn_var`, `test_value_holder_dbg`.

- **Upstream tests:** 9 tests
- [ ] Implemented

### 15. Parser Edge Cases
Port parser edge case tests: `recursion_limits`, `test_bad_input`, `test_comments`.

- **Upstream tests:** 3 tests
- [ ] Implemented

### 16. List Type Tests
Port list indexing trait tests: `errs_out_of_index`, `errs_unexpected_type`, `get`, `list_has_indexer`, `steal`, `try_into_slice`, `try_into_vec`.

- **Upstream tests:** 7 tests
- [ ] Implemented

### 17. Magic/Runtime
The upstream `magic.rs` uses Rust proc macros for automatic function argument extraction from signatures. This is a Rust-specific feature. In Crystal, functions are registered as `Proc` objects with explicit argument handling.

- **Decision:** `intentional_divergence` — Crystal uses `Proc(Value, Value?, Value)` registration via `Context#add_function`. The Rust magic extraction system is not applicable.
- [x] Intentional divergence

### 18. Serde
The upstream `ser.rs` uses Rust's serde framework for automatic serialization of user types. Crystal does not have an equivalent trait system.

- **Decision:** `intentional_divergence` — `Serializer.to_value` provides manual Crystal type → CEL Value conversion with explicit overloads. Full automatic serialization is deferred.
- [x] Intentional divergence

---

## Quick Wins (git-sized)

These are small, completable features suitable for single commits:

| # | Feature | Effort | Impact |
|---|---------|--------|--------|
| 1 | String escape utilities from parse.rs | Small | Parser correctness |
| 2 | `test_parameterized_type` spec | Small | Type system coverage |
| 3 | List `steal` spec (matching upstream) | Small | Trait coverage |
| 4 | `test_opaque_fn` spec | Small | Opaque type coverage |
| 5 | `test_size_fn_var` spec | Small | Function coverage |
| 6 | `test_function_identifier` spec | Small | Ident coverage |
| 7 | `invalid_int_math` / `invalid_uint_math` | Small | Error coverage |
| 8 | `reference_to_value` conversion test | Small | Conversion coverage |
| 9 | Timestamp parsing + `timestamp()` builtin | Medium | User-facing |
| 10 | `filter` macro implementation | Medium | User-facing |

## Conventions

- `ported` = Crystal implementation exists with matching tests
- `partial` = partial implementation, tests not yet complete
- `intentional_divergence` = documented and approved deviation
- `skipped` = not applicable or deferred with rationale
