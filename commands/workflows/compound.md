---
name: workflows:compound
description: Document solved problems to compound team knowledge for Cosmos SDK development
argument-hint: "[optional: problem description or 'recent']"
---

# Compound Knowledge Workflow

Document recently solved problems to build searchable institutional knowledge for Cosmos SDK development.

## Purpose

Turn every solved problem into a reusable solution. First occurrence takes 30 minutes to debug; with documentation, the second occurrence takes 2 minutes.

## Workflow

### 1. Identify the Problem

<problem_context> #$ARGUMENTS </problem_context>

If no argument provided, analyze:
- Recent conversation for solved issues
- Recent git commits for bug fixes
- Recent error messages that were resolved

**Gather:**
- [ ] What was the symptom/error?
- [ ] What was the root cause?
- [ ] What was the solution?
- [ ] How was it discovered?

### 2. Categorize the Problem

<categories>

Choose the most appropriate category:

| Category | Description | Example |
|----------|-------------|---------|
| `proto-issues` | Protobuf/gRPC problems | go_package errors, import issues |
| `keeper-bugs` | Keeper implementation issues | State not persisting, wrong context |
| `test-failures` | Test-related problems | Simapp setup, mocking issues |
| `build-errors` | Compilation/generation errors | Proto-gen failures, import cycles |
| `ibc-issues` | IBC-specific problems | Packet handling, channel errors |
| `genesis-issues` | Genesis import/export problems | Migration failures, state init |
| `query-issues` | Query service problems | Pagination, gRPC gateway |
| `event-issues` | Event emission problems | Missing events, wrong attributes |

</categories>

### 3. Create Documentation

Create file at `docs/solutions/{category}/{problem-slug}.md`:

```markdown
---
title: [Descriptive title]
category: [category from above]
tags: [relevant, tags, here]
created: [YYYY-MM-DD]
symptoms:
  - [Error message or symptom 1]
  - [Error message or symptom 2]
---

# [Problem Title]

## Symptoms

When you see:
```
[Exact error message or symptom]
```

## Root Cause

[Explanation of why this happens]

## Solution

[Step-by-step solution]

```go
// Code example if applicable
```

## Prevention

To avoid this in the future:
- [Prevention step 1]
- [Prevention step 2]

## Related

- [Link to related docs]
- [Link to similar issues]
```

### 4. Parallel Analysis (for complex problems)

<parallel_tasks>

For complex problems, run analysis agents:

1. **Context Analyzer**: Extract the full problem context
2. **Solution Extractor**: Identify the exact fix that worked
3. **Prevention Strategist**: Determine how to prevent recurrence
4. **Related Finder**: Find similar issues in existing docs

</parallel_tasks>

### 5. Specialized Agent Enhancement

Based on category, optionally invoke:

| Category | Agent | Purpose |
|----------|-------|---------|
| `keeper-bugs` | cosmos-sdk-reviewer | Add keeper best practices |
| `proto-issues` | cosmos-proto-expert | Add proto conventions |
| `test-failures` | cosmos-test-reviewer | Add test patterns |
| `ibc-issues` | cosmos-security-auditor | Add security considerations |

### 6. Create the Documentation File

```bash
# Create directory if needed
mkdir -p docs/solutions/{category}

# Write the documentation
# [Use Write tool to create the file]
```

### 7. Index Update

Add entry to `docs/solutions/INDEX.md`:

```markdown
## {Category}

| Problem | Symptoms | Solution |
|---------|----------|----------|
| [Title](./category/slug.md) | Error message snippet | Brief fix |
```

### 8. Summary

```markdown
## Knowledge Compounded

**Problem:** [Title]
**Category:** [category]
**File:** docs/solutions/{category}/{slug}.md

### Searchable By:
- Error: "[key error message]"
- Symptom: "[key symptom]"
- Tags: [tag1], [tag2]

### Team Impact:
- First occurrence: ~[X] minutes to solve
- With this doc: ~2 minutes to solve
- Time saved per occurrence: ~[X-2] minutes

### Next occurrence:
Team members can find this by:
1. Searching for the error message
2. Browsing docs/solutions/{category}/
3. Using grep: `grep -r "keyword" docs/solutions/`
```

## Tips

- **Be specific**: Include exact error messages
- **Be complete**: Include the full solution, not just hints
- **Be preventive**: Add how to avoid the issue
- **Be searchable**: Use tags and symptoms that people will search for
