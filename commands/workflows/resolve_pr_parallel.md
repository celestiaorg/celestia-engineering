---
name: workflows:resolve_pr_parallel
description: Resolve all PR review comments using parallel processing
argument-hint: "[PR number or URL]"
---

# Resolve PR Comments in Parallel

Address all review comments on a pull request efficiently using parallel agents.

## Prerequisites

- GitHub CLI (`gh`) authenticated
- Write access to the repository
- Clean working tree or worktree

## Workflow

### 1. Fetch PR Comments

<pr_target> #$ARGUMENTS </pr_target>

**Actions:**
- [ ] Parse PR number from argument or URL
- [ ] Fetch PR details: `gh pr view [number] --json comments,reviewComments,reviews`
- [ ] Extract all unresolved review comments

### 2. Categorize Comments

Parse and categorize each comment:

```markdown
| ID | File | Line | Author | Type | Actionable |
|----|------|------|--------|------|------------|
| C1 | keeper.go | 45 | reviewer1 | Code change | Yes |
| C2 | proto/tx.proto | 10 | reviewer2 | Question | No |
| C3 | handler.go | 100 | reviewer1 | Suggestion | Yes |
| C4 | README.md | 5 | reviewer2 | Typo fix | Yes |
```

**Comment Types:**
- `Code change` - Requires code modification
- `Question` - Requires response/clarification
- `Suggestion` - Optional improvement
- `Typo fix` - Simple text fix
- `Discussion` - Ongoing conversation

### 3. Group by Independence

Identify which comments can be resolved in parallel:

```markdown
### Independent (can parallelize):
- C1: keeper.go:45 - no overlap
- C4: README.md:5 - no overlap

### Dependent (must serialize):
- C3: handler.go:100 - depends on C1's changes

### Non-actionable (respond only):
- C2: Question about design decision
```

### 4. Parallel Resolution

<parallel_tasks>

For each independent actionable comment, spawn a resolver agent:

1. **Task pr-comment-resolver(C1)** - Resolve keeper.go:45 comment
2. **Task pr-comment-resolver(C4)** - Resolve README.md:5 comment

Each agent:
- Reads the comment and surrounding context
- Implements the requested change
- Prepares a response message

</parallel_tasks>

### 5. Serial Resolution

After parallel tasks complete, resolve dependent comments:

```markdown
### Resolving C3 (depends on C1):
- [ ] Verify C1 changes are complete
- [ ] Implement C3 changes
- [ ] Prepare response
```

### 6. Respond to Questions

For non-actionable comments:

```markdown
### C2: Question about design decision

**Original Comment:**
"Why did you choose to use sdk.Dec instead of uint64?"

**Prepared Response:**
"Using sdk.Dec provides precise decimal arithmetic needed for [reason].
uint64 would lose precision in [specific case]. This follows the pattern
in x/staking where similar calculations use sdk.Dec."

**Action:**
- [ ] Post response to comment thread
```

### 7. Verify All Changes

Run verification:

```bash
# Build
go build ./...

# Test
go test ./...

# Lint
golangci-lint run
```

### 8. Commit and Push

```bash
# Stage all changes
git add -A

# Commit with context
git commit -m "Address PR review comments

- [C1] Add validation in keeper.go
- [C3] Improve error handling in handler.go
- [C4] Fix typo in README.md

Co-Authored-By: Claude <noreply@anthropic.com>"

# Push
git push

# Capture commit hash for reply references
COMMIT_SHA=$(git rev-parse HEAD)
COMMIT_SHORT=$(git rev-parse --short HEAD)
```

### 9. Post Comment Responses

For each comment, post the response. Include the commit hash so reviewers can easily navigate to the fix:

```bash
# Reply to review comment with commit reference
gh api repos/{owner}/{repo}/pulls/{pr}/comments/{comment_id}/replies \
  -f body="[Response text]

Addressed in ${COMMIT_SHORT}"
```

### 10. Summary Report

```markdown
## PR Comment Resolution Complete

**PR:** #[number] - [title]
**Comments Processed:** [total]

### Resolution Summary:
| Status | Count |
|--------|-------|
| Code changes made | [n] |
| Questions answered | [n] |
| Already resolved | [n] |
| Needs discussion | [n] |

### Changes Made:
1. **keeper.go:45** - Added input validation per C1
2. **handler.go:100** - Improved error handling per C3
3. **README.md:5** - Fixed typo per C4

### Responses Posted:
1. **C2** - Explained design decision

### Verification:
- [ ] Build: PASSED
- [ ] Tests: PASSED
- [ ] Lint: PASSED

### Next Steps:
1. Request re-review from reviewers
2. Address any follow-up comments
3. Merge when approved
```

### 11. Request Re-review

Offer to request re-review:

```
**Request re-review from comment authors?**
1. Yes - request from all reviewers
2. Yes - request from specific reviewers
3. No - wait for organic re-review
```

If yes:
```bash
gh pr edit [number] --add-reviewer [reviewer1],[reviewer2]
```
