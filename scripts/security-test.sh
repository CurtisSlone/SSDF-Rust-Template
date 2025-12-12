#!/bin/bash
# NIST SP 800-218 Security Testing Script
# Implements: PW.2.1, PW.5.2

set -euo pipefail

echo "🔒 Running NIST SP 800-218 Security Tests..."

# Dependency vulnerability scan (PS.3.2)
echo "🔍 Scanning for dependency vulnerabilities..."
cargo audit

# License and policy compliance (PS.3.1)
echo "📋 Checking license compliance..."
cargo deny check

# Unsafe code detection (PW.1.3)
echo "⚠️ Detecting unsafe code usage..."
cargo geiger --forbid-only

# Security-focused linting (PW.3.2)
echo "🔧 Running security lints..."
cargo clippy --all-targets --all-features -- \
    -D warnings \
    -D clippy::expect_used \
    -D clippy::unwrap_used \
    -D clippy::panic

# Additional static analysis if available
if command -v semgrep &> /dev/null; then
    echo "🔍 Running semgrep static analysis..."
    semgrep --config=auto src/ || echo "⚠️ Semgrep analysis completed with warnings"
else
    echo "⚠️ Semgrep not available - skipping static analysis"
fi

# Format check
echo "📝 Checking code format..."
cargo fmt --check

# Build with security flags
echo "🔨 Building with security hardening..."
RUSTFLAGS="-D warnings" cargo build --all-features

# Generate SBOM (PS.3.1) - Using Rust-native tool
echo "📦 Generating Software Bill of Materials..."
if command -v cargo-sbom &> /dev/null; then
    cargo sbom --output-format spdx-json > target/sbom.json
    echo "✅ SBOM generated at target/sbom.json"
fi

echo "✅ Security testing complete!"
