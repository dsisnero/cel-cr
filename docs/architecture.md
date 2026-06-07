# Architecture

## Overview

cel-cr is a Crystal port of the [cel-rust](https://github.com/cel-rust/cel-rust) CEL interpreter. It parses CEL expressions into an AST, resolves types and references, and executes expressions against a user-provided context.

## Module Map

### Core Modules (ported from `cel/src/`)

- **parser** - CEL expression parsing (ANTLR-based in upstream; may use equivalent in Crystal)
- **common** - AST definitions, type system, operators, value representations
- **context** - Execution context providing variables and functions
- **objects** - Value types and resolution (CEL type system)
- **functions** - Built-in and user-defined function dispatch
- **macros** - CEL macro expansion
- **magic** - Context-driven argument extraction for Rust functions (extractors)
- **resolvers** - Type and reference resolution
- **ser** - CEL value serialization/deserialization
- **duration** - Duration and timestamp support (chrono feature equivalent)
- **json** - JSON conversion support (json feature equivalent)

## Dependencies

| Upstream (Rust) | Crystal Equivalent | Purpose |
|----------------|-------------------|---------|
| nom | stdlib / custom | Parser combinators |
| serde / serde_json | JSON module | Serialization |
| chrono | Time module | Date/time handling |
| regex | Regex | Pattern matching |
| thiserror | Exception classes | Error types |

## Design Decisions

- Preserve upstream module boundaries.
- Mirror Rust type names in Crystal where possible.
- Use Crystal `Bytes` for binary data (not `String`).
- Map Rust integer widths explicitly.
