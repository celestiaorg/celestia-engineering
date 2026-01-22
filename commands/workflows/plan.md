---
name: workflows:plan
description: Create implementation plans for Cosmos SDK modules and features
argument-hint: "[feature description, module name, or improvement idea]"
---

# Implementation Planning

Transform feature descriptions into well-structured implementation plans.

## Prerequisites

- Go codebase with `go.mod`
- Clear feature requirements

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
> Cosmos SDK-specific planning steps (proto definitions, keeper design, module registration) will be skipped.
> Using generic Go implementation planning.

**If isCelestiaApp:**
> Full Cosmos SDK module planning available.

</repo_context>

### 1. Understand the Request

<feature_request> #$ARGUMENTS </feature_request>

**Questions to clarify (all repos):**
- [ ] What package/component does this belong to? (new or existing)
- [ ] What are the API/interface requirements?
- [ ] What state/data changes are required?
- [ ] What are the error handling needs?

**Additional questions (isCelestiaApp only):**
- [ ] What messages/queries are needed?
- [ ] Are there IBC interactions?
- [ ] What events should be emitted?

### 2. Research Phase

<parallel_tasks>

Run research in parallel:

**All repos:**
1. **Codebase Research**: Search for existing patterns in the codebase
   - Look at similar packages/components
   - Find existing API patterns
   - Check code conventions used

**If isCelestiaApp:**
2. **Cosmos SDK Docs**: Fetch current Cosmos SDK documentation
   - Module development guide
   - Keeper patterns
   - Message handling

3. **Similar Implementations**: Find reference implementations
   - cosmos/cosmos-sdk modules
   - Other Cosmos chains with similar features

**If isCelestiaNode:**
2. **Node Architecture**: Research celestia-node patterns
   - Service/subsystem structure
   - libp2p patterns
   - DA layer interfaces

**If isRsmt2d:**
2. **Algorithm Research**: Research cryptographic patterns
   - Existing algorithm implementations
   - Benchmark patterns
   - Correctness verification approaches

</parallel_tasks>

### 3. Design Interface/API

#### If isCelestiaApp: Design Proto Definitions

Based on research, design:

```protobuf
// Proto structure for the feature

// Messages (tx.proto)
message MsgXxx {
  option (cosmos.msg.v1.signer) = "signer";
  string signer = 1;
  // ... fields
}

message MsgXxxResponse {}

// Queries (query.proto)
service Query {
  rpc Xxx(QueryXxxRequest) returns (QueryXxxResponse);
}

// Events (events.proto)
message EventXxx {
  string field = 1;
}

// State types (types.proto)
message XxxState {
  // ...
}
```

#### If isCelestiaApp: Design Keeper Interface

```go
// Keeper interface design
type Keeper struct {
    storeKey      storetypes.StoreKey
    cdc           codec.BinaryCodec
    // Expected keepers
    bankKeeper    types.BankKeeper
}

// Key methods needed
func (k Keeper) Xxx(ctx context.Context, msg *types.MsgXxx) (*types.MsgXxxResponse, error)
func (k Keeper) GetXxx(ctx context.Context, key []byte) (types.XxxState, error)
func (k Keeper) SetXxx(ctx context.Context, key []byte, value types.XxxState)
```

#### If NOT isCelestiaApp: Design Go Interface

```go
// Interface design for the feature
type XxxService interface {
    // Core methods
    DoXxx(ctx context.Context, input Input) (Output, error)
    GetXxx(ctx context.Context, id string) (*Xxx, error)
}

// Implementation struct
type xxxService struct {
    // Dependencies
    store Store
    logger *slog.Logger
}

// Constructor
func NewXxxService(store Store, logger *slog.Logger) XxxService {
    return &xxxService{store: store, logger: logger}
}
```

### 4. Create Implementation Plan

#### If isCelestiaApp: Cosmos SDK Module Plan

```markdown
## Implementation Plan: [Feature Name]

### Overview
[Brief description of what this implements]

### Files to Create/Modify

**New Files:**
- `proto/celestia/xxx/v1/tx.proto` - Transaction messages
- `proto/celestia/xxx/v1/query.proto` - Query service
- `proto/celestia/xxx/v1/events.proto` - Event definitions
- `x/xxx/keeper.go` - Keeper implementation
- `x/xxx/module.go` - AppModule registration
- `x/xxx/types/msgs.go` - Message types
- `x/xxx/types/expected_keepers.go` - Keeper interfaces

**Modified Files:**
- `app/app.go` - Register module
- `app/encoding.go` - Register codec

### Implementation Steps

1. **Proto Definitions**
   - Create tx.proto with MsgXxx
   - Create query.proto with QueryXxx
   - Create events.proto with EventXxx
   - Run `make proto-gen`

2. **Types Package**
   - Implement ValidateBasic() for messages
   - Define expected keeper interfaces
   - Register types with codec

3. **Keeper Implementation**
   - Implement Keeper struct
   - Implement message handlers
   - Implement query handlers
   - Add event emission

4. **Module Registration**
   - Create AppModule
   - Register in app.go
   - Add genesis handling

5. **Tests**
   - Integration tests for handlers
   - Unit tests for validation
   - Query tests

### Acceptance Criteria
- [ ] All messages validate correctly
- [ ] State changes persist correctly
- [ ] Events emitted on success
- [ ] Queries return expected data
- [ ] Tests pass with >80% coverage
```

#### If NOT isCelestiaApp: Generic Go Implementation Plan

```markdown
## Implementation Plan: [Feature Name]

### Overview
[Brief description of what this implements]

### Files to Create/Modify

**New Files:**
- `pkg/xxx/xxx.go` - Core implementation
- `pkg/xxx/xxx_test.go` - Unit tests
- `pkg/xxx/options.go` - Configuration options

**Modified Files:**
- [Identify integration points]

### Implementation Steps

1. **Interface Design**
   - Define public interfaces
   - Define internal types
   - Document expected behavior

2. **Core Implementation**
   - Implement main functionality
   - Add error handling
   - Add logging

3. **Tests**
   - Unit tests for core functions
   - Table-driven tests for edge cases
   - Benchmarks if performance-critical

### Acceptance Criteria
- [ ] All public methods documented
- [ ] Error cases handled gracefully
- [ ] Tests pass with good coverage
```

### 5. Review Plan

Before finalizing, verify:

**All repos:**
- [ ] Follows existing codebase patterns
- [ ] Test approach is comprehensive
- [ ] Error handling is appropriate

**If isCelestiaApp:**
- [ ] Proto conventions match codebase
- [ ] Keeper patterns are consistent
- [ ] Events follow typed event patterns

### 6. Output

Present the complete plan and ask:

```
**Plan complete. What's next?**
1. Start implementation with /workflows:work
2. Refine the plan further
3. Export plan to file
```
