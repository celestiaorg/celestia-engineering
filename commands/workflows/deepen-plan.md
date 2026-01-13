---
name: workflows:deepen-plan
description: Enhance an existing plan with parallel research agents for depth, best practices, and implementation details
argument-hint: "[path to plan file or 'current']"
---

# Deepen Plan

Enhance an existing implementation plan by running parallel research agents to add depth, best practices, and detailed implementation guidance.

## Prerequisites

- Existing plan file or plan in current context
- Access to research tools (Context7, web search)

## Workflow

### 1. Load Plan

<plan_input> #$ARGUMENTS </plan_input>

**Actions:**
- [ ] If path provided, read the plan file
- [ ] If 'current', use the most recent plan from context
- [ ] Parse plan sections and identify areas for deepening

### 2. Analyze Plan Sections

For each major section in the plan, identify:

```markdown
| Section | Type | Research Needed |
|---------|------|-----------------|
| Proto definitions | Technical | Cosmos SDK proto best practices |
| Keeper patterns | Technical | SDK keeper patterns, examples |
| State management | Technical | Storage patterns, migrations |
| Security | Security | Common vulnerabilities, auditing |
| Testing | Quality | Test patterns, coverage strategies |
```

### 3. Parallel Research Agents

<parallel_tasks>

Run research agents in parallel for EACH section:

1. **Task framework-docs-researcher** - Fetch latest Cosmos SDK documentation for each technical area
2. **Task best-practices-researcher** - Find community best practices and conventions
3. **Task git-history-analyzer** - Analyze how similar features were implemented in the codebase
4. **Task repo-research-analyst** - Find patterns in the current repository

</parallel_tasks>

### 4. Enhance Each Section

For each plan section, add:

```markdown
## [Section Name]

### Original Plan:
[Original content]

### Deepened Details:

**Best Practices:**
- [Practice from research]
- [Practice from research]

**Code Examples:**
```go
// Example from similar implementation
```

**Potential Pitfalls:**
- [Issue to avoid]
- [Issue to avoid]

**References:**
- [Link to documentation]
- [Link to similar implementation]
```

### 5. Add Implementation Checkpoints

Insert verification gates:

```markdown
### Checkpoint: After Proto Generation
- [ ] Run `make proto-gen`
- [ ] Verify generated Go files compile
- [ ] Check backwards compatibility

### Checkpoint: After Keeper Implementation
- [ ] Run `go build ./...`
- [ ] Run `go test ./...`
- [ ] Verify no linter warnings

### Checkpoint: Before PR
- [ ] All tests pass
- [ ] Documentation updated
- [ ] Changelog entry added
```

### 6. Add Edge Cases

Based on research, add edge case handling:

```markdown
### Edge Cases to Handle

1. **Empty Inputs**
   - What happens if [field] is empty?
   - Validation: [specific check]

2. **Maximum Limits**
   - What's the maximum [value]?
   - Gas implications: [estimate]

3. **Concurrent Access**
   - Race condition scenarios
   - Locking strategy: [approach]

4. **Upgrade Scenarios**
   - State migration needed?
   - Backwards compatibility: [notes]
```

### 7. Output Enhanced Plan

Present the deepened plan with:

```markdown
## Deepened Plan: [Feature Name]

### Research Summary:
- **Documentation Sources:** [count] sources consulted
- **Code Examples Found:** [count] relevant examples
- **Best Practices Added:** [count] practices identified

### Enhanced Sections:
[Full enhanced plan content]

### Next Steps:
1. Execute with /workflows:work
2. Request further research on specific areas
3. Export enhanced plan to file
```

### 8. Save Option

Offer to save the enhanced plan:

```
**Save enhanced plan?**
1. Yes - save to [original-path]-deepened.md
2. Yes - save to custom path
3. No - continue in context only
```
