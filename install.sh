#!/bin/bash

# CPI Sentinel Installer Script
# Installs CPI Sentinel into Solana AI Kit

set -e

echo "=================================="
echo "  CPI Sentinel Installer"
echo "=================================="
echo ""

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    echo "❌ Error: package.json not found"
    echo "Please run this script from the solana-cpi-sentinel directory"
    exit 1
fi

echo "📦 Installing dependencies..."
npm install

echo "🏗️  Building project..."
npm run build

echo "✅ Installation complete!"
echo ""
echo "Next steps:"
echo "  1. Analyze a file: npm run cli -- analyze --file ./program.rs"
echo "  2. Analyze from GitHub: npm run cli -- analyze --github owner/repo --github-path src/lib.rs"
echo "  3. Analyze a snippet: npm run cli -- analyze --snippet 'use anchor_lang::*;'"
echo ""
echo "For more info: npm run cli -- --help"
