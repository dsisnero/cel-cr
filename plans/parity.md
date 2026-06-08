# CEL-CR Parity Plan

> **Source of truth:** [cel-rust v0.13.0](https://github.com/cel-rust/cel-rust) at `vendor/cel-rust/`
> **Updated:** 2026-06-08
> **Base manifests:** `plans/inventory/rust_*.tsv`

## Status Summary

| Area | Items | Status |
|------|-------|--------|
| Source API surfaces | 579 | ~65% ported |
| Tests | 90 | ~60% ported |
| Port inventory total | 669 | ~55% ported |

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

### 6. Built-in Functions (16 of 27)
[x] **Done.** size, contains, startsWith, endsWith, max, min, matches, duration, timestamp, string, int, uint, double, bytes, optional.of, optional.none.

### 7. JSON Support
[x] **Done.** Value#to_json with all types.

### 8. Duration
[x] **Done.** Parse and format.

### 9. Top-Level API
[x] **Done.** Program.compile, execute, references.

### 10. String Escape Utilities
[x] **Done.** `Cel::StringParser.unescape` handles `\n`, `\t`, `\r`, `\f`, `\\`, `\"`, `\'`, `\xNN`, `\uNNNN`.

### 11. Timestamp Support
[x] **Done.** `timestamp()` builtin, Value::Timestamp, RFC 3339 parsing, JSON serialization.

### 12. Filter Macro
[x] **Done.** `[1,2,3].filter(v, v > 2)` with comprehension evaluation.

---

## Remaining Features

### 13. Type-Level Duration and Timestamp Classes
Port `CelDuration` and `CelTimestamp` wrapper classes (used in AST `LiteralValue`). Currently these are handled at the runtime `Value` level but not as AST literal types.

- **Vendor:** `src/common/types/duration.rs`, `src/common/types/timestamp.rs`
- **Tests:** None upstream for type-level classes
- [ ] Implemented

### 14. Missing Built-in Functions (4 remaining)
Port remaining functions from `src/functions.rs`:

| Function | Description | Status |
|----------|-------------|--------|
| `optional.ofNonZeroValue` | Returns optional only if value is non-zero | Missing |
| `optional.hasValue` / `hasValue` | Returns true if optional has a value | Missing |
| `optional.or` / `or` | Returns first optional if set, else second | Missing |
| `optional.orValue` / `orValue` | Returns value of optional, or default | Missing |
| `value` | Extracts the value from an optional | Missing |
| `exists_one` | Macro: exactly one element matches | Missing |
| `map` | Macro: transform list elements | Missing |
| `getFullYear`, `getMonth`, `getDate`, etc. | Timestamp field accessors (9 functions) | Missing |

- **Vendor:** `src/functions.rs` (remaining ~60%)
- **Tests:** `test_exists_one`, `test_map`, `test_timestamp`, `test_timestamp_variable`, `test_chrono_string`
- [ ] Implemented

### 15. Objects Edge Cases
Port remaining objects.rs tests. Many of these are already implicitly covered by integration tests.

| Test | Description | Status |
|------|-------------|--------|
| `test_heterogeneous_compare` | Cross-type comparison | [x] Covered |
| `test_float_compare` | Float ordering | [x] Covered |
| `test_and_ignores_err` | Short-circuit AND with error | [x] Covered |
| `test_or_ignores_err` | Short-circuit OR with error | [x] Covered |
| `test_short_circuit_and` | Short-circuit logic | [x] Covered |
| `test_function_identifier` | Function call ident resolution | [x] Covered |
| `test_size_fn_var` | Size of function argument | [x] Covered |
| `invalid_int_math` | Integer arithmetic overflow | Missing |
| `invalid_uint_math` | UInt arithmetic overflow | Missing |
| `opaque_eq` | Opaque value equality | Missing |
| `reference_to_value` | Reference conversion | Missing |
| `test_json` | JSON round-trip | Missing |
| `test_opaque_fn` | Opaque function | Missing |
| `test_optional` | Optional value resolution | Missing |
| `test_value_holder_dbg` | Debug output | Missing |

- [ ] Implemented

### 16. Magic / Argument Extraction
The upstream `magic.rs` uses Rust proc macros (`This`, `Arguments`, `Identifier`) to auto-extract function arguments from Rust function signatures. This is Rust-specific.

- **Decision:** `intentional_divergence` — Crystal uses `Proc(Value, Value?, Value)` with `Context#add_function`.
- [x] Intentional divergence

### 17. Serde / Serialization
The upstream `ser.rs` uses Rust's serde framework for automatic serialization of user types (structs, tuples, options, newtypes). Crystal has no equivalent.

- **Decision:** `intentional_divergence` — `Serializer.to_value` with explicit type overloads. Full auto-serialization is deferred.
- [x] Intentional divergence

### 18. Resolvers
The upstream `resolvers.rs` provides type resolution for expressions. Not yet ported.

- **Vendor:** `src/resolvers.rs`
- [ ] Implemented (low priority: used by function evaluation context)

### 19. ANTLR Parser (gen/)
The upstream uses ANTLR4-generated lexer/parser. Replaced by lrama LALR grammar.

- **Decision:** `intentional_divergence` — LALR grammar via lrama.cr.
- [x] Intentional divergence

---

## Quick Wins (git-sized)

| # | Feature | Effort | Status |
|---|---------|--------|--------|
| 1 | String escape utilities | Small | [x] |
| 2 | `test_parameterized_type` spec | Small | [x] |
| 3 | Timestamp parsing + builtin | Medium | [x] |
| 4 | `filter` macro | Medium | [x] |
| 5 | Heterogeneous compare tests | Small | [x] |
| 6 | `invalid_int_math` / `invalid_uint_math` tests | Small | [ ] |
| 7 | `reference_to_value` conversion test | Small | [ ] |
| 8 | `opaque_eq` test | Small | [ ] |
| 9 | `test_json` round-trip test | Small | [ ] |
| 10 | `test_optional` test | Small | [ ] |
| 11 | `test_value_holder_dbg` test | Small | [ ] |
| 12 | `test_map` macro | Small | [ ] |
| 13 | `exists_one` macro | Small | [ ] |
| 14 | `optional.hasValue()` builtin | Small | [ ] |
| 15 | `optional.orValue()` builtin | Small | [ ] |
| 16 | `optional.ofNonZeroValue()` builtin | Small | [ ] |
| 17 | `value()` builtin (optional unwrap) | Small | [ ] |
| 18 | Timestamp field accessors (getFullYear, etc.) | Small | [ ] |
| 19 | CelDuration/CelTimestamp type-level classes | Small | [ ] |
| 20 | `list_has_indexer` / `steal` / `try_into` tests | Small | [ ] |
| 21 | `test_bad_input` parser test | Small | [ ] |

## Conventions

- `ported` = Crystal implementation exists with matching tests
- `partial` = partial implementation, tests not yet complete
- `intentional_divergence` = documented and approved deviation
- `skipped` = not applicable or deferred with rationale
