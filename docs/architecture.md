# Architecture

## Overview

cel-cr is a Crystal port of the
[cel-rust](https://github.com/cel-rust/cel-rust) CEL interpreter. It parses
CEL expressions using a **[lrama.cr](https://github.com/dsisnero/lrama.cr)**
LALR parser, builds an AST, and evaluates expressions against a user-provided
context.

## Module Map

### Core Type System

| File | Purpose |
|------|---------|
| `src/cel/kind.cr` | `Kind` enum — 20 CEL type kinds (Bool, Int, Map, etc.) |
| `src/cel/cel_type.cr` | `CelType` struct — type descriptor with trait mask |
| `src/cel/traits.cr` | Bitmask constants (`ADDER_TYPE`, `COMPARER_TYPE`, etc.) + type definitions (`BOOL_TYPE`, `INT_TYPE`, ...) |
| `src/cel/cel_value.cr` | Abstract `CelValue` base class for all type-level values |

### Concrete Types

| File | Wraps | Supports |
|------|-------|----------|
| `src/cel/cel_bool.cr` | `Bool` | Comparison, negation |
| `src/cel/cel_null.cr` | Unit | Equality |
| `src/cel/cel_int.cr` | `Int64` | Arithmetic, comparison, negation |
| `src/cel/cel_uint.cr` | `UInt64` | Arithmetic, comparison |
| `src/cel/cel_double.cr` | `Float64` | Arithmetic, comparison, negation |
| `src/cel/cel_string.cr` | `String` | Concatenation, comparison |
| `src/cel/cel_bytes.cr` | `Bytes` | Concatenation, comparison |
| `src/cel/cel_list.cr` | `Array(CelValue)` | Indexing, containment |
| `src/cel/cel_map.cr` | Entry pairs | Key-value access |
| `src/cel/cel_optional.cr` | `CelValue?` | `of`, `none`, `map` |

### Runtime Value

| File | Purpose |
|------|---------|
| `src/cel/value.cr` | `Value` class — runtime value with all 10 CEL kinds. Stores `Hash(String,Value)` for maps and `Array(Value)` for lists. Handles cross-type comparison/arithmetic, JSON serialization, and to_s display. |
| `src/cel/execution_error.cr` | `ExecutionErrorKind` enum (22 variants) + `ExecutionError` exception class with factory methods matching upstream names. |

### AST

| File | Purpose |
|------|---------|
| `src/cel/ast.cr` | `Expr`, `IdedExpr`, `CallExpr`, `SelectExpr`, `ListExpr`, `MapExpr`, `ComprehensionExpr`, `LiteralValue`, `SourceInfo`, `OffsetRange`, `EntryExpr`, `StructExpr`, `Ast` — 13 node types |
| `src/cel/operators.cr` | Operator constants (`ADD`, `MULTIPLY`, `EQUALS`, ...), macro names (`HAS`, `EXISTS`, ...), `find_operator` |

### Parser

| File | Purpose |
|------|---------|
| `src/cel/parser/cel.y` | LALR grammar for lrama.cr — 30+ expression types, 20+ token types, full CEL syntax |
| `src/cel/parser/helpers.cr` | `ParserHelpers` — node storage array, ID allocation, parse result retrieval |
| `src/cel/parser_errors.cr` | `ParseError` and `ParseErrors` types |
| `src/cel/parser/cel_parser.cr` | Generated parser (git-ignored, regenerated via lrama) |

### Execution Engine

| File | Purpose |
|------|---------|
| `src/cel/program.cr` | `Program` — `compile`/`execute`/`references`. Contains `resolve_expr`, `resolve_call`, `resolve_select`, `resolve_list`, `resolve_map`, `resolve_comprehension`, `resolve_index`, `build_func_name`, `dispatch_function`. Short-circuit handling for `&&`, `||`, ternary. |
| `src/cel/context.cr` | `Context` — variable/function storage with parent-child hierarchy. `VariableResolver` module for dynamic resolution. |
| `src/cel/builtins.cr` | 15 function implementations, dispatch registry |
| `src/cel/macros.cr` | `MacroExpander` — post-parse AST transform for `has`, `exists`, `all`, `map`, `filter` |
| `src/cel/references.cr` | `ExpressionReferences`, `IdedExpr#references` — recursive AST traversal for variable/function collection |
| `src/cel/serializer.cr` | `Serializer.to_value` — Crystal primitives to `Value` |
| `src/cel/duration.cr` | `Duration.parse`/`Duration.format` — CEL duration string parsing |

## Key Design Decisions

1. **Value is a class, not a struct** — Enables recursive List/Map storage via reference semantics.
2. **Context stores `Value` directly** — Not `CelValue`. The runtime `Value` is the working currency for evaluation. Conversion happens at the type-level boundary.
3. **Parser uses Int32 indices** — lrama's `Value` union limits semantic values. AST nodes are stored in a side array (`@@node_store`) and referenced by index.
4. **Macro expansion is post-parse** — `MacroExpander.expand` transforms the AST after parsing but before execution, matching the upstream's parse-time expansion semantics.
5. **User functions take priority over builtins** — `Context#get_function` is checked before `Builtins.dispatch`, allowing users to override built-in functions.
