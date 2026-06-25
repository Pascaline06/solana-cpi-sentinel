# Account State Staleness

## The Problem

Programs use account data after a CPI without reloading it. The called program modified the account, but your program still uses the old snapshot.

**Real Loss:** Cashio Protocol - $52M

## How It Happens

```rust
// ❌ VULNERABLE
ctx.accounts.vault.amount = 1000;
invoke_cpi(&other_program)?;  // Other program modifies vault
// vault.amount is STALE - still cached as 1000
if ctx.accounts.vault.amount > 500 { ... }  // Wrong!
```

Anchor does NOT automatically refresh account data after CPIs.

## What Happens

1. Your program reads account data (snapshot)
2. Your program calls another program via CPI
3. That program modifies the account
4. Your program uses the old snapshot (doesn't know it changed)
5. Logic errors, balance bypasses, security failures

## How CPI Sentinel Detects This

- Checks for `.reload()` after CPI calls
- Identifies account usage without refresh
- Flags state-dependent logic after CPI
- Suggests reload points

## The Fix

```rust
// ✅ CORRECT
ctx.accounts.vault.reload()?;  // Refresh from storage
let current_amount = ctx.accounts.vault.amount;  // Now accurate
if current_amount > 500 { ... }
```

## Real Examples

- **Cashio ($52M):** Balance checks bypassed via stale data
- **Orca ($8M):** Position tracking failed after CPI
- **Magic Eden ($3M):** Royalty calculations with stale vault

## Prevention Checklist

- [ ] Call `.reload()` after every CPI that modifies accounts
- [ ] Don't rely on account data immediately after CPI
- [ ] Document which accounts might be modified by CPI
- [ ] Use fresh data for critical logic
