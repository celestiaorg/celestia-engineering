---
name: workflows:triage
description: Triage and categorize findings from code reviews, tests, or audits
argument-hint: "[source: 'review', 'tests', 'audit', or 'all']"
---

# Triage Findings

Systematically categorize and prioritize findings from code reviews, test failures, or security audits.

## Prerequisites

- Findings to triage (from review, tests, or audit)
- Access to codebase for context

## Workflow

### 1. Collect Findings

<triage_source> #$ARGUMENTS </triage_source>

**Actions:**
- [ ] If 'review', collect findings from most recent code review
- [ ] If 'tests', collect failing test output
- [ ] If 'audit', collect security audit findings
- [ ] If 'all', aggregate from all sources

### 2. Parse Findings

Extract structured data from each finding:

```markdown
| ID | Source | File | Line | Description | Raw Severity |
|----|--------|------|------|-------------|--------------|
| F1 | review | keeper.go | 45 | Missing validation | P2 |
| F2 | tests | handler_test.go | 100 | Test failure | - |
| F3 | audit | ibc.go | 200 | Security concern | Critical |
```

### 3. Categorize by Type

Group findings into categories:

```markdown
### Security Issues
- [ ] F3: Security concern in ibc.go:200

### Correctness Issues
- [ ] F2: Test failure in handler_test.go:100

### Code Quality
- [ ] F1: Missing validation in keeper.go:45

### Performance
- (none found)

### Documentation
- (none found)
```

### 4. Assess Impact

For each finding, assess:

```markdown
### F1: Missing validation in keeper.go:45

**Impact Assessment:**
- **Exploitability:** Can this be triggered by users? [Yes/No]
- **Data Risk:** Can this corrupt state? [Yes/No]
- **Consensus Risk:** Can this halt the chain? [Yes/No]
- **User Impact:** Does this affect user funds? [Yes/No]

**Severity:** P2 → P1 (upgraded due to data risk)
```

### 5. Prioritize

Apply priority matrix:

```
P1 CRITICAL (Must fix before merge):
- Security vulnerabilities
- Consensus failures
- Data corruption risks
- Breaking changes

P2 IMPORTANT (Should fix):
- Test failures
- Missing validation
- Performance regressions
- Missing error handling

P3 NICE-TO-HAVE (Can defer):
- Code style issues
- Minor optimizations
- Documentation gaps
- Non-blocking warnings
```

### 6. Create Fix Plan

For each P1/P2 finding, create actionable fix:

```markdown
### Fix Plan: F1 - Missing validation

**File:** keeper.go:45
**Issue:** Input not validated before processing
**Fix:**
```go
// Add at line 45
if err := msg.ValidateBasic(); err != nil {
    return nil, err
}
```

**Verification:**
- [ ] Run affected tests
- [ ] Check similar handlers have validation

**Estimated Effort:** 5 minutes
```

### 7. Generate Triage Report

```markdown
## Triage Report

**Source:** [review/tests/audit/all]
**Date:** [timestamp]
**Total Findings:** [count]

### Summary by Priority:
| Priority | Count | Must Fix |
|----------|-------|----------|
| P1 CRITICAL | [n] | Yes |
| P2 IMPORTANT | [n] | Recommended |
| P3 NICE-TO-HAVE | [n] | Optional |

### Summary by Category:
| Category | Count |
|----------|-------|
| Security | [n] |
| Correctness | [n] |
| Quality | [n] |
| Performance | [n] |

### Action Items:

**Immediate (P1):**
1. [ ] Fix F3: Security concern in ibc.go
   - Assignee: [suggest]
   - Effort: [estimate]

**Before Merge (P2):**
1. [ ] Fix F1: Missing validation in keeper.go
2. [ ] Fix F2: Test failure in handler_test.go

**Backlog (P3):**
- (tracked separately)

### Next Steps:
1. Start fixing with /workflows:work
2. Create GitHub issues for findings
3. Request re-review after fixes
```

### 8. Optional: Create Issues

Offer to create GitHub issues:

```
**Create GitHub issues for findings?**
1. Yes - create issues for all P1/P2 findings
2. Yes - create issues for P1 only
3. No - work from triage report only
```

If yes, use `gh issue create` for each finding with appropriate labels.
