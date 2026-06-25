# Token-2022 Transfer Hook Vulnerabilities

## The Problem

Transfer hooks receive extra accounts that aren't validated. Attackers inject malicious accounts to bypass transfer logic.

**Pattern:** ExtraAccountMetaList injection

## How It Happens

```rust
// ❌ VULNERABLE
pub fn transfer_hook(ctx: Context<TransferHook>) -> Result<()> {
    // What's in remaining_accounts? Verified?
    if let Some(whitelist) = &ctx.remaining_accounts.first() {
        // Using completely unvalidated account
        if is_whitelisted(whitelist) { ... }
    }
}
```

Extra accounts aren't validated before use.

## What Happens

1. Transfer hook receives ExtraAccountMetaList
2. Hook uses these accounts without validation
3. Attacker provides fake whitelist PDA
4. Hook bypasses transfer restrictions
5. Unauthorized transfers succeed

## How CPI Sentinel Detects This

- Flags unvalidated ExtraAccountMetaList
- Identifies missing PDA verification
- Detects account injection vectors
- Checks for infinite recursion

## The Fix

```rust
// ✅ CORRECT
let expected_whitelist_pda = Pubkey::find_program_address(
    &[b"whitelist", owner.key.as_ref()],
    program_id
).0;

require_eq!(
    whitelist_account.key(),
    expected_whitelist_pda,
    ErrorCode::InvalidWhitelist
);
```

## Real Examples

- **Token-2022 Extensions:** Unvalidated hook accounts
- **Custom Transfer Hooks:** Missing PDA verification
- **DeFi Integration:** Account injection in transfer flow

## Prevention Checklist

- [ ] Validate all ExtraAccountMetaList accounts
- [ ] Verify PDA derivation seeds
- [ ] Check account ownership and type
- [ ] Prevent infinite recursion in hooks
