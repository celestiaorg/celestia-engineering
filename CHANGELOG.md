# Changelog

All notable changes to celestia-engineering will be documented in this file.

## [2.3.0] - 2026-01-22

### Added

- Repository context detection in `workflows:review` and `workflows:plan`
- Conditional agent invocation based on repo type (celestia-app, celestia-node, rsmt2d, generic Go)
- Support for non-Cosmos SDK repos (cosmos-specific agents skipped, general-purpose agents run)

### Changed

- `workflows:review`: Detects repo via `go.mod`, skips cosmos agents for non-cosmos repos
- `workflows:plan`: Provides repo-appropriate planning templates (Cosmos SDK vs generic Go)

## [2.2.1] - 2025-01-22

### Changed

- `workflows:resolve_pr_parallel` now always includes commit hash reference in comment replies

## [2.2.0] - 2025-01-15

### Added

**New Skill (1):**
- `update-plugin`: Streamlines updating the installed Claude Code plugin with latest changes from the local repo

## [2.1.0] - 2025-01-14

### Added

**New Agent (1):**
- `code-simplifier`: Identifies unnecessary complexity, over-engineering, premature abstractions, and redundant patterns. Added as a core agent that runs on every review.

### Changed

- Updated review workflow to include `code-simplifier` as a core agent alongside `cosmos-sdk-reviewer` and `security-sentinel`

## [2.0.0] - 2025-01-13

### Added

**New Agents (8):**
- `security-sentinel`: Input validation, authorization, OWASP vulnerabilities
- `performance-oracle`: Algorithmic complexity, caching, resource usage
- `data-integrity-guardian`: State consistency, migrations, genesis handling
- `cosmos-ibc-expert`: IBC packet handling, channel lifecycle, cross-chain security
- `cosmos-state-machine-reviewer`: ABCI lifecycle, determinism, consensus safety
- `cosmos-upgrade-validator`: Chain upgrades, state migrations, version compatibility
- `cosmos-gas-optimizer`: Gas efficiency, storage patterns, computation optimization
- `hyperlane-expert`: Hyperlane integration, ISM configuration, cross-chain messaging

**New Commands (4):**
- `workflows:deepen-plan`: Enhance plans with parallel research
- `workflows:triage`: Categorize and prioritize findings
- `workflows:resolve_pr_parallel`: Resolve PR comments in parallel
- `workflows:plan_review`: Multi-agent plan review before implementation

**New Skills (1):**
- `git-worktree`: Isolated parallel development without branch switching

### Changed

- Renamed from `compound-engineering-celestia` to `celestia-engineering`
- Updated all command prefixes to use new plugin name

## [1.0.0] - 2025-01-13

### Added
- Initial release
- 4 review agents:
  - cosmos-sdk-reviewer: Proto, keeper, events, tests
  - cosmos-proto-expert: gRPC/protobuf design
  - cosmos-security-auditor: Security, IBC, authorization
  - cosmos-test-reviewer: Test coverage and patterns
- 4 workflow commands:
  - workflows:review: Parallel code review
  - workflows:plan: Module planning
  - workflows:work: Plan execution
  - workflows:compound: Knowledge documentation
- 1 skill:
  - cosmos-patterns: Module structure, proto, keeper references
