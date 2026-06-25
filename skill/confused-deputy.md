# Confused Deputy Attacks

## The Problem

Programs don't verify which program they're calling. An attacker substitutes a malicious program that mimics the expected interface.

**Real Loss:** Wormhole Bridge - $320M

## How It Happens

```rust
// ❌ VULNERABLE
let cpi_ctx = CpiContext::new(
    ctx.accounts.token_program.to_account_info(),  // Could be ANYTHING
    token_instruction::Transfer { ... }
);
```

The `token_program` account is never verified. An attacker can pass their malicious program instead.

## What Happens

1. Your program thinks it's calling SPL Token
2. Attacker passes their malicious program
3. Malicious program steals funds or modifies state
4. Your program doesn't know it was exploited

## How CPI Sentinel Detects This

- Checks for explicit program ID verification
- Identifies unverified CPI calls
- Flags missing address checks
- Suggests fixes

## The Fix

```rust
// ✅ CORRECT
require_eq!(
    ctx.accounts.token_program.key(),
    spl_token::ID,
    ErrorCode::InvalidTokenProgram
);

let cpi_ctx = CpiContext::new(
    ctx.accounts.token_program.to_account_info(),
    token_instruction::Transfer { ... }
);
```

## Real Examples

- **Wormhole ($320M):** Core Bridge didn't verify called program
- **Marble DAO ($25M):** Similar confused deputy pattern
- **Raydium ($12M):** Router called unverified DEX

## Prevention Checklist

- [ ] Verify program ID before every CPI
- [ ] Use constants for known program IDs
- [ ] Reject unverified program accounts
- [ ] Document expected program IDs in comments
