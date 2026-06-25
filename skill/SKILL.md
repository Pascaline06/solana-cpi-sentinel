# CPI Sentinel Skill

**AI-Powered CPI Composability Risk Analyzer for Solana**

Detects critical vulnerabilities in cross-program invocation (CPI) patterns before deployment.

## Quick Start

```bash
npm install
npm run build
npm run cli -- analyze --file ./program.rs
```

## Vulnerability Detectors

This skill detects 5 classes of CPI vulnerabilities:

1. **[Confused Deputy Attacks](./confused-deputy.md)** - Missing program ID verification ($320M Wormhole)
2. **[Account State Staleness](./state-staleness.md)** - Using stale data after CPI ($52M Cashio)
3. **[Missing Account Validation](./account-validation.md)** - Wrong owner/type/mint
4. **[Privilege Leaks](./privilege-leak.md)** - Unsafe signer/writable forwarding
5. **[Token-2022 Hooks](./token-hooks.md)** - Unvalidated account injection

## Problem

Solana has lost **$2B+** to CPI vulnerabilities. Every composable protocol is vulnerable. **There is zero AI solution in the Solana AI Kit for this.**

## Solution

CPI Sentinel automatically detects these patterns:
- Production-grade analyzer
- 3 output formats (JSON, Markdown, Interactive)
- 3 input methods (File, GitHub, Snippet)
- Risk scoring (0-100)

## Usage

- **[Installation & Setup](./setup.md)**
- **[CLI Usage](./usage.md)**
- **[Real Examples](./examples.md)**
- **[API Reference](./api.md)**

## Architecture                                                                  Core Analyzer (5 detectors)

↓

Risk Scorer

↓

Formatters (JSON/Markdown/Interactive)

↓

Output

## For Solana AI Kit Integration

This skill is designed to integrate into the Solana AI Kit as a composable security module:

- Progressive loading via focused .md files
- Clear entry point routing
- Production-ready implementation
- MIT licensed

See [README](../README.md) for full details.
