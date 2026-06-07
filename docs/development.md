# Development

## Prerequisites

- Crystal >= 1.20.2
- Git (with submodule support)

## Setup

```bash
# Clone with submodules
git clone --recurse-submodules https://github.com/dsisnero/cel-cr.git
cd cel-cr

# Install dependencies
make install
```

## Updating the upstream

```bash
# Fetch upstream changes
cd vendor/cel-rust
git fetch
git checkout <new-tag>
cd ../..

# Regenerate parity manifests
./scripts/ensure_parity_plan.sh . vendor/cel-rust/cel rust auto 0
```

## Quality Gates

```bash
make format    # Format code
make lint      # Run ameba linter
make test      # Run specs
```

All gates must pass before committing.
