# AGENTS.md

## Source of Truth

This is a **Crystal port** of the [cel-rust](https://github.com/cel-rust/cel-rust) library, implementing the [Common Expression Language (CEL)](https://github.com/google/cel-spec).

- **Upstream:** <https://github.com/cel-rust/cel-rust>
- **Pinned revision:** v0.13.0 (`vendor/cel-rust/`)
- **Language:** Rust -> Crystal

## Contributor Workflow

1. Read the upstream source module and its nearest tests before editing.
2. Port behavior first — idiomatic Crystal only where semantics are preserved.
3. Port upstream tests alongside implementation.
4. Run quality gates before committing:
   - `crystal tool format --check src spec`
   - `ameba src spec`
   - `crystal spec`
5. Commit each completed feature from `plans/parity.md` atomically with `port:` prefix.

## Project Structure

```
src/cel/       - Crystal implementation
spec/cel/      - Crystal specs
vendor/cel-rust/ - Upstream source (git submodule)
plans/         - Parity tracking
docs/          - Development documentation
```

## Parity Tracking

See `plans/parity.md` for the feature roadmap and `plans/inventory/` for the detailed module-by-module parity ledger.
