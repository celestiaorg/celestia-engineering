# compound-engineering-celestia

Celestia/Cosmos SDK development workflows for Claude Code.

## Components

| Type | Count | Description |
|------|-------|-------------|
| Agents | 4 | Specialized code reviewers |
| Commands | 4 | Workflow orchestration |
| Skills | 1 | Development patterns |

## Agents

| Agent | Purpose |
|-------|---------|
| `cosmos-sdk-reviewer` | Proto definitions, keeper patterns, typed events, tests |
| `cosmos-proto-expert` | gRPC/protobuf design, backwards compatibility |
| `cosmos-security-auditor` | Security vulnerabilities, authorization, IBC safety |
| `cosmos-test-reviewer` | Test coverage, test patterns, integration tests |

## Commands

| Command | Purpose |
|---------|---------|
| `/compound-engineering-celestia:workflows:review` | Comprehensive code review with all agents |
| `/compound-engineering-celestia:workflows:plan` | Create implementation plans for modules |
| `/compound-engineering-celestia:workflows:work` | Execute plans with quality gates |
| `/compound-engineering-celestia:workflows:compound` | Document solved problems |

## Skills

| Skill | Purpose |
|-------|---------|
| `cosmos-patterns` | Module structure, proto conventions, keeper patterns |

## Installation

### Option 1: Clone to plugins directory

```bash
git clone https://github.com/celestiaorg/compound-engineering-celestia ~/.claude/plugins/compound-engineering-celestia
```

### Option 2: Manual copy

Copy this directory to `~/.claude/plugins/compound-engineering-celestia`

### Verify installation

Restart Claude Code and run:
```
/compound-engineering-celestia:workflows:review --help
```

## Usage

### Code Review
```
/compound-engineering-celestia:workflows:review 123
```
Reviews PR #123 using all 4 specialized agents.

### Plan a Module
```
/compound-engineering-celestia:workflows:plan "Add a burn module that allows users to burn TIA"
```
Creates a detailed implementation plan.

### Execute a Plan
```
/compound-engineering-celestia:workflows:work plan.md
```
Implements the plan with continuous testing.

### Document a Solution
```
/compound-engineering-celestia:workflows:compound
```
Documents the recently solved problem.

## Customization

### Add a new agent
1. Create `agents/review/your-agent.md`
2. Follow the format in existing agents
3. Update README.md counts

### Add to review workflow
1. Edit `commands/workflows/review.md`
2. Add your agent to parallel_tasks or conditional_agents

### Add patterns
1. Add to `skills/cosmos-patterns/references/`
2. Update `skills/cosmos-patterns/SKILL.md`

## Contributing

1. Fork the repository
2. Make changes
3. Update version in `.claude-plugin/plugin.json`
4. Update CHANGELOG.md
5. Submit PR

## License

MIT
