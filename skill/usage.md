# Usage Guide

## CLI Usage

### Analyze a Local File

```bash
npm run cli -- analyze --file ./programs/myprogram/src/lib.rs
```

### Analyze from GitHub

```bash
npm run cli -- analyze --github coral-xyz/anchor --github-path examples/basic_0/src/lib.rs
```

### Analyze a Code Snippet

```bash
npm run cli -- analyze --snippet 'use anchor_lang::prelude::*;'
```

### Save Report

```bash
npm run cli -- analyze --file ./program.rs --output markdown --report report.md
```

## Output Formats

### Interactive (Default)
Colorized terminal output with actionable recommendations.

```bash
npm run cli -- analyze --file ./program.rs --output interactive
```

### Markdown
Detailed reports suitable for documentation and sharing.

```bash
npm run cli -- analyze --file ./program.rs --output markdown
```

### JSON
Machine-readable format for CI/CD integration.

```bash
npm run cli -- analyze --file ./program.rs --output json
```

## Risk Scoring

Results include a risk score (0-100):

- **80-100**: 🔴 CRITICAL - Do not deploy
- **60-79**: 🟠 HIGH - Requires fixes
- **40-59**: 🟡 MEDIUM - Review recommended
- **20-39**: 🟢 LOW - Minor issues
- **0-19**: ✅ MINIMAL - Safe

## As a Library

```typescript
import { CPISentinel } from './dist/index.js';

const sentinel = new CPISentinel();
const result = await sentinel.analyze(rustCode, 'program.rs');

console.log(`Risk Score: ${result.riskScore}/100`);
console.log(`Vulnerabilities: ${result.summary.total}`);

const recommendations = sentinel.getRecommendations(result);
recommendations.forEach(rec => console.log(rec));
```

## Integration with CI/CD

```bash
# In your build script
npm run cli -- analyze --file ./src/lib.rs --output json > analysis.json

# Fail if risk score too high
if [ $(jq .riskScore analysis.json) -gt 75 ]; then
    echo "Critical vulnerabilities detected!"
    exit 1
fi
```
