# Coding Guidelines

## Core Principle

**Behavior first, idioms second.** The upstream cel-rust behavior is the source
of truth. Use Crystal idioms only when they produce identical semantics.
Document intentional divergences in commit messages and in the parity plan.

## Porting Rules

### Numeric Widths

- `i64` → `Int64`, `u64` → `UInt64`, `f64` → `Float64`
- `i32` → `Int32`, `u32` → `UInt32`
- Do not use `Int` (platform-dependent width) where the upstream specifies a fixed width.
- For overflow detection, use `&+`, `&-`, `&*` with `rescue OverflowError` to match upstream's `checked_add` semantics.

### Strings vs Binary

- Use `Bytes` (alias for `Slice(UInt8)`) for binary data, not `String`.
- CEL string types wrap Crystal `String`; CEL bytes types wrap Crystal `Bytes`.
- Token values from the lexer arrive as `Slice(UInt8)`; convert to `String` with `String.new(bytes)`.

### Ranges

- Rust `start..end` (half-open) → Crystal `start...end`.
- Rust `start..=end` (inclusive) → Crystal `start..end`.
- Preserve boundary semantics exactly in the behavior, not just the syntax.

### Error Handling

- Rust `thiserror` enums → Crystal exception classes extending `Exception`.
- Rust `Result<T, E>` → Crystal's `raise` / `rescue` for errors at the evaluation level.
- For parse-time errors, use `ParseError` and `ParseErrors` (matching upstream types).
- Keep error message text when upstream tests depend on it.

### Traits → Modules

- Rust `trait Val` → Crystal `abstract class CelValue` with abstract methods.
- Rust `trait Comparer`, `trait Adder` → Methods on the concrete `Value` class using `case @type` dispatch.
- Document unavoidable deviations in commit messages.

### enum → enum

- Rust enums with data → Crystal `enum` for the discriminant + instance variables on the wrapped type.
- `Kind` enum, `ValueType` enum, `ExecutionErrorKind` enum — all direct ports.
- `Value` in Rust is an enum; in Crystal it is a **class** to support recursive List/Map storage.

### Method Names

- Match upstream Rust API names exactly: `get_type` (not `type`), `into_inner` (not `to_inner`), `is_zero?` (not `zero?`).
- Exceptions for Crystal lint rules are documented in `.ameba.yml` with rationale.

## Code Style

- 2-space indentation
- `PascalCase` for types (matching upstream: `CelBool`, `CelInt`, ...)
- `snake_case` for methods and variables
- Use `case @type when .int? ... when .float?` for type dispatch
- Use `{@type, other.@type}` tuple patterns for cross-type dispatch

## File Structure

- One class per file under `src/cel/`
- Specs mirror source structure under `spec/cel/`
- Generated files (parser) are git-ignored; grammar source is committed

## Naming Conventions

| Upstream (Rust) | Crystal | File |
|-----------------|---------|------|
| `Bool` (type) | `CelBool` | `src/cel/cel_bool.cr` |
| `Int` (type) | `CelInt` | `src/cel/cel_int.cr` |
| `String` (type) | `CelString` | `src/cel/cel_string.cr` |
| `Value` (runtime) | `Value` | `src/cel/value.cr` |
| `ExecutionError` | `ExecutionError` | `src/cel/execution_error.cr` |
| `Context` | `Context` | `src/cel/context.cr` |
| `Program` | `Program` | `src/cel/program.cr` |
