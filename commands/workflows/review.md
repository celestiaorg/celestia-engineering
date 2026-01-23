---
name: workflows:review
description: Perform comprehensive code reviews for Cosmos SDK modules using specialized agents
argument-hint: "[PR number, GitHub URL, branch name, or 'latest']"
---

# Cosmos SDK Code Review

Perform intelligent code reviews for Celestia/Cosmos SDK changes using specialized agents that are triggered based on the files changed.

## Prerequisites

- Git repository with GitHub CLI (`gh`) installed and authenticated
- Clean working tree or ability to create worktree

## Workflow

### 0. Detect Repository Context

Determine repository type by checking `go.mod` module path:

```bash
# Get module path from go.mod
cat go.mod | grep "^module " | awk '{print $2}'
```

**Set context flag based on module path:**

| Module Path Contains | Flag | Description |
|---------------------|------|-------------|
| `celestia-app` | `isCelestiaApp` | Cosmos SDK based app |
| `rollkit` | `isCelestiaApp` | Cosmos SDK based (uses same patterns) |
| `cosmos-sdk` | `isCelestiaApp` | Cosmos SDK itself |
| `celestia-node` | `isCelestiaNode` | DA layer node implementation |
| `rsmt2d` | `isRsmt2d` | Cryptographic library |
| *(other)* | `isGenericGo` | Unknown Go repo (fallback) |

<repo_context>

**If isCelestiaNode OR isRsmt2d OR isGenericGo:**
> ℹ️ **Non-Cosmos SDK repository detected.**
> This plugin is optimized for Cosmos SDK codebases. Cosmos-specific agents (proto, IBC, keeper, ABCI, upgrade) will be skipped.
> Running general-purpose agents: security-sentinel, performance-oracle, code-simplifier, data-integrity-guardian.

**If isCelestiaApp:**
> Full Cosmos SDK agent suite available.

</repo_context>

### 1. Determine Review Target

<review_target> #$ARGUMENTS </review_target>

**Actions:**
- [ ] Determine review type: PR number, GitHub URL, branch name, or current branch
- [ ] Fetch PR metadata using `gh pr view --json` for title, body, files
- [ ] Checkout the branch or create worktree for isolated review

### 2. Analyze Changed Files

Scan PR files to determine which agents to run:

```bash
# Get list of changed files
gh pr view [number] --json files -q '.files[].path'

# For each file, also scan content for trigger keywords
```

**Build trigger map:**

| Flag | Condition |
|------|-----------|
| `hasProto` | Any file matches `*.proto` |
| `hasTests` | Any file matches `*_test.go` |
| `hasIBC` | Any file in `x/ibc/` OR contains `OnRecvPacket`, `OnAcknowledgement`, `OnTimeout`, `channeltypes` |
| `hasABCI` | Any file is `app.go`, `module.go` OR contains `BeginBlock`, `EndBlock`, `DeliverTx` |
| `hasUpgrade` | Any file contains `upgrade`, `migration`, `RegisterUpgradeHandlers`, `SetUpgradeHandler` |
| `hasKeeper` | Any file is `keeper.go` OR contains `KVStore`, `Iterator`, `store.Set`, `store.Get` |
| `hasGenesis` | Any file is `genesis.go` OR contains `InitGenesis`, `ExportGenesis` |
| `hasHyperlane` | Any file contains `hyperlane`, `Mailbox`, `ISM`, `IMessageRecipient`, `dispatch` |
| `hasSecuritySensitive` | Any file in `x/auth/`, `x/bank/` OR contains `MsgServer`, authorization patterns |

### 2.5. Lint Check (Pre-Review Gate)

Before running semantic review agents, ensure code passes lint:

```bash
# Run lint on the module
golangci-lint run ./x/[module]/...
```

**If lint fails:**
- **gci errors**: Run `gci write ./x/[module]/...` to fix import formatting
- **gofumpt errors**: Run `gofumpt -w ./x/[module]/...`
- **Other errors**: Fix manually or use `golangci-lint run --fix`

> **Note:** Lint issues are P1 blockers. Fix before proceeding with semantic review.

### 3. Core Agents

<parallel_tasks>

**If isCelestiaApp:**
1. **Task cosmos-sdk-reviewer** - Proto definitions, keeper patterns, typed events, tests

**Always (all repos):**
2. **Task security-sentinel** - Input validation, authorization, general security
3. **Task code-simplifier** - Unnecessary complexity, over-engineering, redundant patterns

</parallel_tasks>

### 4. Conditional Agents

<conditional_agents>

Run specialized agents based on detected patterns:

#### Cosmos SDK Repos Only (isCelestiaApp)

**If hasProto:**
- Task cosmos-proto-expert - gRPC/protobuf design, backwards compatibility

**If hasTests:**
- Task cosmos-test-reviewer - Test coverage, test patterns, integration tests

**If hasIBC:**
- Task cosmos-ibc-expert - Packet handling, channel lifecycle, cross-chain security
- Task cosmos-security-auditor - IBC-specific security (packet validation, timeouts)

**If hasABCI:**
- Task cosmos-state-machine-reviewer - Determinism, ABCI lifecycle, consensus safety

**If hasUpgrade:**
- Task cosmos-upgrade-validator - Upgrade handlers, state migrations, version compatibility

**If hasKeeper:**
- Task cosmos-gas-optimizer - Storage patterns, gas efficiency, iteration optimization

**If hasGenesis:**
- Task data-integrity-guardian - Genesis export/import, state consistency

**If hasSecuritySensitive:**
- Task cosmos-security-auditor - Authorization, permissions, security-critical code

#### All Repos (always check these conditions)

**If hasHyperlane:**
- Task hyperlane-expert - Mailbox integration, ISM configuration, cross-chain messaging

**If hasUpgrade OR hasStateMutation:**
- Task data-integrity-guardian - Migration safety, state consistency

**If complex iterations detected (Iterator, large loops, performance-critical paths):**
- Task performance-oracle - Algorithmic complexity, scaling concerns

</conditional_agents>

### 5. Synthesize Findings

After all agents complete:

1. **Collect findings** from all triggered agents
2. **Categorize by severity:**
   - P1 CRITICAL: Security issues, breaking changes, data loss risks
   - P2 IMPORTANT: Proto violations, keeper anti-patterns, missing tests
   - P3 NICE-TO-HAVE: Style issues, minor improvements
3. **Remove duplicates** across agent reports
4. **Create action plan** with specific fixes

### 6. Summary Report

```markdown
## Code Review Complete

**Review Target:** PR #XXX - [Title]
**Branch:** [branch-name]

### Repository Context:
[isCelestiaApp | isCelestiaNode | isRsmt2d | isGenericGo]

### Agents Triggered:
| Agent | Reason |
|-------|--------|
| cosmos-sdk-reviewer | Cosmos SDK repo (core) |
| security-sentinel | Always (core) |
| code-simplifier | Always (core) |
| cosmos-proto-expert | `proto/tx.proto` changed |
| cosmos-ibc-expert | `OnRecvPacket` detected in `x/mymodule/ibc.go` |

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

### Next Steps:
1. Address all P1 findings before merge
2. Consider P2 findings for this PR or follow-up
```

### 7. Optional: Run Tests

After presenting findings, offer:

```
**"Want to run the test suite?"**
1. Yes - run `go test ./...`
2. No - skip
```

If yes, run tests and report any failures as additional P1 findings.
