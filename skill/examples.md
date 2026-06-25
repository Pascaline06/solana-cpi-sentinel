# Real Examples

## Example 1: Confused Deputy (Vulnerable)

```rust
use anchor_lang::prelude::*;

#[derive(Accounts)]
pub struct Transfer<'info> {
    pub authority: Signer<'info>,
    pub from: UncheckedAccount<'info>,
    pub to: UncheckedAccount<'info>,
    pub token_program: UncheckedAccount<'info>,  // ❌ VULNERABLE
}

pub fn vulnerable_transfer(ctx: Context<Transfer>, amount: u64) -> Result<()> {
    // ISSUE: No verification of token_program ID
    let cpi_ctx = CpiContext::new(
        ctx.accounts.token_program.to_account_info(),
        token_instruction::Transfer {
            from: ctx.accounts.from.to_account_info(),
            to: ctx.accounts.to.to_account_info(),
            authority: ctx.accounts.authority.to_account_info(),
        },
    );
    
    token_instruction::transfer(&cpi_ctx, amount)?;
    Ok(())
}
```

**CPI Sentinel Output:**                                                         🔴 CRITICAL: Missing Program ID Verification in CPI

Location: Line 18

Risk: Attacker can substitute malicious program

Fix: require_eq!(ctx.accounts.token_program.key(), spl_token::ID);               ## Example 1: Confused Deputy (Fixed)

```rust
pub fn correct_transfer(ctx: Context<Transfer>, amount: u64) -> Result<()> {
    // ✅ CORRECT: Verify program ID
    require_eq!(
        ctx.accounts.token_program.key(),
        spl_token::ID,
        ErrorCode::InvalidTokenProgram
    );

    let cpi_ctx = CpiContext::new(
        ctx.accounts.token_program.to_account_info(),
        token_instruction::Transfer { ... },
    );
    
    token_instruction::transfer(&cpi_ctx, amount)?;
    Ok(())
}
```

## Example 2: State Staleness

**Vulnerable:**
```rust
pub fn vulnerable_update(ctx: Context<UpdateVault>, amount: u64) -> Result<()> {
    ctx.accounts.vault.amount = amount;
    
    invoke_cpi(&other_program)?;  // Other program modifies vault
    
    // ❌ vault.amount is STALE
    if ctx.accounts.vault.amount > 500 {
        // Wrong logic!
    }
}
```

**Fixed:**
```rust
pub fn correct_update(ctx: Context<UpdateVault>, amount: u64) -> Result<()> {
    ctx.accounts.vault.amount = amount;
    
    invoke_cpi(&other_program)?;
    
    // ✅ Reload from storage
    ctx.accounts.vault.reload()?;
    if ctx.accounts.vault.amount > 500 {
        // Correct logic!
    }
}
```

## Example 3: Account Validation

**Vulnerable:**
```rust
pub struct Payment<'info> {
    pub token_account: Account<'info, TokenAccount>,  // ❌ Any mint?
}

pub fn transfer_with_wrong_token(ctx: Context<Payment>, amount: u64) -> Result<()> {
    // Attacker passes scam token account
    transfer_tokens(&ctx.accounts.token_account, amount)?;
}
```

**Fixed:**
```rust
pub struct Payment<'info> {
    #[account(mint::decimals = 6)]
    pub usdc_mint: InterfaceAccount<'info, Mint>,
    
    #[account(associated_token::mint = usdc_mint)]  // ✅ Must be USDC
    pub token_account: InterfaceAccount<'info, TokenInterface>,
}

pub fn transfer_with_validation(ctx: Context<Payment>, amount: u64) -> Result<()> {
    // Now guaranteed to be USDC
    transfer_tokens(&ctx.accounts.token_account, amount)?;
}
```

## Running CPI Sentinel on These Examples

```bash
# Save vulnerable code to file
cat > vulnerable.rs << 'EOF'
// (paste vulnerable example above)
