# CEL-CR Parity Plan

> **Source of truth:** [cel-rust v0.13.0](https://github.com/cel-rust/cel-rust) at `vendor/cel-rust/`
> **Updated:** 2026-06-07
> **Base manifests:** `plans/inventory/rust_*.tsv`

## Status Summary

| Area | Items | Status |
|------|-------|--------|
| Source API surfaces | 579 | ~45% ported |
| Tests | 90 | ~25% ported |
| Port inventory total | 669 | ~40% ported |

---

## Features

### 1. Core Value Types

Port the CEL type system: `bool`, `bytes`, `double`, `int`, `uint`, `string`, `list`, `map`, `null`, `optional`, `value`.

- **Modules:** `src/common/types/` (all), `src/common/value.rs`
- **Tests:** bool::from, bool::type, int::compare, list::get/steal/try_into, string::try_into, value::cow, parameterized_type
- [x] Partially implemented (Bool, Null, Int, UInt, Double, String, Bytes, Optional, List done; Map, Duration, Timestamp pending)

### 2. AST and Operators

Port expression AST nodes, source info, offsets, operators, and trait definitions.

- **Modules:** `src/common/ast/`, `src/common/traits.rs`
- **Tests:** None upstream (characterization needed)
- [x] Implemented

### 3. Object System (Values and Resolution)

Port the core CEL value resolution: `Value`, `ResolveResult`, arithmetic, comparison, indexing, short-circuit evaluation.

- **Modules:** `src/objects.rs`
- **Tests:** value comparison, arithmetic, indexing, short-circuit, optional, json, opaque
- [x] Partially implemented (ExecutionError, Value enum ported; resolve/arithmetic/comparison pending)

### 4. Parser

Port the CEL expression parser (ANTLR grammar or equivalent), including lexer, parser, parse errors, macro expansion, and reference collection.

- **Modules:** `src/parser/` (all: gen, parse, parser, references, macros)
- **Tests:** string parsing, bytes, escapes, comments, bad input, recursion limits, expression parsing
- [x] Implemented (LALR parser via lrama.cr; 30+ expression types; missing: ANTLR-specific tests)

### 5. Context

Port execution context: variable and function registration, container resolution.

- **Modules:** `src/context.rs`
- **Tests:** context_is_send
- [x] Implemented (VariableResolver, parent-child scoping, add_variable_from_value)

### 6. Built-in Functions

Port all built-in CEL functions: all, exists, has, filter, map, size, matches, starts_with, ends_with, contains, min, max, type coercion rules.

- **Modules:** `src/functions.rs`
- **Tests:** all, bytes, chrono_string, contains, double, duration, ends_with, exists, filter, has, int, map, matches, min, max, size, starts_with, string, timestamp, uint, no_bool_coercion
- [x] Partially implemented (13 functions ported; macros: has, exists, all, map, filter pending)

### 7. Expression Execution

Port the execution engine: argument extraction (magic), reference resolution, macro expansion.

- **Modules:** `src/magic.rs`, `src/resolvers.rs`, `src/macros.rs`
- **Tests:** None upstream (characterization needed)
- [ ] Implemented

### 8. Serialization (ser)

Port CEL value serialization/deserialization (serde equivalent), including struct, tuple, map, option, newtype, and time type support.

- **Modules:** `src/ser.rs`
- **Tests:** json_data_conversion, maps, newtype, options, structs, time_json, time_types, tuples, unit
- [ ] Implemented

### 9. Duration and Timestamp

Port duration parsing/formatting and timestamp representation.

- **Modules:** `src/duration.rs`
- **Tests:** durations, format_durations
- [x] Implemented (Duration parse/format; Timestamp pending)

### 10. JSON Support

Port JSON value conversion to/from CEL values.

- **Modules:** `src/json.rs`
- **Tests:** cel_value_to_json
- [ ] Implemented

### 11. Top-Level API

Port the public API: `Program::compile`, `Program::execute`, `ExecutionError`, `ParseError`, `ParseErrors`, `to_value`, `SerializationError`.

- **Modules:** `src/lib.rs`
- **Tests:** from_str, parse, references, execution_errors, variables
- [x] Implemented (Program.compile/execute with lrama parser; 31 integration tests)

---

## Dependency Order

```
Core Types → AST/Operators → Object System → Parser
                                             ↓
                            Context ← Functions ← Execution ← Serialization
                                                         ↓
                                              Duration → JSON → Top-Level API
```

## Conventions

- `ported` = Crystal implementation exists with matching tests
- `partial` = partial implementation, tests not yet complete
- `intentional_divergence` = documented and approved deviation
- `skipped` = not applicable or deferred with rationale
