# Ante Handler Patterns for Cosmos SDK

Ante handler decorator implementation patterns for Celestia/Cosmos SDK modules.

## Standard Decorator Pattern

Basic structure for most ante decorators:

```go
package ante

import (
    sdk "github.com/cosmos/cosmos-sdk/types"
    "github.com/yourorg/yourapp/x/mymodule/types"
)

// XxxDecorator validates xxx before transaction execution.
type XxxDecorator struct {
    keeper types.XxxKeeper
}

// NewXxxDecorator creates a new XxxDecorator.
func NewXxxDecorator(k types.XxxKeeper) XxxDecorator {
    return XxxDecorator{keeper: k}
}

// AnteHandle implements sdk.AnteDecorator.
func (d XxxDecorator) AnteHandle(
    ctx sdk.Context,
    tx sdk.Tx,
    simulate bool,
    next sdk.AnteHandler,
) (sdk.Context, error) {
    // 1. Extract relevant data from tx
    msgs := tx.GetMsgs()

    // 2. Validation logic
    for _, msg := range msgs {
        if err := d.validateMsg(msg); err != nil {
            return ctx, err
        }
    }

    // 3. Continue to next decorator
    return next(ctx, tx, simulate)
}
```

## Terminating Decorator Pattern

For protocol-injected transactions that have no signers (injected in PrepareProposal):

**When to use:**
- Transaction has no signers (protocol-injected)
- Must skip signature/sequence decorators
- Needs custom fee handling from module account

```go
package ante

import (
    "cosmossdk.io/errors"
    sdk "github.com/cosmos/cosmos-sdk/types"
    sdkerrors "github.com/cosmos/cosmos-sdk/types/errors"
    authtypes "github.com/cosmos/cosmos-sdk/x/auth/types"
    "github.com/yourorg/yourapp/x/mymodule/types"
)

// ProtocolTxTerminatorDecorator handles protocol-injected transactions completely
// and terminates the ante chain early. Must be placed early in the chain.
type ProtocolTxTerminatorDecorator struct {
    bankKeeper types.BankKeeper
}

// NewProtocolTxTerminatorDecorator creates a new terminating decorator.
func NewProtocolTxTerminatorDecorator(bk types.BankKeeper) ProtocolTxTerminatorDecorator {
    return ProtocolTxTerminatorDecorator{bankKeeper: bk}
}

// AnteHandle implements sdk.AnteDecorator.
func (d ProtocolTxTerminatorDecorator) AnteHandle(
    ctx sdk.Context,
    tx sdk.Tx,
    simulate bool,
    next sdk.AnteHandler,
) (sdk.Context, error) {
    // Check if this is our special tx type
    msg := isProtocolTx(tx)
    if msg == nil {
        // Not our tx type - continue with normal ante chain
        return next(ctx, tx, simulate)
    }

    // Reject user submissions - only valid when protocol-injected
    if ctx.IsCheckTx() || ctx.IsReCheckTx() || simulate {
        return ctx, errors.Wrap(sdkerrors.ErrInvalidRequest,
            "cannot be submitted by users; protocol-injected only")
    }

    // Validate the transaction
    feeTx, ok := tx.(sdk.FeeTx)
    if !ok {
        return ctx, errors.Wrap(sdkerrors.ErrInvalidRequest, "must implement FeeTx")
    }

    if err := d.validateProtocolTx(feeTx, msg); err != nil {
        return ctx, err
    }

    // Execute state changes (e.g., fee transfer)
    if err := d.bankKeeper.SendCoinsFromAccountToModule(
        ctx, types.ProtocolAddress, authtypes.FeeCollectorName, feeTx.GetFee(),
    ); err != nil {
        return ctx, errors.Wrap(err, "failed to transfer protocol fee")
    }

    // Optionally store data in context for message handler
    ctx = ctx.WithValue(types.ProtocolFeeKey{}, feeTx.GetFee())

    // TERMINATE - don't call next()
    // This skips signature verification, sequence increment, etc.
    return ctx, nil
}
```

## Chain Placement

Order matters in the ante handler chain:

```go
func NewAnteHandler(
    accountKeeper authkeeper.AccountKeeper,
    bankKeeper bankkeeper.Keeper,
    // ...
) sdk.AnteHandler {
    return sdk.ChainAnteDecorators(
        // 1. Setup - must be first
        ante.NewSetUpContextDecorator(),

        // 2. Terminating decorators - place early to skip rest of chain
        NewProtocolTxTerminatorDecorator(bankKeeper),

        // 3. Standard validation decorators
        ante.NewValidateBasicDecorator(),
        ante.NewTxTimeoutHeightDecorator(),

        // 4. Signature-related decorators
        ante.NewSetPubKeyDecorator(accountKeeper),
        ante.NewValidateSigCountDecorator(accountKeeper),
        ante.NewSigGasConsumeDecorator(accountKeeper, sigGasConsumer),
        ante.NewSigVerificationDecorator(accountKeeper, signModeHandler),

        // 5. Fee and sequence decorators
        ante.NewDeductFeeDecorator(accountKeeper, bankKeeper, feegrantKeeper, txFeeChecker),
        ante.NewIncrementSequenceDecorator(accountKeeper),
    )
}
```

## Anti-patterns

### Wrapper Decorators (avoid)

```go
// WRONG - Complex wrapper pattern with context flags
type EarlyDetector struct{}

func (d EarlyDetector) AnteHandle(ctx sdk.Context, tx sdk.Tx, simulate bool, next sdk.AnteHandler) (sdk.Context, error) {
    if isSpecialTx(tx) {
        ctx = ctx.WithValue(SpecialTxKey{}, true)  // Set flag
    }
    return next(ctx, tx, simulate)
}

type SkipWrapper struct {
    inner sdk.AnteDecorator
}

func (d SkipWrapper) AnteHandle(ctx sdk.Context, tx sdk.Tx, simulate bool, next sdk.AnteHandler) (sdk.Context, error) {
    if ctx.Value(SpecialTxKey{}) == true {
        return next(ctx, tx, simulate)  // Skip inner decorator
    }
    return d.inner.AnteHandle(ctx, tx, simulate, next)
}
```

**Problems:**
- Context flags create implicit coupling
- Each wrapper checks the same condition
- Hard to track which decorators are wrapped
- Testing requires mocking context values

### Force-fitting Unsigned Transactions

```go
// WRONG - Modifying existing decorators to skip special cases
func (d SigVerificationDecorator) AnteHandle(ctx sdk.Context, tx sdk.Tx, simulate bool, next sdk.AnteHandler) (sdk.Context, error) {
    if isSpecialTx(tx) {
        return next(ctx, tx, simulate)  // Skip silently
    }
    // ... normal verification
}
```

**Problems:**
- Spreads special-case logic across many decorators
- Easy to miss a decorator that needs modification
- Unclear which transaction types get special treatment

## Pattern Comparison

| Aspect | Wrapper Pattern | Terminator Pattern |
|--------|-----------------|-------------------|
| Code complexity | High (wrappers, context flags) | Low (single decorator) |
| Maintenance | Hard (track which decorators wrapped) | Easy (self-contained) |
| Understanding | Implicit skipping via flags | Explicit early return |
| Testing | Complex (mock context flags) | Simple (test one decorator) |

## ProcessProposal/PrepareProposal Integration

Protocol-injected transactions must be validated in both proposal phases:

```go
// ProcessProposal - verify the protocol tx is valid and required
func (app *App) ProcessProposalHandler(ctx sdk.Context, req *abci.RequestProcessProposal) (*abci.ResponseProcessProposal, error) {
    hasCondition := app.shouldInjectProtocolTx(ctx)
    hasProtocolTx := len(req.Txs) > 0 && isProtocolTx(req.Txs[0])

    // Condition present but no protocol tx
    if hasCondition && !hasProtocolTx {
        return reject("protocol tx required but not present")
    }

    // No condition but protocol tx present
    if !hasCondition && hasProtocolTx {
        return reject("protocol tx present but not required")
    }

    // Continue with normal validation
    return app.processRemainingTxs(ctx, req)
}
```

## Context Value Pattern

When passing data from ante handler to message handler:

```go
// types/context.go
package types

import sdk "github.com/cosmos/cosmos-sdk/types"

// ProtocolFeeKey is the context key for storing protocol fee amount.
type ProtocolFeeKey struct{}

// GetProtocolFee retrieves the protocol fee from context.
func GetProtocolFee(ctx sdk.Context) (sdk.Coins, bool) {
    val := ctx.Value(ProtocolFeeKey{})
    if val == nil {
        return nil, false
    }
    fee, ok := val.(sdk.Coins)
    return fee, ok
}
```
