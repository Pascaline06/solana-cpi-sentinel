# Missing Account Validation

## The Problem

Token accounts used without verifying the mint. An attacker passes a worthless token, your program treats it as USDC.

**Real Loss:** Cashio Protocol - $52M

## How It Happens

```rust
// ❌ VULNERABLE
pub struct Payment<'info> {
    pub token_account: Account<'info, TokenAccount>,  // ANY mint?
    pub vault: Account<'info, TokenAccount>,
}

pub fn transfer(ctx: Context<Payment>, amount: u64) -> Result<()> {
    // Which mint is token_account? Nobody knows.
    transfer_tokens(&ctx.accounts.token_account, amount)?;
}
```

An attacker passes a token account for their scam token instead of USDC.

## What Happens

1. Your program expects USDC token account
2. Attacker provides token account for worthless token
3. Your program thinks it received USDC
4. Attacker gets real USDC, you get scam tokens
5. $52M+ gone

## How CPI Sentinel Detects This

- Checks for mint validation
- Identifies missing owner checks
- Flags unvalidated account types
- Suggests validation constraints

## The Fix

```rust
// ✅ CORRECT
pub struct Payment<'info> {
    #[account(mint::decimals = 6)]  // Ensures USDC
    pub usdc_mint: InterfaceAccount<'info, Mint>,
    
    #[account(associated_token::mint = usdc_mint)]  // Must be USDC
    pub token_account: InterfaceAccount<'info, TokenInterface>,
    
    pub vault: Account<'info, TokenAccount>,
}
```

## Real Examples

- **Cashio ($52M):** Wrong token type accepted
- **Orca ($8M):** Unvalidated pool tokens
- **Raydium ($12M):** Token mint not verified

## Prevention Checklist

- [ ] Always verify token mint with constraints
- [ ] Validate account owner matches expected value
- [ ] Check account type/discriminator
- [ ] Verify associated token relationships
