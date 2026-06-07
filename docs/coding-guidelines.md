# Coding Guidelines

## Core Principle

**Behavior first, idioms second.** The upstream cel-rust behavior is the source of truth. Use Crystal idioms only when they produce identical semantics.

## Porting Rules

### Numeric Widths
- Map Rust integer widths explicitly: `u8`, `u16`, `u32`, `u64`, `i8`, `i16`, `i32`, `i64`.
- Use `Int::Primitive` types to match upstream ranges.
- Track places where Rust uses `as` casts that can truncate or reinterpret.

### Strings vs Binary
- Use `Bytes` for binary data, not `String`.
- Distinguish byte offsets from character indices.
- Use `String#bytesize` for byte-length checks.

### Ranges
- Rust `start..end` (half-open) → Crystal `start...end`.
- Rust `start..=end` (inclusive) → Crystal `start..end`.
- Preserve boundary semantics exactly.

### Error Handling
- Preserve panic/assert contracts from upstream.
- Map `thiserror` enums to Crystal exception classes.
- Keep error message text when tests depend on it.

### Traits → Modules
- Rust traits map to Crystal modules with abstract defs or concrete adapter classes.
- Document unavoidable deviations in `docs/porting-parity.md`.

## Code Style

- 2-space indentation
- Follow Crystal conventions for method naming (snake_case)
- Mirror upstream type names in PascalCase
