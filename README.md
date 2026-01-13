# celestia-engineering

Celestia/Cosmos SDK development workflows for Claude Code.

## Components

| Type | Count | Description |
|------|-------|-------------|
| Agents | 12 | Specialized code reviewers |
| Commands | 8 | Workflow orchestration |
| Skills | 2 | Development patterns |

## Agents

### Cosmos SDK Reviewers

| Agent | Purpose |
|-------|---------|
| `cosmos-sdk-reviewer` | Proto definitions, keeper patterns, typed events, tests |
| `cosmos-proto-expert` | gRPC/protobuf design, backwards compatibility |
| `cosmos-security-auditor` | Security vulnerabilities, authorization, IBC safety |
| `cosmos-test-reviewer` | Test coverage, test patterns, integration tests |

### Cosmos Specialists

| Agent | Purpose |
|-------|---------|
| `cosmos-ibc-expert` | IBC packet handling, channel lifecycle, cross-chain security |
| `cosmos-state-machine-reviewer` | ABCI lifecycle, determinism, consensus safety |
| `cosmos-upgrade-validator` | Chain upgrades, state migrations, version compatibility |
| `cosmos-gas-optimizer` | Gas efficiency, storage patterns, computation optimization |

### General Purpose Reviewers

| Agent | Purpose |
|-------|---------|
| `security-sentinel` | Input validation, authorization, OWASP vulnerabilities |
| `performance-oracle` | Algorithmic complexity, caching, resource usage |
| `data-integrity-guardian` | State consistency, migrations, genesis handling |

### Cross-Chain

| Agent | Purpose |
|-------|---------|
| `hyperlane-expert` | Hyperlane integration, ISM configuration, cross-chain messaging |

## Commands

### Core Workflows

| Command | Purpose |
|---------|---------|
| `/celestia-engineering:workflows:review` | Intelligent code review with conditional agent selection |
| `/celestia-engineering:workflows:plan` | Create implementation plans for modules |
| `/celestia-engineering:workflows:work` | Execute plans with quality gates |
| `/celestia-engineering:workflows:compound` | Document solved problems |

### Advanced Workflows

| Command | Purpose |
|---------|---------|
| `/celestia-engineering:workflows:deepen-plan` | Enhance plans with parallel research |
| `/celestia-engineering:workflows:triage` | Categorize and prioritize findings |
| `/celestia-engineering:workflows:resolve_pr_parallel` | Resolve PR comments in parallel |
| `/celestia-engineering:workflows:plan_review` | Multi-agent plan review before implementation |

## Skills

| Skill | Purpose |
|-------|---------|
| `cosmos-patterns` | Module structure, proto conventions, keeper patterns |
| `git-worktree` | Isolated parallel development without branch switching |

## Installation

### Option 1: Clone to plugins directory

```bash
git clone https://github.com/celestiaorg/celestia-engineering ~/.claude/plugins/celestia-engineering
```

### Option 2: Manual copy

Copy this directory to `~/.claude/plugins/celestia-engineering`

### Verify installation

Restart Claude Code and run:
```
/celestia-engineering:workflows:review --help
```

## Usage

### Code Review
```
/celestia-engineering:workflows:review 123
```
Reviews PR #123 using intelligent agent selection. Agents are triggered based on file patterns:

**Always run:**
- `cosmos-sdk-reviewer` - Core SDK patterns
- `security-sentinel` - General security

**Conditional:**
| Agent | Triggers When |
|-------|---------------|
| `cosmos-proto-expert` | `*.proto` files changed |
| `cosmos-test-reviewer` | `*_test.go` files changed |
| `cosmos-ibc-expert` | IBC code (`OnRecvPacket`, `channeltypes`) |
| `cosmos-state-machine-reviewer` | ABCI code (`BeginBlock`, `EndBlock`) |
| `cosmos-upgrade-validator` | Upgrade/migration code |
| `cosmos-gas-optimizer` | Keeper/storage operations |
| `data-integrity-guardian` | Genesis or migration code |
| `hyperlane-expert` | Hyperlane imports (`Mailbox`, `ISM`) |
| `performance-oracle` | Complex iterations |

The summary report shows which agents ran and why.

### Plan a Module
```
/celestia-engineering:workflows:plan "Add a burn module that allows users to burn TIA"
```
Creates a detailed implementation plan.

### Review a Plan
```
/celestia-engineering:workflows:plan_review plan.md
```
Multi-agent review of the plan before implementation.

### Deepen a Plan
```
/celestia-engineering:workflows:deepen-plan plan.md
```
Enhance plan with research and best practices.

### Execute a Plan
```
/celestia-engineering:workflows:work plan.md
```
Implements the plan with continuous testing.

### Resolve PR Comments
```
/celestia-engineering:workflows:resolve_pr_parallel 123
```
Address all review comments in parallel.

### Triage Findings
```
/celestia-engineering:workflows:triage review
```
Categorize and prioritize review findings.

### Document a Solution
```
/celestia-engineering:workflows:compound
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
