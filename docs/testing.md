# Testing

## Test Strategy

- Port upstream tests alongside implementation — not after.
- If upstream lacks tests for a code path, write characterization specs from observable behavior and mark them as inferred.
- Do not weaken assertions or change fixtures to make Crystal pass.

## Running Tests

```bash
# All specs
make test

# Specific spec file
crystal spec spec/path/to/spec.cr

# With focused example
crystal spec spec/path/to/spec.cr:42
```

## Parity Testing

Tests should match upstream behavior exactly. Use the parity checking scripts:

```bash
./scripts/check_test_parity.sh . plans/inventory/rust_test_parity.tsv vendor/cel-rust/cel rust
```

## Snapshot/Golden Tests

- If upstream has snapshot tests (e.g., insta), treat snapshot text as source-of-truth fixtures.
- Normalize only platform-specific differences (line endings).
