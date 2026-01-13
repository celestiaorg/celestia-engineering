---
name: workflows:plan_review
description: Have multiple specialized agents review a plan in parallel before implementation
argument-hint: "[path to plan file or 'current']"
---

# Plan Review

Review an implementation plan using multiple specialized agents to catch issues before coding begins.

## Prerequisites

- Implementation plan file or plan in context
- Understanding of project requirements

## Workflow

### 1. Load Plan

<plan_input> #$ARGUMENTS </plan_input>

**Actions:**
- [ ] If path provided, read the plan file
- [ ] If 'current', use the most recent plan from context
- [ ] Parse plan sections for review

### 2. Parallel Agent Review

<parallel_tasks>

Run specialized reviewers in parallel:

1. **Task architecture-strategist** - Review overall design and architecture
   - Module boundaries
   - Dependency direction
   - Separation of concerns
   - Scalability considerations

2. **Task security-sentinel** - Review security implications
   - Authorization model
   - Input validation plan
   - State protection
   - Attack surface

3. **Task performance-oracle** - Review performance aspects
   - Algorithmic complexity
   - Storage access patterns
   - Gas implications
   - Scaling concerns

4. **Task data-integrity-guardian** - Review data handling
   - State consistency
   - Migration safety
   - Genesis handling
   - Invariant coverage

</parallel_tasks>

### 3. Cosmos-Specific Review

For Cosmos SDK plans, also run:

<parallel_tasks>

1. **Task cosmos-sdk-reviewer** - Review SDK patterns
   - Keeper structure
   - Message handling
   - Event emission
   - Query implementation

2. **Task cosmos-proto-expert** - Review proto design
   - Message structure
   - Backwards compatibility
   - API design
   - Naming conventions

</parallel_tasks>

### 4. Collect Findings

Aggregate findings from all reviewers:

```markdown
### Architecture Review Findings:
- [Finding 1]
- [Finding 2]

### Security Review Findings:
- [Finding 1]
- [Finding 2]

### Performance Review Findings:
- [Finding 1]

### Data Integrity Review Findings:
- [Finding 1]

### Cosmos SDK Review Findings:
- [Finding 1]
- [Finding 2]

### Proto Design Review Findings:
- [Finding 1]
```

### 5. Categorize by Impact

```markdown
### Plan Blockers (Must Address Before Implementation):
- [ ] [Critical finding that invalidates current approach]

### Plan Improvements (Should Incorporate):
- [ ] [Finding that improves the plan significantly]

### Implementation Notes (Consider During Coding):
- [ ] [Finding relevant during implementation]

### Future Considerations (Track for Later):
- [ ] [Finding relevant for future iterations]
```

### 6. Generate Recommendations

For each blocker/improvement, generate specific recommendations:

```markdown
## Recommendation: [Title]

**Finding:** [Original finding]
**Impact:** [What could go wrong]
**Recommendation:** [Specific change to plan]

**Updated Plan Section:**
```markdown
[Original section with changes highlighted]
```
```

### 7. Plan Review Summary

```markdown
## Plan Review Complete

**Plan:** [Feature name]
**Reviewers:** 6 specialized agents
**Date:** [timestamp]

### Review Verdict: [APPROVED / NEEDS REVISION / BLOCKED]

### Summary:
| Category | Findings | Blockers |
|----------|----------|----------|
| Architecture | [n] | [n] |
| Security | [n] | [n] |
| Performance | [n] | [n] |
| Data Integrity | [n] | [n] |
| Cosmos SDK | [n] | [n] |
| Proto Design | [n] | [n] |

### Blockers (Must Fix):
1. [Blocker with recommendation]

### Improvements (Recommended):
1. [Improvement with recommendation]

### Implementation Notes:
1. [Note to remember during coding]

### Plan Strengths:
- [What the plan does well]
- [Good decisions made]

### Next Steps:
1. Address blockers and update plan
2. Incorporate recommended improvements
3. Begin implementation with /workflows:work
```

### 8. Update Plan Option

If revisions needed:

```
**Update plan with recommendations?**
1. Yes - incorporate all recommendations
2. Yes - incorporate blockers only
3. No - review recommendations manually
```

If yes, update the plan file with incorporated changes.

### 9. Approval Gate

```
**Plan Status:**
- Blockers resolved: [Yes/No]
- Improvements incorporated: [count]/[total]

**Ready to proceed with implementation?**
1. Yes - start /workflows:work
2. No - need more revisions
3. Request additional review
```
