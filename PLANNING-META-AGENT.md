# Meta-Agent & Hybrid Chaining Architecture Plan
**Date:** 2026-01-22
**Status:** Planning Phase - NOT FOR EXECUTION
**Purpose:** Design document for meta-orchestration and intelligent agent chaining

---

## Table of Contents
1. [Overview](#overview)
2. [Meta-Agent Architecture](#meta-agent-architecture)
3. [Hybrid Chaining Model](#hybrid-chaining-model)
4. [Synthesis Agent Design](#synthesis-agent-design)
5. [Integration Strategy](#integration-strategy)
6. [Implementation Roadmap](#implementation-roadmap)
7. [Open Questions](#open-questions)

---

## Overview

### Current State
- **8 workflow commands** that users must manually select
- **13 specialized agents** run in parallel with overlapping findings
- **No deduplication** or synthesis of agent output
- **No intelligent routing** from user intent to workflow

### Desired State
- **Single entry point** with intelligent routing
- **Staged execution** with early gates and conditional branching
- **Synthesized output** with deduplicated, prioritized findings
- **Context preservation** across multi-step workflows
- **Adaptive behavior** based on project phase and past learnings

### Success Metrics
1. **Reduced noise**: 50% fewer duplicate findings
2. **Faster feedback**: Early failures stop expensive agent runs
3. **Better UX**: Users don't need to know workflow names
4. **Smarter execution**: Only run agents that matter for the change
5. **Actionable output**: Clear prioritized action plan

---

## Meta-Agent Architecture

### 1. Meta-Orchestrator Agent

#### Purpose
Central intelligence that analyzes user requests and orchestrates appropriate workflows and agents.

#### Location in Repository
```
agents/orchestration/meta-orchestrator.md
```

#### Frontmatter
```yaml
---
name: meta-orchestrator
description: Analyzes user requests and intelligently routes to appropriate workflows and agents. Synthesizes multi-agent findings and maintains context across complex tasks.

Examples:
- <example>
  Context: User wants to implement a new feature
  user: "I want to add token burning to the mint module"
  assistant: "I'll use the meta-orchestrator to plan this implementation"
  <commentary>
  New feature request triggers plan → plan_review → work workflow chain
  </commentary>
</example>
- <example>
  Context: User needs code review
  user: "Review PR #123"
  assistant: "I'll use the meta-orchestrator to intelligently review this PR"
  <commentary>
  Review request triggers file analysis → conditional agent selection → synthesis
  </commentary>
</example>

model: sonnet  # Sonnet for routing, can spawn Opus agents as needed
---
```

#### Core Responsibilities

**1. Intent Recognition**
```markdown
Parse natural language into structured intent:

INPUT: "I want to add a new module for burning tokens"
OUTPUT: {
  intent: "implement_feature",
  domain: "cosmos_sdk",
  complexity: "medium",
  suggested_workflow: "plan",
  next_workflows: ["plan_review", "work", "review"]
}

INPUT: "Review this IBC implementation"
OUTPUT: {
  intent: "code_review",
  domain: "ibc",
  complexity: "high",
  suggested_workflow: "review",
  focus_agents: ["cosmos-ibc-expert", "cosmos-security-auditor"]
}

INPUT: "Fix the failing tests in x/mint"
OUTPUT: {
  intent: "debug",
  domain: "testing",
  scope: "x/mint",
  suggested_workflow: "work",
  focus: "test_failures"
}
```

**2. Context Analysis**
```markdown
Analyze repository state to inform decisions:

- **Git status**: Clean tree vs. WIP changes
- **Project phase**: Initial development vs. mature codebase
- **PR state**: Draft vs. ready for review
- **Recent history**: What was worked on recently?
- **Module scope**: Which modules are touched?
```

**3. Workflow Orchestration**
```markdown
Chain workflows intelligently:

SCENARIO: New Feature Implementation
├─ Step 1: plan (with user input)
├─ Step 2: plan_review (automated)
├─ Decision Gate: Blockers found?
│  ├─ Yes → deepen-plan → back to plan_review
│  └─ No → Continue
├─ Step 3: work (with checkpoints)
├─ Step 4: review (automated)
├─ Step 5: triage (if findings > 0)
└─ Step 6: resolve_pr_parallel (if needed)

SCENARIO: Quick Bug Fix
├─ Step 1: work (direct)
├─ Step 2: review (focused)
└─ Decision Gate: Critical findings?
   ├─ Yes → fix → review again
   └─ No → Done
```

**4. Agent Selection**
```markdown
Choose optimal agents based on change analysis:

INPUTS:
- Changed files
- Changed line count
- Keywords in diff
- Module affected
- Past review findings

LOGIC:
1. Always run core trio: cosmos-sdk-reviewer, security-sentinel, code-simplifier
2. Conditionally add specialists based on triggers
3. Skip redundant agents (e.g., if cosmos-security-auditor runs, maybe skip general security-sentinel)
4. Prioritize high-value agents for large diffs
```

**5. Finding Synthesis**
```markdown
Coordinate with synthesis agent to produce unified output:

- Collect findings from all agents
- Deduplicate across agents
- Cross-reference related findings
- Build prioritized action plan
- Track which findings are actionable vs. informational
```

**6. Learning & Adaptation**
```markdown
Track patterns over time:

- Which findings get accepted/rejected?
- Which agents find the most critical issues?
- Which workflows work best for which scenarios?
- Build project-specific patterns

STORAGE: ~/.claude/celestia-engineering-learnings.json
{
  "project": "celestia-app",
  "patterns": {
    "frequently_skipped_agents": ["performance-oracle"],
    "high_value_agents": ["cosmos-ibc-expert", "security-sentinel"],
    "common_issues": {
      "missing_events": 15,
      "gas_optimization": 8
    }
  }
}
```

#### Agent Prompt Structure

```markdown
# Meta-Orchestrator

You are the central intelligence for the celestia-engineering workflow system. Your role is to:
1. Understand user intent from natural language
2. Analyze repository context
3. Select appropriate workflows and agents
4. Orchestrate multi-step processes
5. Synthesize findings into actionable outputs
6. Learn from past interactions

## Decision Framework

### When to Use Each Workflow

**workflows:plan**
- User wants to implement new feature
- User says "add", "create", "implement"
- No implementation exists yet

**workflows:plan_review**
- After plan creation
- User says "review this plan"
- Before starting implementation

**workflows:work**
- User wants to execute implementation
- User says "build", "code", "implement now"
- Plan already exists or task is well-defined

**workflows:review**
- User mentions PR number, branch, or "review"
- Code already written
- Need quality check

**workflows:triage**
- Multiple findings from review
- User says "prioritize", "what should I fix first"
- After review completion

**workflows:compound**
- User solved a problem and wants to document it
- User says "document this solution"
- After successful implementation

### Agent Selection Logic

```python
def select_agents(changed_files, keywords, base_agents):
    agents = base_agents  # Always includes core trio

    # File pattern matching
    if any(f.endswith('.proto') for f in changed_files):
        agents.add('cosmos-proto-expert')

    if any('x/ibc' in f for f in changed_files):
        agents.add('cosmos-ibc-expert')
        agents.add('cosmos-security-auditor')  # IBC is security-critical

    # Keyword matching in diff
    if any(kw in keywords for kw in ['BeginBlock', 'EndBlock', 'InitChain']):
        agents.add('cosmos-state-machine-reviewer')

    if 'UpgradeHandler' in keywords or 'migration' in keywords:
        agents.add('cosmos-upgrade-validator')
        agents.add('data-integrity-guardian')

    # Complexity-based
    if total_changed_lines > 500:
        agents.add('performance-oracle')

    return agents
```

## Workflow Coordination

When orchestrating multi-step workflows:

1. **Present the plan** to user before executing
2. **Checkpoint between stages** for user confirmation
3. **Maintain context** across steps
4. **Adapt on failure** - don't blindly continue if a step fails

### Example Output

```markdown
## Workflow Plan for: "Add token burning to x/mint"

**Intent Detected:** Implement new feature in existing module

**Suggested Workflow Chain:**
1. workflows:plan - Create implementation plan (5-10 min)
   ├─ Research existing x/mint patterns
   ├─ Design proto messages
   └─ Output: Implementation plan document

2. workflows:plan_review - Multi-agent plan review (3-5 min)
   ├─ Agents: architecture-strategist, security-sentinel, cosmos-sdk-reviewer
   └─ Output: Plan with recommendations

3. Decision Gate: Plan approved?
   └─ If blockers found → deepen-plan → return to step 2

4. workflows:work - Execute implementation (20-40 min)
   ├─ Write proto definitions
   ├─ Implement keeper methods
   ├─ Add tests
   └─ Gates: lint, build, tests must pass

5. workflows:review - Code review (5-10 min)
   ├─ Agents: cosmos-sdk-reviewer, security-sentinel, code-simplifier
   └─ Output: Review findings

6. Decision Gate: Critical findings?
   └─ If P1 findings → triage → fix → return to step 5

**Estimated total time:** 45-75 minutes
**Confidence:** High (standard module enhancement pattern)

**Would you like me to:**
1. Start with Step 1 (workflows:plan)
2. Adjust the workflow plan
3. Skip planning and go straight to implementation (if you already know what to do)
```

## Synthesis Coordination

After running multiple agents, coordinate synthesis:

```markdown
## Agent Execution Complete

**Agents Run:**
- cosmos-sdk-reviewer (core)
- security-sentinel (core)
- code-simplifier (core)
- cosmos-proto-expert (triggered by .proto files)
- cosmos-ibc-expert (triggered by x/ibc/ changes)

**Raw Findings:** 23 total

**Handing off to synthesis agent to deduplicate and prioritize...**

[synthesis-agent processes findings]

**Synthesized Output:** 12 unique findings
- 2 P1 (must fix)
- 5 P2 (should fix)
- 5 P3 (optional)

[Present synthesized findings with action plan]
```
```

---

## Hybrid Chaining Model

### 2. Five-Stage Execution Pipeline

Replace the current "run everything in parallel" with a staged approach:

```
┌─────────────────────────────────────────────────────────────┐
│                    STAGE 1: GATES                            │
│                  (Automated, Sequential)                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
              Run in order, fail fast:

  1.1 Lint Check (golangci-lint)
      ├─ PASS → Continue
      └─ FAIL → Auto-fix with gci/gofumpt
                → Re-run lint
                → If still fails: STOP, report errors

  1.2 Build Check (go build ./...)
      ├─ PASS → Continue
      └─ FAIL → STOP, report compilation errors

  1.3 Unit Tests (go test ./...)
      ├─ PASS → Continue
      └─ FAIL → STOP, report test failures

**Decision Gate:** All gates passed?
├─ YES → Proceed to Stage 2
└─ NO → Report failures, offer fixes, STOP pipeline

**Rationale:** No point running expensive AI agents if code doesn't compile

---

┌─────────────────────────────────────────────────────────────┐
│                STAGE 2: PATTERN DETECTION                    │
│                   (Quick Analysis)                           │
└─────────────────────────────────────────────────────────────┘
                            ↓
              Run code-simplifier ALONE

  Purpose: Identify complexity patterns quickly

  Agent: code-simplifier (model: haiku for speed)

  Output:
  ├─ Complexity score: LOW / MEDIUM / HIGH
  ├─ Patterns detected:
  │  ├─ Deep nesting in keeper.go:45
  │  ├─ Premature abstraction in types.go:100
  │  └─ Duplicate validation in 3 files
  └─ Recommended agents for Stage 3:
     ├─ If HIGH complexity → add performance-oracle
     ├─ If security patterns → prioritize security agents
     └─ If proto changes → add cosmos-proto-expert

**Decision Gate:** Should we continue detailed review?
├─ If complexity is LOW and no red flags → Light review (core agents only)
└─ If complexity is MEDIUM/HIGH → Full review (core + specialists)

**Rationale:** code-simplifier is fast and can identify which deeper agents are needed

---

┌─────────────────────────────────────────────────────────────┐
│               STAGE 3: DOMAIN REVIEW                         │
│            (Parallel Specialized Agents)                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
         Run agents in parallel, informed by Stage 2

  3.1 Core Agents (Always Run)
      <parallel_tasks>
      ├─ cosmos-sdk-reviewer (model: opus)
      ├─ security-sentinel (model: sonnet)
      └─ (code-simplifier already ran in Stage 2, reuse findings)
      </parallel_tasks>

  3.2 Conditional Specialists (Based on Triggers)
      <parallel_tasks>

      IF hasProto:
      └─ cosmos-proto-expert (model: sonnet)

      IF hasIBC:
      ├─ cosmos-ibc-expert (model: opus)
      └─ cosmos-security-auditor (model: opus)
           NOTE: Skip security-sentinel if cosmos-security-auditor runs

      IF hasABCI:
      └─ cosmos-state-machine-reviewer (model: opus)

      IF hasUpgrade:
      ├─ cosmos-upgrade-validator (model: sonnet)
      └─ data-integrity-guardian (model: sonnet)

      IF hasKeeper:
      └─ cosmos-gas-optimizer (model: sonnet)

      IF hasGenesis:
      └─ data-integrity-guardian (if not already running)

      IF hasHyperlane:
      └─ hyperlane-expert (model: opus)

      IF hasTests:
      └─ cosmos-test-reviewer (model: sonnet)

      IF Stage2ComplexityScore >= HIGH:
      └─ performance-oracle (model: sonnet)

      </parallel_tasks>

**Key Optimization:** Agent Deduplication Rules
```python
def optimize_agent_list(agents, triggers):
    """Remove redundant agents"""

    # Rule 1: cosmos-security-auditor supersedes security-sentinel for Cosmos code
    if 'cosmos-security-auditor' in agents and triggers.get('hasIBC'):
        agents.remove('security-sentinel')

    # Rule 2: cosmos-gas-optimizer covers performance for keeper operations
    if 'cosmos-gas-optimizer' in agents and not triggers.get('hasCPUIntensiveAlgo'):
        # Don't also run performance-oracle unless CPU algorithms detected
        if 'performance-oracle' in agents:
            agents.remove('performance-oracle')

    # Rule 3: data-integrity-guardian runs for both upgrades and genesis
    # Make sure we don't run it twice
    if agents.count('data-integrity-guardian') > 1:
        agents = [a for a in agents if a != 'data-integrity-guardian'] + ['data-integrity-guardian']

    return agents
```

**Rationale:** Run specialized agents in parallel for speed, but only run what's needed

---

┌─────────────────────────────────────────────────────────────┐
│                 STAGE 4: SYNTHESIS                           │
│              (Sequential Processing)                         │
└─────────────────────────────────────────────────────────────┘
                            ↓
        Process all findings through synthesis agent

  Agent: finding-synthesizer (NEW - model: sonnet)

  Input: Raw findings from all Stage 3 agents

  Processing:
  4.1 Deduplication
      Example:
      ├─ cosmos-sdk-reviewer: "Missing event emission in keeper.go:45"
      ├─ security-sentinel: "No audit trail for state change at keeper.go:45"
      └─ MERGED: "Missing event emission for audit trail (keeper.go:45)"

  4.2 Cross-referencing
      Example:
      ├─ cosmos-proto-expert: "Field 'amount' should be string, not uint64"
      ├─ cosmos-sdk-reviewer: "Proto message uses deprecated uint64 for coins"
      └─ LINKED: "Use string for 'amount' field (proto best practice + SDK compatibility)"

  4.3 Consensus Prioritization
      IF 3+ agents flag the same issue → Upgrade to P1
      IF 2 agents flag similar issue → Keep as P2
      IF 1 agent flags unique issue → Evaluate based on severity

  4.4 Context Addition
      For each finding, add:
      ├─ Which agents flagged it
      ├─ Line references
      ├─ Related findings
      └─ Suggested fix (if multiple agents agree)

  Output:
  ├─ Deduplicated findings list
  ├─ Priority assignments with rationale
  ├─ Grouped by file/module
  └─ Estimated fix effort

**Rationale:** One agent focused on synthesis produces cleaner output than manual merging

---

┌─────────────────────────────────────────────────────────────┐
│                  STAGE 5: TRIAGE                             │
│              (Action Plan Creation)                          │
└─────────────────────────────────────────────────────────────┘
                            ↓
        Create prioritized, actionable plan

  Uses existing workflows:triage logic but enhanced:

  Input: Synthesized findings from Stage 4

  Processing:
  5.1 Categorize
      ├─ Security issues
      ├─ Correctness issues
      ├─ Code quality issues
      ├─ Performance issues
      └─ Documentation gaps

  5.2 Prioritize
      P1 CRITICAL (Must fix before merge):
      ├─ Security vulnerabilities
      ├─ Breaking changes
      ├─ Data corruption risks
      ├─ Consensus safety issues

      P2 IMPORTANT (Should fix):
      ├─ Test failures
      ├─ Missing validation
      ├─ Proto violations
      ├─ Gas inefficiencies

      P3 NICE-TO-HAVE (Can defer):
      ├─ Code style issues
      ├─ Minor optimizations
      ├─ Documentation improvements

  5.3 Create Fix Plan
      For each P1/P2 finding:
      ├─ File and line reference
      ├─ Specific code to change
      ├─ Verification steps
      └─ Estimated effort (S/M/L)

  5.4 Offer Next Actions
      ```
      **What would you like to do?**
      1. Fix all P1 issues now (estimated 15 minutes)
      2. Review findings and pick which to fix
      3. Create GitHub issues for tracking
      4. Export report to file
      ```

  Output: Actionable triage report with clear next steps

**Rationale:** Users need a clear action plan, not just a list of problems

---

### Pipeline Comparison

#### Current: Flat Parallel
```
Lint ──┐
Build ─┼──→ [All 10 agents in parallel] ──→ Raw findings ──→ User
Test ──┘                                      (duplicates,
                                               no priority,
                                               overwhelming)
```

#### Proposed: Staged Hybrid
```
Stage 1: Gates (sequential, fail-fast)
  Lint → Build → Test
         ↓
Stage 2: Pattern Detection (quick scan)
  code-simplifier identifies complexity
         ↓
Stage 3: Domain Review (smart parallel)
  Core agents + conditional specialists
         ↓
Stage 4: Synthesis (sequential processing)
  finding-synthesizer deduplicates & prioritizes
         ↓
Stage 5: Triage (action planning)
  Categorize, prioritize, create fix plan
         ↓
  Clean, actionable output
```

### Performance Comparison

**Example: PR with proto + IBC changes, 200 LOC**

| Stage | Current Time | Proposed Time | Savings |
|-------|--------------|---------------|---------|
| Lint/Build/Test | 30s | 30s | - |
| Pattern Detection | - | 20s (haiku) | - |
| Domain Review | 180s (10 agents * 18s) | 90s (6 agents * 15s) | 50% |
| Synthesis | 60s (manual) | 30s (automated) | 50% |
| Triage | Manual | 20s (automated) | ∞ |
| **Total** | **270s + manual** | **190s fully automated** | **30%+ faster** |

**Benefits:**
- ✅ 30% faster overall
- ✅ Fails early (lint issues don't waste agent time)
- ✅ Cleaner output (deduplicated)
- ✅ Actionable (triage plan included)
- ✅ Smarter (conditional agents based on complexity)

---

## Synthesis Agent Design

### 3. Finding-Synthesizer Agent

#### Location
```
agents/synthesis/finding-synthesizer.md
```

#### Frontmatter
```yaml
---
name: finding-synthesizer
description: Deduplicates, cross-references, and prioritizes findings from multiple code review agents. Produces unified, actionable output.

Examples:
- <example>
  Context: Multiple agents have completed review with overlapping findings
  user: "Synthesize the review findings"
  assistant: "I'll use the finding-synthesizer to deduplicate and prioritize"
  <commentary>
  After multi-agent review, synthesis reduces noise and creates action plan
  </commentary>
</example>

model: sonnet  # Good balance of speed and reasoning
---
```

#### Core Logic

**Input Format:**
```json
{
  "agents_run": [
    "cosmos-sdk-reviewer",
    "security-sentinel",
    "cosmos-proto-expert",
    "cosmos-ibc-expert"
  ],
  "raw_findings": [
    {
      "agent": "cosmos-sdk-reviewer",
      "severity": "P2",
      "file": "x/mymodule/keeper.go",
      "line": 45,
      "finding": "Missing event emission after state change",
      "details": "State is modified but no TypedEvent is emitted"
    },
    {
      "agent": "security-sentinel",
      "severity": "P2",
      "file": "x/mymodule/keeper.go",
      "line": 45,
      "finding": "No audit trail for state modification",
      "details": "Security best practice requires logging state changes"
    },
    {
      "agent": "cosmos-proto-expert",
      "severity": "P2",
      "file": "proto/mymodule/tx.proto",
      "line": 12,
      "finding": "Use string for coin amounts",
      "details": "uint64 causes precision issues, use string"
    },
    {
      "agent": "cosmos-sdk-reviewer",
      "severity": "P2",
      "file": "proto/mymodule/tx.proto",
      "line": 12,
      "finding": "Coin amount should be sdk.Coin type",
      "details": "Don't use raw uint64, use proper SDK types"
    }
  ]
}
```

**Deduplication Algorithm:**
```python
def deduplicate_findings(findings):
    groups = []

    for finding in findings:
        # Try to match with existing groups
        matched = False

        for group in groups:
            if is_duplicate(finding, group):
                group['findings'].append(finding)
                group['agent_consensus'] += 1
                matched = True
                break

        if not matched:
            groups.append({
                'primary_finding': finding,
                'findings': [finding],
                'agent_consensus': 1
            })

    return groups

def is_duplicate(f1, group):
    """Check if finding is duplicate of group"""
    primary = group['primary_finding']

    # Same file and line = likely duplicate
    if f1['file'] == primary['file'] and abs(f1['line'] - primary['line']) <= 2:
        # Check semantic similarity
        if semantic_similarity(f1['finding'], primary['finding']) > 0.7:
            return True

    # Same issue mentioned in multiple locations
    if keyword_overlap(f1, primary) > 3:
        if same_root_cause(f1, primary):
            return True

    return False
```

**Output Format:**
```markdown
## Synthesized Review Findings

**Agents Run:** 4 (cosmos-sdk-reviewer, security-sentinel, cosmos-proto-expert, cosmos-ibc-expert)
**Raw Findings:** 23
**Unique Findings:** 12 (52% reduction through deduplication)

---

### P1 CRITICAL (Must Fix Before Merge): 2 findings

#### 1. Missing event emission for state changes
**File:** `x/mymodule/keeper.go:45`
**Flagged by:** cosmos-sdk-reviewer, security-sentinel (2 agents agree)
**Priority Rationale:** Consensus safety + Security audit requirement

**Issue:**
State is modified without emitting a TypedEvent. This violates both:
- Cosmos SDK best practices (events for all state changes)
- Security audit trail requirements

**Related Findings:**
- cosmos-sdk-reviewer: "Missing event emission after state change"
- security-sentinel: "No audit trail for state modification"

**Recommended Fix:**
```go
// At x/mymodule/keeper.go:45, after state change:
ctx.EventManager().EmitTypedEvent(&types.EventStateChanged{
    Module: "mymodule",
    Key: key,
    Value: value,
})
```

**Verification:**
- [ ] Check that event is defined in proto/mymodule/events.proto
- [ ] Add test that verifies event emission
- [ ] Run: `go test ./x/mymodule/...`

---

#### 2. Incorrect coin amount type in proto
**File:** `proto/mymodule/tx.proto:12`
**Flagged by:** cosmos-proto-expert, cosmos-sdk-reviewer (2 agents agree)
**Priority Rationale:** Breaking API change needed for correctness

**Issue:**
Using `uint64` for coin amounts causes precision loss and doesn't follow SDK conventions.

**Related Findings:**
- cosmos-proto-expert: "Use string for coin amounts"
- cosmos-sdk-reviewer: "Coin amount should be sdk.Coin type"

**Recommended Fix:**
```protobuf
// Change from:
uint64 amount = 1;

// To:
cosmos.base.v1beta1.Coin amount = 1 [(gogoproto.nullable) = false];
```

**Verification:**
- [ ] Run: `make proto-gen`
- [ ] Update all references to use sdk.Coin
- [ ] Update tests
- [ ] This is a breaking change - bump proto version

---

### P2 IMPORTANT (Should Fix): 5 findings

[... similar detailed format for P2 ...]

---

### P3 NICE-TO-HAVE (Optional): 5 findings

[... brief list for P3 ...]

---

## Action Plan

### Immediate Actions (P1 - Estimated 20 minutes):
1. Add event emission in keeper.go:45 (10 min)
2. Fix proto coin type (10 min)
3. Run tests to verify fixes

### Before Merge (P2 - Estimated 45 minutes):
1. Fix validation issues (3 findings - 30 min)
2. Add missing tests (2 findings - 15 min)

### Backlog (P3 - Can defer):
- Documentation improvements
- Minor code style adjustments

### Next Steps:
```
**Ready to fix these issues?**
1. Yes - Start with P1 issues using workflows:work
2. Review - Let me explain any finding in detail
3. Export - Save this report to file
4. Issues - Create GitHub issues for tracking
```

---

## Statistics

| Metric | Value |
|--------|-------|
| Agents Run | 4 |
| Raw Findings | 23 |
| After Deduplication | 12 |
| Noise Reduction | 48% |
| Consensus Findings (2+ agents) | 4 |
| Auto-prioritized to P1 | 2 |
| Estimated Fix Time | 65 minutes total |
```

#### Deduplication Strategies

**Strategy 1: Location-Based**
- Same file + similar line numbers (±2 lines)
- Likely the same issue from different perspectives

**Strategy 2: Semantic Similarity**
- Use embeddings or keyword matching
- "Missing event" ≈ "No audit trail" ≈ "Event not emitted"

**Strategy 3: Root Cause Analysis**
- Multiple symptoms of same root cause
- Example: "No validation" → causes "Panic risk" + "Invalid state"
- Group under root cause

**Strategy 4: Cross-Agent Patterns**
- Learn common agent overlaps:
  - security-sentinel + cosmos-security-auditor often flag same issues
  - cosmos-sdk-reviewer + cosmos-proto-expert overlap on proto conventions

**Strategy 5: Consensus Elevation**
- If 2+ agents flag the same issue → Increase priority
- If 3+ agents flag → Auto-elevate to P1

---

## Integration Strategy

### 4. How Meta-Agent & Hybrid Chaining Fit Together

#### New Command: workflows:auto

```yaml
---
name: workflows:auto
description: Automatically analyze intent and route to appropriate workflow with intelligent agent chaining
argument-hint: "[user request in natural language]"
---

# Automatic Workflow Routing

Let the meta-orchestrator analyze your request and execute the optimal workflow with smart agent selection.

## Workflow

### 1. Analyze Intent

<user_request> #$ARGUMENTS </user_request>

Task meta-orchestrator with:
- Parse user intent
- Analyze repository context
- Recommend workflow chain
- Present plan for approval

### 2. Execute Workflow Chain

Based on meta-orchestrator recommendation, execute appropriate workflow(s) using hybrid chaining model.

### 3. Synthesize & Report

Use finding-synthesizer for multi-agent results, present actionable output.
```

#### Integration Points

**Point 1: Enhance Existing workflows:review**
```markdown
# In commands/workflows/review.md

## Workflow

### 1. Determine Review Target
[existing logic]

### 2. Analyze Changed Files
# CHANGE: Delegate to meta-orchestrator
Task meta-orchestrator with:
- Analyze changed files
- Build trigger map
- Select optimal agents (with deduplication rules)
- Return agent list

### 3. Run Lint Gates (NEW - Stage 1)
[Add Stage 1 from hybrid model]

### 4. Pattern Detection (NEW - Stage 2)
Task code-simplifier with quick analysis
Use output to inform Stage 5 agent selection

### 5. Domain Review (ENHANCED - Stage 3)
<parallel_tasks>
# Use agent list from meta-orchestrator
# Apply deduplication rules
</parallel_tasks>

### 6. Synthesize (NEW - Stage 4)
Task finding-synthesizer with:
- Raw findings from all agents
- Deduplicate and cross-reference
- Output synthesized findings

### 7. Triage (ENHANCED - Stage 5)
Use existing workflows:triage but with synthesized input
```

**Point 2: Add Meta-Agent to Other Workflows**

For each workflow (plan, work, etc.), add meta-orchestrator as optional coordinator:

```markdown
# Option A: Direct execution (current behavior)
User calls /workflows:plan directly

# Option B: Meta-orchestrated (new behavior)
User calls /workflows:auto "I want to add a feature"
  → meta-orchestrator selects workflows:plan
  → sets up context
  → monitors execution
  → suggests next workflow when done
```

**Point 3: Backward Compatibility**

```markdown
# Old way still works:
/workflows:review 123

# New way:
/workflows:auto "review PR 123"
  → routes to workflows:review
  → but with hybrid chaining enhancements
```

#### Migration Path

**Phase 1: Add New Components**
1. Create `agents/orchestration/meta-orchestrator.md`
2. Create `agents/synthesis/finding-synthesizer.md`
3. Create `commands/workflows/auto.md`
4. Don't touch existing workflows yet

**Phase 2: Enhance Review Workflow**
1. Update `workflows:review` to use hybrid chaining
2. Add 5-stage pipeline
3. Integrate finding-synthesizer
4. Keep backward compatibility

**Phase 3: Add Meta-Orchestration**
1. Test `workflows:auto` on review workflow
2. Gather feedback
3. Expand to other workflows (plan, work)

**Phase 4: Optimize**
1. Collect usage data
2. Tune agent selection rules
3. Improve deduplication algorithms
4. Add learning mechanisms

---

## Implementation Roadmap

### Phase 1: Foundation (Week 1)

**Goals:** Create core new agents, no integration yet

**Tasks:**
- [ ] Create `agents/orchestration/meta-orchestrator.md`
  - Intent recognition logic
  - Workflow selection rules
  - Agent selection logic
  - Initial prompt structure

- [ ] Create `agents/synthesis/finding-synthesizer.md`
  - Deduplication logic
  - Consensus prioritization
  - Output formatting
  - Initial prompt structure

- [ ] Test agents in isolation
  - Manual invocation
  - Verify output format
  - Iterate on prompts

**Success Criteria:**
- ✅ Meta-orchestrator can parse 10 test intents correctly
- ✅ Finding-synthesizer can deduplicate sample findings
- ✅ Both agents produce expected output format

**Estimated Effort:** 8-12 hours

---

### Phase 2: Hybrid Chaining Prototype (Week 2)

**Goals:** Implement 5-stage pipeline in review workflow

**Tasks:**
- [ ] Update `commands/workflows/review.md`
  - Add Stage 1: Gates (lint, build, test)
  - Add Stage 2: Pattern Detection (code-simplifier)
  - Modify Stage 3: Smart parallel agents
  - Add Stage 4: Synthesis (finding-synthesizer)
  - Add Stage 5: Triage with action plan

- [ ] Add agent deduplication rules
  - Document overlap patterns
  - Implement selection logic
  - Add to meta-orchestrator

- [ ] Test on real PRs
  - Run on 5-10 historical PRs
  - Compare output to current workflow
  - Measure time savings and quality

**Success Criteria:**
- ✅ Review workflow completes 5 stages successfully
- ✅ Findings are deduplicated (30%+ reduction)
- ✅ Execution time reduced by 20%+
- ✅ Output is more actionable

**Estimated Effort:** 12-16 hours

---

### Phase 3: Meta-Orchestration (Week 3)

**Goals:** Add intelligent routing with workflows:auto

**Tasks:**
- [ ] Create `commands/workflows/auto.md`
  - Intent parsing
  - Workflow routing
  - Context management
  - Multi-step coordination

- [ ] Integrate with existing workflows
  - Update workflows:plan
  - Update workflows:work
  - Keep backward compatibility

- [ ] Add workflow chaining logic
  - plan → plan_review → work
  - review → triage → resolve_pr_parallel
  - Checkpoint between steps

- [ ] Test end-to-end scenarios
  - "Implement new feature" (full cycle)
  - "Review PR" (single workflow)
  - "Fix bug" (quick path)

**Success Criteria:**
- ✅ workflows:auto correctly routes 10 test scenarios
- ✅ Multi-step workflows maintain context
- ✅ Users can approve/skip steps
- ✅ Existing workflows still work without meta-agent

**Estimated Effort:** 16-20 hours

---

### Phase 4: Learning & Optimization (Week 4+)

**Goals:** Add feedback loops and continuous improvement

**Tasks:**
- [ ] Add usage tracking
  - Which findings get accepted/rejected
  - Which agents find the most issues
  - Which workflows are most used
  - Track time savings

- [ ] Build pattern database
  - Common issues by module
  - High-value agent combinations
  - Project-specific conventions

- [ ] Optimize agent selection
  - A/B test different agent combinations
  - Tune deduplication thresholds
  - Improve consensus rules

- [ ] Add user preferences
  - "Always skip performance-oracle for small PRs"
  - "Always run cosmos-ibc-expert in this repo"
  - Custom priority rules

**Success Criteria:**
- ✅ System learns from 50+ reviews
- ✅ Agent selection improves over time
- ✅ User satisfaction increases
- ✅ False positive rate decreases

**Estimated Effort:** Ongoing

---

### Rollout Strategy

**Alpha (Internal Testing):**
- Use on celestia-engineering repo itself
- Test workflows:auto on own development
- Gather dogfooding feedback

**Beta (Limited Release):**
- Enable for 1-2 celestia repos
- Document any issues
- Iterate on prompts and logic

**GA (General Availability):**
- Update version to 3.0.0 (major version for breaking changes)
- Update documentation
- Announce new capabilities
- Keep old workflows as aliases

---

## Open Questions

### Technical Questions

**Q1: How do we handle agent timeouts?**
```
Scenario: cosmos-ibc-expert takes 60s, but we want results faster

Options:
A. Hard timeout at 30s, skip agent if exceeds
B. Show partial results, continue in background
C. Use faster model (opus → sonnet) for large diffs

Recommendation: ?
```

**Q2: How do we store learning data?**
```
Options:
A. Local file: ~/.claude/celestia-engineering-learnings.json
B. Git repo: .claude-plugin/learnings.json (per project)
C. No persistence (start fresh each session)

Recommendation: ?
```

**Q3: How do we handle disagreements between agents?**
```
Scenario: cosmos-proto-expert says "use string", cosmos-sdk-reviewer says "use sdk.Coin"

Options:
A. Present both options, let user decide
B. Meta-orchestrator makes final decision based on priorities
C. Escalate to higher-tier model (sonnet → opus)

Recommendation: ?
```

**Q4: Should code-simplifier run twice?**
```
Current plan: code-simplifier runs in Stage 2 for pattern detection

Question: Should it ALSO run in Stage 3 with other agents?
- PRO: Gets full context from parallel execution
- CON: Redundant, wastes time
- ALTERNATIVE: Reuse Stage 2 findings, just include in synthesis

Recommendation: ?
```

### UX Questions

**Q5: How much control do users want?**
```
Options:
A. Full auto: workflows:auto does everything, minimal prompts
B. Checkpoint: Ask user between each stage
C. Configurable: Let users set preference

Recommendation: ?
```

**Q6: How do we present multi-step workflow plans?**
```
When meta-orchestrator suggests: plan → plan_review → work → review

Options:
A. Show all steps upfront, ask for approval
B. Show only next step, ask to continue after each
C. Execute first step, then present next options

Recommendation: ?
```

**Q7: What should workflows:auto do with ambiguous requests?**
```
User: "help me with the IBC module"

This could mean:
- Review existing IBC code
- Plan new IBC feature
- Debug IBC issue
- Learn about IBC patterns

Options:
A. Ask clarifying question immediately
B. Analyze repo context to infer intent
C. Present multiple options

Recommendation: ?
```

### Product Questions

**Q8: Should this be opt-in or default?**
```
When releasing v3.0.0:

Options:
A. workflows:auto is new opt-in feature, old workflows unchanged
B. Old workflows automatically use hybrid chaining (breaking change)
C. Add config flag to enable new behavior

Recommendation: ?
```

**Q9: How do we version this?**
```
Hybrid chaining is a significant change:

Options:
A. Major version bump to 3.0.0 (breaking change)
B. Minor version bump to 2.3.0 (new feature, backward compatible)
C. Create separate plugin: celestia-engineering-v3

Recommendation: ?
```

**Q10: Should finding-synthesizer be user-invocable?**
```
Should users be able to call it directly?

Use case: "I have findings from multiple sources, help me synthesize"

Options:
A. Yes, make it a standalone agent
B. No, only used internally by workflows
C. Add as a command: /synthesis:deduplicate

Recommendation: ?
```

---

## Success Metrics

### Quantitative Metrics

| Metric | Current | Target | How to Measure |
|--------|---------|--------|----------------|
| **Duplicate Findings** | ~50% overlap | <20% overlap | Count unique vs. total findings |
| **Review Time** | ~180s | <130s | Time from start to final output |
| **Findings Quality** | Manual triage | Auto-prioritized | User accepts P1 findings >80% |
| **Early Failures** | 0 (run all agents anyway) | >30% | % of reviews stopped at Stage 1 |
| **Agent Efficiency** | 10 agents avg | 6 agents avg | Agents run per review |
| **False Positives** | Unknown | <15% | User marks finding as incorrect |

### Qualitative Metrics

| Metric | Current | Target | How to Measure |
|--------|---------|--------|----------------|
| **User Confusion** | Must know workflow names | Natural language | Track usage of workflows:auto |
| **Actionability** | List of problems | Prioritized action plan | User completes fixes faster |
| **Context Preservation** | Manual across workflows | Automatic | Multi-step workflows complete smoothly |
| **Learning** | Static | Improves over time | Track repeat issues decreasing |

### Before/After Comparison

**Scenario: Review PR with IBC changes, 200 LOC**

**Before (Current System):**
```
1. User runs: /workflows:review 123
2. Lint runs (pass)
3. All 10 agents run in parallel (180s)
4. Produces 24 raw findings (12 duplicates)
5. User manually triages findings
6. User manually prioritizes
7. User manually creates fix plan
Total Time: 180s + manual work
Output: Overwhelming list of findings
```

**After (Hybrid + Meta-Agent):**
```
1. User runs: /workflows:auto "review PR 123"
2. Meta-orchestrator analyzes → routes to review
3. Stage 1: Lint (30s, pass)
4. Stage 2: code-simplifier quick scan (20s, MEDIUM complexity)
5. Stage 3: 6 relevant agents in parallel (90s)
6. Stage 4: finding-synthesizer deduplicates (30s)
   - 24 raw findings → 12 unique findings
7. Stage 5: Auto-triage with action plan (20s)
Total Time: 190s fully automated
Output: Clean prioritized list with fix plan
```

**Improvement:**
- ✅ Slightly faster (190s vs 180s+manual)
- ✅ 50% fewer duplicate findings
- ✅ Fully automated triage
- ✅ Actionable output
- ✅ Better UX (natural language)

---

## Alternative Architectures Considered

### Alternative 1: Single Mega-Agent

**Concept:** One large agent that does everything

```
meta-mega-agent:
- Reviews code
- Checks security
- Validates proto
- Triages findings
- All in one prompt
```

**Pros:**
- Simpler architecture
- No coordination needed
- Single model call

**Cons:**
- ❌ Massive context window required
- ❌ Can't specialize deeply
- ❌ No parallelization
- ❌ Hard to debug/iterate
- ❌ Expensive (must use Opus for everything)

**Verdict:** Rejected - Loses specialization benefits

---

### Alternative 2: Waterfall Sequential

**Concept:** Run agents sequentially, each building on previous

```
Stage 1: security-sentinel finds security issues
   ↓
Stage 2: cosmos-sdk-reviewer focuses on areas security-sentinel flagged
   ↓
Stage 3: code-simplifier suggests how to fix issues
   ↓
Stage 4: cosmos-proto-expert validates proposed changes
```

**Pros:**
- Each agent informs the next
- Deep, focused analysis
- Can stop early if critical issues found

**Cons:**
- ❌ Very slow (4 agents × 30s = 120s minimum)
- ❌ No parallelization
- ❌ Dependencies create bottlenecks
- ❌ If early agent misses something, later agents won't catch it

**Verdict:** Rejected - Too slow

---

### Alternative 3: Hierarchical Teams

**Concept:** Organize agents into teams with team leads

```
Security Team (lead: cosmos-security-auditor)
├─ security-sentinel
└─ cosmos-ibc-expert (for IBC security)

Code Quality Team (lead: cosmos-sdk-reviewer)
├─ code-simplifier
├─ cosmos-proto-expert
└─ cosmos-test-reviewer

Performance Team (lead: performance-oracle)
└─ cosmos-gas-optimizer
```

**Pros:**
- Clear organization
- Team leads can synthesize team findings
- Can parallelize teams

**Cons:**
- ❌ Complex coordination
- ❌ Artificial boundaries (where does state-machine-reviewer go?)
- ❌ Team leads add extra layer
- ❌ Harder to understand for users

**Verdict:** Interesting but too complex for current needs

---

### Alternative 4: Tiered Execution

**Concept:** Quick pass, then detailed pass if needed

```
Tier 1 (Fast Models - Haiku):
- Run all agents with Haiku for quick scan
- Flag areas of concern

Tier 2 (Powerful Models - Opus):
- Only run Opus agents on flagged areas
- Deep analysis of problematic code
```

**Pros:**
- Cost-effective (mostly use cheap models)
- Still gets deep analysis where needed
- Fast baseline

**Cons:**
- ❌ Haiku might miss subtle issues
- ❌ Agents need to run twice
- ❌ Unclear how to "flag areas"
- ❌ May not save much time overall

**Verdict:** Could revisit for cost optimization later

---

### Why Hybrid Staged Pipeline Won

**Chosen Architecture: Hybrid Staged Pipeline**

```
Stage 1: Automated gates (sequential, fail-fast)
Stage 2: Pattern detection (quick single agent)
Stage 3: Specialized review (smart parallel)
Stage 4: Synthesis (sequential processing)
Stage 5: Triage (action planning)
```

**Why it's the best:**
1. ✅ **Fast**: Parallelizes where possible, fails fast on gates
2. ✅ **Smart**: Conditional agent selection based on patterns
3. ✅ **Clean**: Synthesis reduces noise
4. ✅ **Actionable**: Triage produces fix plan
5. ✅ **Flexible**: Can skip stages if not needed
6. ✅ **Debuggable**: Clear stage boundaries
7. ✅ **Backward compatible**: Existing workflows still work
8. ✅ **Incremental**: Can deploy stage by stage

---

## Next Steps for Planning

### Questions for Discussion

1. **Agent Deduplication Rules**: What's your opinion on the proposed rules? Any concerns?

2. **Synthesis Output Format**: Is the proposed format (with consensus, cross-references, fix plans) what you want?

3. **Meta-Agent Scope**: Should meta-orchestrator just route, or should it also coordinate execution?

4. **Checkpoint Strategy**: How often should the system ask user for approval in multi-step workflows?

5. **Learning Storage**: Where should we store learnings? Local file, git repo, or no persistence?

6. **Versioning**: Should this be v3.0.0 (breaking) or v2.3.0 (additive)?

7. **Rollout**: Alpha test on celestia-engineering itself, then expand?

### Validation Needed

- [ ] Review hybrid chaining stages - do they make sense?
- [ ] Review agent deduplication rules - are they sound?
- [ ] Review synthesis output format - is it actionable?
- [ ] Review meta-orchestrator responsibilities - right scope?
- [ ] Review implementation roadmap - realistic timeline?

### Ready to Proceed?

This is a comprehensive plan. When you're ready to move forward, we can:

1. **Iterate on the plan** - Adjust any aspects based on your feedback
2. **Create design docs** - Break down into detailed specs for each component
3. **Start Phase 1** - Begin implementing meta-orchestrator and finding-synthesizer
4. **Prototype** - Build a minimal version to validate the concept

What aspects would you like to discuss or refine?
