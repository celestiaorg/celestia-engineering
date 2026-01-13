---
name: workflows:review
description: Perform comprehensive code reviews for Cosmos SDK modules using specialized agents
argument-hint: "[PR number, GitHub URL, branch name, or 'latest']"
---

# Cosmos SDK Code Review

Perform exhaustive code reviews for Celestia/Cosmos SDK changes using specialized agents.

## Prerequisites

- Git repository with GitHub CLI (`gh`) installed and authenticated
- Clean working tree or ability to create worktree

## Workflow

### 1. Determine Review Target

<review_target> #$ARGUMENTS </review_target>

**Actions:**
- [ ] Determine review type: PR number, GitHub URL, branch name, or current branch
- [ ] Fetch PR metadata using `gh pr view --json` for title, body, files
- [ ] Checkout the branch or create worktree for isolated review

### 2. Parallel Agent Review

<parallel_tasks>

Run ALL review agents in parallel:

1. Task cosmos-sdk-reviewer(PR content) - Proto definitions, keeper patterns, typed events, tests
2. Task cosmos-proto-expert(PR content) - gRPC/protobuf design, backwards compatibility
3. Task cosmos-security-auditor(PR content) - Security vulnerabilities, authorization, IBC safety
4. Task cosmos-test-reviewer(PR content) - Test coverage, test patterns, integration tests

</parallel_tasks>

### 3. Conditional Agents

<conditional_agents>

**If PR contains IBC code (x/ibc/, ibc.*):**
- Run cosmos-security-auditor with IBC focus
- Check packet validation, timeout handling, channel security

**If PR contains proto changes (proto/*.proto):**
- Run cosmos-proto-expert with backwards compatibility focus
- Check for breaking changes, reserved fields

</conditional_agents>

### 4. Synthesize Findings

After all agents complete:

1. **Collect findings** from all parallel agents
2. **Categorize by severity:**
   - P1 CRITICAL: Security issues, breaking changes, data loss risks
   - P2 IMPORTANT: Proto violations, keeper anti-patterns, missing tests
   - P3 NICE-TO-HAVE: Style issues, minor improvements
3. **Remove duplicates** across agent reports
4. **Create action plan** with specific fixes

### 5. Summary Report

```markdown
## Code Review Complete

**Review Target:** PR #XXX - [Title]
**Branch:** [branch-name]

### Findings Summary:
- **Total Findings:** [X]
- **P1 CRITICAL:** [count] - BLOCKS MERGE
- **P2 IMPORTANT:** [count] - Should Fix
- **P3 NICE-TO-HAVE:** [count] - Optional

### P1 Findings (Must Fix):
1. [Finding with file:line reference]
2. [Finding with file:line reference]

### P2 Findings (Should Fix):
1. [Finding with file:line reference]

### Review Agents Used:
- cosmos-sdk-reviewer
- cosmos-proto-expert
- cosmos-security-auditor
- cosmos-test-reviewer

### Next Steps:
1. Address all P1 findings before merge
2. Consider P2 findings for this PR or follow-up
```

### 6. Optional: Run Tests

After presenting findings, offer:

```
**"Want to run the test suite?"**
1. Yes - run `go test ./...`
2. No - skip
```

If yes, run tests and report any failures as additional P1 findings.
