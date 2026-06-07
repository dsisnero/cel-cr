# PR Workflow

## Before Submitting

1. Run all quality gates:
   ```bash
   make format && make lint && make test
   ```

2. Verify parity manifests are up to date:
   ```bash
   ./scripts/check_port_inventory.sh . plans/inventory/rust_port_inventory.tsv vendor/cel-rust/cel rust
   ```

3. Update `plans/parity.md` if a feature was completed.

## Commit Messages

Format: `port: <feature name>`

Example:
```
port: Parser module

- Ported CEL expression parser from ANTLR grammar
- Added parse error types matching upstream
- Ported parser test suite
```

## PR Description

Include:
- Which upstream modules were ported
- Any intentional divergences and rationale
- Test coverage status
- Parity inventory updates
