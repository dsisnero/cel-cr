# Development

## Prerequisites

- Crystal >= 1.20.2
- Git with submodule support

## Setup

```bash
# Clone with submodules
git clone --recurse-submodules https://github.com/dsisnero/cel-cr.git
cd cel-cr

# Install dependencies (lrama, ameba)
make install

# Generate the CEL parser
crystal run lib/lrama/src/lrama/main.cr -- \
  src/cel/parser/cel.y -o src/cel/parser/cel_parser.cr

# Verify everything works
make test
```

## Project Structure

```text
src/cel/          # Crystal source (27 files)
spec/cel/         # Crystal specs (14 spec files)
vendor/cel-rust/  # Upstream source-of-truth (git submodule, v0.13.0)
docs/             # Documentation
plans/            # Parity planning and inventory
scripts/          # Parity drift check scripts
```

## Quality Gates

```bash
make format    # crystal tool format src spec
make lint      # ameba src spec
make test      # crystal spec
```

All three must pass before committing. Run in sequence:

```bash
make format && make lint && make test
```

## Regenerating the Parser

After modifying `src/cel/parser/cel.y`:

```bash
crystal run lib/lrama/src/lrama/main.cr -- \
  src/cel/parser/cel.y -o src/cel/parser/cel_parser.cr
```

The generated file (`cel_parser.cr`) is git-ignored — it is regenerated from the grammar.

## Updating the Upstream

```bash
cd vendor/cel-rust
git fetch
git checkout <new-tag>
cd ../..

# Regenerate parity manifests
./scripts/ensure_parity_plan.sh . vendor/cel-rust/cel rust auto 0

# Check for drift
./scripts/check_port_inventory.sh . plans/inventory/rust_port_inventory.tsv vendor/cel-rust/cel rust
```

## Adding a New Built-in Function

1. Add the function implementation in `src/cel/builtins.cr`
2. Register it in the `FUNCTION_REGISTRY` hash
3. Add tests in `spec/cel/integration_spec.cr`

## Adding a New CEL Type

1. Create `src/cel/cel_<name>.cr` extending `CelValue`
2. Add its type constant to `src/cel/traits.cr`
3. Require it in `src/cel-cr.cr`
4. Add the runtime variant in `src/cel/value.cr` (`ValueType`, constructor, `to_cel_value`, `to_s`, `to_json`)
5. Add specs in `spec/cel/common/types/`
