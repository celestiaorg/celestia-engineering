---
name: workflows:work
description: Execute implementation plans for Cosmos SDK modules with quality gates
argument-hint: "[plan file path or 'continue']"
---

# Cosmos SDK Implementation Workflow

Execute implementation plans efficiently with continuous testing and quality gates.

## Prerequisites

- Implementation plan (from /workflows:plan or provided)
- Clean git branch for the feature
- Go development environment

## Workflow

### 1. Setup

<work_target> #$ARGUMENTS </work_target>

**Actions:**
- [ ] Read the implementation plan
- [ ] Create feature branch: `git checkout -b feature/xxx`
- [ ] Verify go.mod dependencies are up to date
- [ ] Run initial `go build ./...` to confirm clean state

### 2. Implementation Loop

For each step in the plan:

<implementation_cycle>

1. **Read step requirements**
2. **Implement the code**
3. **Run verification:**
   ```bash
   go build ./...
   gci write ./x/[module]/...  # Auto-fix import formatting
   go test ./x/[module]/...
   ```
4. **If tests fail:** Fix before proceeding
5. **Mark step complete**
6. **Commit checkpoint:**
   ```bash
   git add .
   git commit -m "feat(module): [step description]"
   ```

</implementation_cycle>

### 3. Proto Generation

When implementing proto files:

```bash
# Generate Go code from protos
make proto-gen

# Verify generation succeeded
go build ./...

# Fix any lint issues in generated/new code
gci write ./x/[module]/...
golangci-lint run ./x/[module]/... --fix
```

**Common issues:**
- Missing imports in proto files
- go_package path incorrect
- Codec not registered
- Import formatting (gci) - auto-fixed above

### 4. Quality Gates

Before completing implementation:

<quality_checks>

**Gate 1: Build**
```bash
go build ./...
```
Must pass with no errors.

**Gate 2: Tests**
```bash
go test ./x/[module]/... -v
```
All tests must pass.

**Gate 3: Lint**
```bash
golangci-lint run ./x/[module]/...
```
No lint errors.

**Gate 4: Coverage**
```bash
go test ./x/[module]/... -coverprofile=coverage.out
go tool cover -func=coverage.out
```
Should be >80% for new code.

**Gate 5: SDK Patterns**

Quick pattern validation for common issues:

```bash
# Check error codes start from 2
grep -rn "errors.Register.*ModuleName, 1," ./x/[module]/types/*.go && echo "❌ Error: SDK error codes must start from 2" && exit 1

# Check for panics on input validation (should return error)
grep -rn 'panic(".*invalid\|panic(".*must be' ./x/[module]/*.go && echo "⚠️ Warning: Consider returning error instead of panic for input validation"

# Check for raw byte slice prefixes
grep -rn 'var.*Prefix.*=.*\[\]byte' ./x/[module]/types/keys.go && echo "⚠️ Warning: Use collections.NewPrefix() instead of []byte{}"
```

Self-check patterns:
- [ ] Error codes start from 2 (not 1)
- [ ] Functions return errors, not panic on bad input
- [ ] Nil checks in NewKeeper, not scattered in methods
- [ ] Using collections.NewPrefix() for store prefixes
- [ ] Using address.Module() for address derivation
- [ ] No manual GetSigners() (proto annotation handles it)
- [ ] Using EmitTypedEvent, not legacy EmitEvent

</quality_checks>

### 4.5. Common Lint Issues

<lint_fixes>

If Gate 3 (Lint) fails, use these quick fixes:

**gci (import formatting):**
```bash
# Check what needs fixing
gci diff ./x/[module]/...

# Auto-fix
gci write ./x/[module]/...
```

Import order must be: stdlib → blank line → all external packages (alphabetical, NO extra blank lines between external packages)

**gofumpt (code formatting):**
```bash
gofumpt -w ./x/[module]/...
```

**Run full lint with auto-fix:**
```bash
golangci-lint run ./x/[module]/... --fix
```

**Pro tip:** Run `gci write` after every file edit to avoid CI failures.

</lint_fixes>

### 5. Code Review (Optional)

After implementation is complete:

```
**Implementation complete. Run code review?**
1. Yes - run /workflows:review on current branch
2. No - proceed to commit
```

If yes, invoke the review workflow and address any P1/P2 findings.

### 6. Final Commit

Once all gates pass:

```bash
# Stage all changes
git add .

# Create final commit
git commit -m "feat(module): implement [feature]

- Add proto definitions for MsgXxx
- Implement keeper with [functionality]
- Add integration tests
- Register module in app.go

Co-Authored-By: Claude <noreply@anthropic.com>"
```

### 7. Create PR

```bash
# Push branch
git push -u origin feature/xxx

# Create PR
gh pr create --title "feat(module): [feature]" --body "## Summary
- [Key change 1]
- [Key change 2]

## Test Plan
- [x] Unit tests added
- [x] Integration tests added
- [ ] Manual testing on devnet

## Checklist
- [x] Proto definitions follow conventions
- [x] Keeper patterns match existing modules
- [x] Events emitted correctly
- [x] Tests pass with >80% coverage"
```

### 8. Summary

```markdown
## Implementation Complete

**Feature:** [Feature name]
**Branch:** feature/xxx
**PR:** #XXX

### Files Created:
- proto/celestia/xxx/v1/tx.proto
- proto/celestia/xxx/v1/query.proto
- x/xxx/keeper.go
- x/xxx/module.go
- x/xxx/types/*.go
- x/xxx/keeper_test.go

### Quality Gates:
- [x] Build passes
- [x] Tests pass
- [x] Lint clean
- [x] Coverage >80%
- [x] SDK patterns validated

### Next Steps:
1. Request review from team
2. Address review feedback
3. Merge when approved
```
