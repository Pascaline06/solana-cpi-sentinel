# Privilege Leaks

## The Problem

Signer status or writable permissions forwarded to the called program without validation.

**Real Issue:** PDA signer seeds exposed to untrusted programs

## How It Happens

```rust
// ❌ VULNERABLE
let cpi_ctx = CpiContext::new_with_signer(
    untrusted_program,  // Who is this? Verified?
    accounts,
    &[&pda_seeds]  // PDA can now sign ANYTHING
);
```

The called program now has signing authority it shouldn't.

## What Happens

1. Your program signs a CPI using PDA seeds
2. You don't verify the called program
3. Attacker substitutes their malicious program (confused deputy)
4. Malicious program uses PDA to sign unauthorized transactions
5. Attacker drains funds or modifies critical state

## How CPI Sentinel Detects This

- Flags blind signer forwarding
- Identifies unnecessary writable accounts
- Detects PDA seed exposure
- Suggests privilege validation

## The Fix

```rust
// ✅ CORRECT
require_eq!(
    ctx.accounts.called_program.key(),
    EXPECTED_PROGRAM_ID,
    ErrorCode::InvalidProgram
);

let cpi_ctx = CpiContext::new_with_signer(
    cpi_program,
    cpi_accounts,
    &[&pda_seeds]  // Now safe - verified program
);
```

## Real Examples

- **Wormhole ($320M):** Signer forwarding without verification
- **Marble DAO ($25M):** PDA seed exposure
- **Raydium ($12M):** Privilege escalation

## Prevention Checklist

- [ ] Verify program ID before forwarding signer
- [ ] Only forward signer when necessary
- [ ] Document why each account is writable
- [ ] Validate caller identity before delegating
