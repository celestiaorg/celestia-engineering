---
name: workflows:plan
description: Create implementation plans for Cosmos SDK modules and features
argument-hint: "[feature description, module name, or improvement idea]"
---

# Cosmos SDK Module Planning

Transform feature descriptions into well-structured implementation plans for Cosmos SDK modules.

## Prerequisites

- Cosmos SDK codebase
- Clear feature requirements

## Workflow

### 1. Understand the Request

<feature_request> #$ARGUMENTS </feature_request>

**Questions to clarify:**
- [ ] What module does this belong to? (new or existing)
- [ ] What messages/queries are needed?
- [ ] What state changes are required?
- [ ] Are there IBC interactions?
- [ ] What events should be emitted?

### 2. Research Phase

<parallel_tasks>

Run research in parallel:

1. **Codebase Research**: Search for existing patterns in the codebase
   - Look at similar modules in x/
   - Find existing keeper patterns
   - Check proto conventions used

2. **Cosmos SDK Docs**: Use Context7 to fetch current Cosmos SDK documentation
   - Module development guide
   - Keeper patterns
   - Message handling

3. **Similar Implementations**: Find reference implementations
   - cosmos/cosmos-sdk modules
   - Other Cosmos chains with similar features

</parallel_tasks>

### 3. Design Proto Definitions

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

### 4. Design Keeper Interface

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

### 5. Create Implementation Plan

Structure the plan as:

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

1. **Proto Definitions** (1 hour)
   - Create tx.proto with MsgXxx
   - Create query.proto with QueryXxx
   - Create events.proto with EventXxx
   - Run `make proto-gen`

2. **Types Package** (1 hour)
   - Implement ValidateBasic() for messages
   - Define expected keeper interfaces
   - Register types with codec

3. **Keeper Implementation** (2 hours)
   - Implement Keeper struct
   - Implement message handlers
   - Implement query handlers
   - Add event emission

4. **Module Registration** (30 min)
   - Create AppModule
   - Register in app.go
   - Add genesis handling

5. **Tests** (2 hours)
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

### 6. Review Plan

Before finalizing, verify:
- [ ] Follows existing module patterns
- [ ] Proto conventions match codebase
- [ ] Keeper patterns are consistent
- [ ] Test approach is comprehensive

### 7. Output

Present the complete plan and ask:

```
**Plan complete. What's next?**
1. Start implementation with /workflows:work
2. Refine the plan further
3. Export plan to file
```
