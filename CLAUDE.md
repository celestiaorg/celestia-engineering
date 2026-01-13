# Development Guide for compound-engineering-celestia

## Versioning

This plugin uses semantic versioning (MAJOR.MINOR.PATCH).

- **MAJOR**: Breaking changes to command names or agent interfaces
- **MINOR**: New agents, commands, or skills
- **PATCH**: Bug fixes, documentation updates

### On every change:
1. Update version in `.claude-plugin/plugin.json`
2. Update CHANGELOG.md
3. Update component counts in README.md if applicable

## Directory Structure

```
compound-engineering-celestia/
├── .claude-plugin/
│   └── plugin.json          # Plugin configuration
├── agents/
│   └── review/              # Code review agents
├── commands/
│   └── workflows/           # Workflow commands
├── skills/
│   └── cosmos-patterns/     # Development patterns
├── README.md                # User documentation
├── CLAUDE.md                # This file
└── CHANGELOG.md             # Version history
```

## Adding an Agent

1. Create `agents/review/agent-name.md`:

```yaml
---
name: agent-name
description: Use this agent when...\n\nExamples:\n- <example>\n  Context: ...\n  user: "..."\n  assistant: "..."\n  <commentary>...</commentary>\n</example>
model: opus
---

You are an expert in...

## Review Checklist
...
```

2. Update README.md with new agent
3. Optionally add to `commands/workflows/review.md`

## Adding a Command

1. Create `commands/your-command.md` or `commands/workflows/your-command.md`:

```yaml
---
name: your-command
description: What this command does
argument-hint: "[optional arguments]"
---

# Command Title

## Workflow
...
```

2. Update README.md with new command

## Adding a Skill

1. Create `skills/skill-name/SKILL.md`:

```yaml
---
name: skill-name
description: What this skill provides
---

# Skill Title

## When to Use
...
```

2. Add reference files to `skills/skill-name/references/`
3. Update README.md with new skill

## Agent Invocation Pattern

In commands, invoke agents using:
```markdown
Task agent-name(input context)
```

For parallel execution:
```markdown
<parallel_tasks>
1. Task agent-one(context)
2. Task agent-two(context)
</parallel_tasks>
```

For conditional execution:
```markdown
<conditional_agents>
**If condition:**
- Task conditional-agent(context)
</conditional_agents>
```

## Celestia-Specific Conventions

### Proto packages
```protobuf
package celestia.modulename.v1;
option go_package = "github.com/celestiaorg/celestia-app/x/modulename/types";
```

### Module naming
- Use singular names: `burn`, `mint`, `staking`
- Proto package: `celestia.{module}.v1`
- Go package: `x/{module}/types`

### Test naming
- CamelCase: `TestBurnSuccess` not `TestBurn_Success`

## Pre-commit Checklist

- [ ] Version bumped in plugin.json
- [ ] CHANGELOG.md updated
- [ ] README.md counts accurate
- [ ] All agent descriptions include examples
- [ ] Commands have argument-hint if needed
