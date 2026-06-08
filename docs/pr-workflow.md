# PR Workflow

## Before Submitting

1. Run all quality gates:

   ```bash
   make format && make lint && make test
   ```

   All three must pass. Current baseline: **311 specs, 0 failures, 0 lint issues**.

2. Verify the generated parser is up to date:

   ```bash
   crystal run lib/lrama/src/lrama/main.cr -- \
     src/cel/parser/cel.y -o src/cel/parser/cel_parser.cr
   ```

3. Check parity manifests if porting upstream code:

   ```bash
   ./scripts/check_port_inventory.sh . plans/inventory/rust_port_inventory.tsv vendor/cel-rust/cel rust
   ```

4. Update `plans/parity.md` if a feature was completed or progressed.

5. Update `CHANGELOG.md` under `[Unreleased]` if the change is user-visible.

## Commit Messages

Format: `port: <feature name>`

Include a bullet list of what was implemented:

```text
port: Cross-type numeric arithmetic

- Add cross-type add: int+float, float+int, int+uint, uint+int
- Add cross-type sub, mul, div following same pattern
- Add IN operator for list containment and map key checking
- Integration tests for all cross-type combinations
```

## PR Description

Include:

- Which upstream modules were ported
- Any intentional divergences and rationale
- Test coverage status (before/after spec count)
- Parity inventory updates
- Breaking changes (if any)

## Review Checklist

- [ ] All quality gates pass (`make format && make lint && make test`)
- [ ] Upstream behavior is preserved (no weakening of assertions)
- [ ] New types/methods match upstream naming (not Crystal idioms)
- [ ] Integration tests cover the new feature
- [ ] Parser regenerated if grammar changed
- [ ] Parity plan updated if applicable
- [ ] CHANGELOG updated for user-visible changes
- [ ] No AppleDouble (`._*`) files committed
- [ ] Generated files not committed (parser output is git-ignored)

## Landing

```bash
git add -A
git commit -m "port: <feature>"
git push
```
