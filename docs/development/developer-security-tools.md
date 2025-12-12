# NIST SP 800-218 Developer Security Tools Guide

**Version:** 1.0
**NIST 800-218 Implementation:** PO.1.3, PO.3.1, PW.2.1, PW.5.2
**Last Updated:** 2025-08-07

---

## Overview

This guide covers all security tools included in the NIST SP 800-218 compliant development environment. Each tool serves specific security requirements and helps maintain continuous compliance throughout the development lifecycle.

## Table of Contents

1. [Environment Setup](#environment-setup)
2. [Rust Security Tools](#rust-security-tools)
3. [Static Analysis Tools](#static-analysis-tools)
4. [Dynamic Analysis Tools](#dynamic-analysis-tools)
5. [Fuzzing Tools](#fuzzing-tools)
6. [Dependency Management Tools](#dependency-management-tools)
7. [Development Environment Security](#development-environment-security)
8. [SBOM Generation Tools](#sbom-generation-tools)
9. [CI/CD Integration](#cicd-integration)
10. [Troubleshooting](#troubleshooting)

---

## Environment Setup

### Prerequisites

Ensure you have the development container running:

```bash
# Open in VS Code with Dev Containers extension
code .
# VS Code will prompt to "Reopen in Container"

# Or manually rebuild container
Ctrl+Shift+P → "Dev Containers: Rebuild Container"
```

### Verify Installation

Run this command to verify all security tools are installed:

```bash
./scripts/verify-security-tools.sh
```

Expected output:

```
✅ Rust toolchain: 1.70.0
✅ cargo-audit: 0.18.0
✅ cargo-deny: 0.14.0
✅ cargo-geiger: 0.11.0
✅ semgrep: 1.45.0
✅ OWASP ZAP: 2.14.0
✅ cargo-sbom: 0.9.0
✅ All security tools ready!
```

---

## Rust Security Tools

### cargo-audit - Vulnerability Scanner

**Purpose:** Scans Rust dependencies for known security vulnerabilities
**NIST 800-218:** PS.3.2 (Monitor dependencies for vulnerabilities)

#### Installation

```bash
cargo install cargo-audit
```

#### Basic Usage

```bash
# Scan for vulnerabilities
cargo audit

# Scan and fail on warnings
cargo audit --deny warnings

# Output as JSON for automation
cargo audit --json > audit-results.json

# Ignore specific advisories (use sparingly)
cargo audit --ignore RUSTSEC-2023-0001
```

#### Configuration

Create `.cargo/audit.toml`:

```toml
[advisories]
ignore = [
    # Add specific advisories to ignore (with justification)
    # "RUSTSEC-YYYY-NNNN",  # Reason: Not applicable to our use case
]

[output]
deny = ["unmaintained", "unsound", "yanked"]
```

#### Integration

```bash
# Pre-commit hook
echo "Running cargo audit..."
cargo audit --deny warnings

# CI/CD pipeline
cargo audit --json --output audit-results.json
```

#### Common Issues

- **False Positives:** Review advisory details, add to ignore list with justification
- **Network Issues:** Use `cargo audit --offline` with cached database
- **Version Conflicts:** Update dependencies with `cargo update`

---

### cargo-deny - License and Security Policy Enforcement

**Purpose:** Enforces licensing, security, and dependency policies
**NIST 800-218:** PS.3.1 (Specify and verify dependency requirements)

#### Installation

```bash
cargo install cargo-deny
```

#### Basic Usage

```bash
# Check all policies
cargo deny check

# Check specific policy areas
cargo deny check advisories   # Security vulnerabilities
cargo deny check licenses     # License compliance
cargo deny check bans         # Banned dependencies
cargo deny check sources      # Source repository verification
```

#### Configuration

The `deny.toml` file controls all policies:

```toml
[advisories]
# Vulnerability handling
vulnerability = "deny"
unmaintained = "warn"
yanked = "deny"
notice = "warn"
ignore = [
    # Add specific CVEs to ignore with business justification
]

[licenses]
# Approved licenses only
unlicensed = "deny"
allow = [
    "MIT",
    "Apache-2.0",
    "BSD-3-Clause",
    "ISC",
    "Unicode-DFS-2016",
]
deny = [
    "GPL-2.0",
    "GPL-3.0",
    "AGPL-1.0",
    "AGPL-3.0",
    "LGPL-2.0",
    "LGPL-2.1",
    "LGPL-3.0",
]

[bans]
# Prevent problematic dependencies
multiple-versions = "warn"
wildcards = "deny"
deny = [
    # Add specific crates to ban
    # { name = "openssl", reason = "Use rustls instead" },
]

[sources]
# Repository verification
unknown-registry = "warn"
unknown-git = "warn"
```

#### Advanced Usage

```bash
# Generate license report
cargo deny list --tsv licenses > licenses.tsv

# Check specific manifest
cargo deny --manifest-path ./subproject/Cargo.toml check

# Explain policy decisions
cargo deny check --show-stats
```

---

### cargo-geiger - Unsafe Code Detection

**Purpose:** Detects and reports usage of unsafe code
**NIST 800-218:** PW.1.1 (Follow secure coding practices)

#### Installation

```bash
cargo install cargo-geiger
```

#### Basic Usage

```bash
# Scan for unsafe code usage
cargo geiger

# Forbid unsafe code entirely
cargo geiger --forbid-only

# Output as JSON
cargo geiger --output-format Json > geiger-report.json

# Check specific package
cargo geiger --package my-crate
```

#### Interpreting Output

```
Metric output format: x/y
    x = unsafe code used by the build
    y = total unsafe code found in the crate

🔒  = No `unsafe` usage found, declares #![forbid(unsafe_code)]
❓  = No `unsafe` usage found, missing #![forbid(unsafe_code)]
☢️  = `unsafe` usage found
```

#### Security Policy

```rust
// Add to your crate root (lib.rs or main.rs)
#![deny(unsafe_code)]

// For exceptions (rare, requires security review)
#[allow(unsafe_code)]
mod performance_critical {
    /// SAFETY: Detailed safety analysis here
    /// Reviewed by: Security Team
    /// Date: 2025-08-07
    unsafe fn optimized_function() {
        // Implementation with safety comments
    }
}
```

#### CI/CD Integration

```bash
# Fail build if unsafe code found without review
cargo geiger --forbid-only --output-format Json | jq -e '.packages[].unsafeInfo.used == false'
```

---

### cargo-outdated - Dependency Update Monitor

**Purpose:** Identifies outdated dependencies
**NIST 800-218:** PO.3.2 (Update toolchains regularly)

#### Installation

```bash
cargo install cargo-outdated
```

#### Basic Usage

```bash
# Check for outdated dependencies
cargo outdated

# Show only root dependencies
cargo outdated --root-deps-only

# Exit with error code if outdated dependencies found
cargo outdated --exit-code 1

# Check specific workspace member
cargo outdated --manifest-path ./subcrate/Cargo.toml
```

#### Output Interpretation

```
Name        Project  Compat   Latest   Kind    Platform
----        -------  ------   ------   ----    --------
serde       1.0.136  1.0.136  1.0.151  Normal  ---
```

- **Project:** Currently used version
- **Compat:** Latest compatible version
- **Latest:** Newest available version

#### Update Strategy

```bash
# 1. Check what's outdated
cargo outdated --root-deps-only

# 2. Update compatible versions
cargo update

# 3. Test thoroughly
cargo test --all-features

# 4. Update incompatible versions manually in Cargo.toml
# 5. Run security audit after updates
cargo audit
```

---

## Static Analysis Tools

### Clippy - Rust Linter with Security Focus

**Purpose:** Advanced linting with security-focused checks
**NIST 800-218:** PW.1.3 (Review software for vulnerabilities)

#### Installation

```bash
rustup component add clippy
```

#### Basic Usage

```bash
# Run with default lints
cargo clippy

# Run with security-focused lints (recommended)
cargo clippy -- -D warnings \
    -D clippy::expect_used \
    -D clippy::unwrap_used \
    -D clippy::panic \
    -D clippy::integer_arithmetic \
    -D clippy::indexing_slicing

# Check all targets and features
cargo clippy --all-targets --all-features

# Output in different formats
cargo clippy --message-format json
```

#### Security Configuration

Create `clippy.toml`:

```toml
# Security-focused clippy configuration
avoid-breaking-exported-api = false
msrv = "1.70"

# Security lints (also add to Cargo.toml [lints.clippy] section)
expect-used = "deny"
unwrap-used = "deny"
panic = "deny"
integer-arithmetic = "warn"
indexing-slicing = "warn"
```

#### Key Security Lints

| Lint | Purpose | Severity |
|------|---------|----------|
| `expect_used` | Prevents `.expect()` calls | Deny |
| `unwrap_used` | Prevents `.unwrap()` calls | Deny |
| `panic` | Prevents `panic!` macro | Deny |
| `integer_arithmetic` | Catches overflow risks | Warn |
| `indexing_slicing` | Prevents bounds errors | Warn |
| `shadow_unrelated` | Prevents variable shadowing | Warn |

#### Allowing Lints (Use Sparingly)

```rust
// Disable lint for specific item with justification
#[allow(clippy::unwrap_used)] // JUSTIFICATION: Input guaranteed to be valid
fn process_validated_input(input: &str) -> String {
    input.parse().unwrap() // Safe due to prior validation
}
```

---

### Semgrep - Security Pattern Detection

**Purpose:** Detects security anti-patterns and vulnerabilities
**NIST 800-218:** PW.5.2 (Use application security testing tools)

#### Installation

```bash
pip install semgrep
```

#### Basic Usage

```bash
# Run with default security rules
semgrep --config=auto src/

# Run specific rulesets
semgrep --config=p/security-audit src/
semgrep --config=p/rust src/

# Output formats
semgrep --config=auto --json --output=results.json src/
semgrep --config=auto --sarif --output=results.sarif src/
```

#### Custom Rules Configuration

Create `.semgrep/rules.yml`:

```yaml
rules:
  - id: hardcoded-secret
    pattern-regex: |
      (password|secret|key|token)\s*=\s*"[^"]+"
    message: "Possible hardcoded secret detected"
    languages: [rust]
    severity: ERROR

  - id: unsafe-deserialization
    pattern: |
      serde_json::from_str($INPUT)
    message: "Unsafe deserialization without validation"
    languages: [rust]
    severity: WARNING

  - id: command-injection
    patterns:
      - pattern: std::process::Command::new($CMD)
      - pattern-not: std::process::Command::new("...")
    message: "Potential command injection - validate input"
    languages: [rust]
    severity: ERROR
```

#### Ignoring Findings

```rust
// nosemgrep: rule-id
let password = "hardcoded-for-test"; // Test fixture only
```

#### CI/CD Integration

```bash
# Exit with error on findings
semgrep --config=auto --error src/

# Generate reports for security dashboard
semgrep --config=auto --json --output=semgrep-results.json src/
```

---

## Dynamic Analysis Tools

### OWASP ZAP - Web Application Security Scanner

**Purpose:** Automated web application security testing
**NIST 800-218:** PW.5.2 (Use application security testing tools)

#### Installation

```bash
# Already installed in dev container
zap.sh -version
```

#### Basic Usage

```bash
# Quick baseline scan
zap.sh -quickurl https://localhost:8443 -quickout zap-report.html

# Full scan with spider
zap.sh -cmd \
    -quickurl https://localhost:8443 \
    -quickout zap-baseline.json \
    -quickformat json

# Daemon mode for integration
zap.sh -daemon -host 0.0.0.0 -port 8080 &
ZAP_PID=$!
# ... run tests ...
kill $ZAP_PID
```

#### Configuration

Create `.zap/rules.tsv`:

```tsv
10011 IGNORE # Cookie Without Secure Flag (handled by TLS termination)
10021 IGNORE # X-Content-Type-Options (handled by middleware)
40012 WARN # Cross Site Scripting (reflected)
40014 WARN # Cross Site Scripting (persistent)
```

Create `.zap/context.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
    <context>
        <name>ScanSet API</name>
        <desc>API security testing context</desc>
        <inscope>true</inscope>
        <incregexes>https://localhost:8443/api/.*</incregexes>
        <excregexes>https://localhost:8443/health</excregexes>
    </context>
</configuration>
```

#### Integration Testing

```bash
#!/bin/bash
# Start application in test mode
./target/debug/myapp --config test.toml &
APP_PID=$!

# Wait for startup
sleep 5

# Run ZAP scan
zap.sh -quickurl https://localhost:8443 \
    -quickout zap-results.json \
    -quickformat json

# Stop application
kill $APP_PID

# Parse results
python scripts/parse-zap-results.py zap-results.json
```

---

## Comprehensive Security Testing Scripts

The template includes several pre-built security testing scripts that implement NIST 800-218 requirements.

### security-test.sh - Main Security Testing Suite

**Purpose:** Complete SAST and dependency security testing
**NIST 800-218:** PW.2.1, PW.5.2, PS.3.1, PS.3.2

```bash
# Run complete security testing suite
./scripts/security-test.sh
```

**What it does:**

1. **Dependency vulnerability scan** (cargo audit)
2. **License compliance check** (cargo deny)
3. **Unsafe code detection** (cargo geiger --forbid-only)
4. **Security-focused linting** (clippy with security flags)
5. **Static analysis** (semgrep if available)
6. **Code formatting validation** (cargo fmt --check)
7. **Security-hardened build** (with RUSTFLAGS="-D warnings")
8. **SBOM generation** (Software Bill of Materials)

**Expected Output:**

```
🔒 Running NIST SP 800-218 Security Tests...
🔍 Scanning for dependency vulnerabilities...
✅ No vulnerabilities found
📋 Checking license compliance...
✅ All licenses approved
⚠️ Detecting unsafe code usage...
✅ No unsafe code detected
🔧 Running security lints...
✅ All security lints passed
📦 Generating Software Bill of Materials...
✅ SBOM generated at target/sbom.json
✅ Security testing complete!
```

### Built-in Comprehensive Security Suite

The dev container also includes the enhanced `security-test-all` script:

```bash
# Run the enhanced security suite (from container)
security-test-all
```

This provides additional features like Semgrep integration and detailed reporting.

### nist-compliance-check.sh - Compliance Verification

**Purpose:** Verify NIST SP 800-218 implementation completeness
**NIST 800-218:** All practices verification

```bash
# Check compliance status
./scripts/nist-compliance-check.sh
```

This script validates that all required NIST practices are properly implemented.

### vulnerability-scan.sh - Dedicated Vulnerability Scanning

**Purpose:** Focused vulnerability identification and assessment
**NIST 800-218:** RV.1.1, RV.2.1

```bash
# Run vulnerability scanning
./scripts/vulnerability-scan.sh
```

### create-release.sh - Secure Release Process

**Purpose:** Create secure, compliant releases with full provenance
**NIST 800-218:** PS.2, PS.3

```bash
# Create secure release
./scripts/create-release.sh
```

This script will generate releases with:

- Signed binaries
- Software Bill of Materials (SBOM)
- Integrity checksums
- Build provenance information

---

## Fuzzing Tools

### cargo-fuzz - Automated Input Testing

**Purpose:** Discovers vulnerabilities through automated input generation
**NIST 800-218:** PW.2.1 (Test software to identify vulnerabilities)

#### Installation

```bash
cargo install cargo-fuzz
rustup install nightly  # Required for fuzzing
```

#### Setup

```bash
# Initialize fuzzing in your project
cargo fuzz init

# This creates:
# fuzz/
# ├── Cargo.toml
# └── fuzz_targets/
#     └── fuzz_target_1.rs
```

#### Creating Fuzz Targets

```rust
// fuzz/fuzz_targets/config_parser.rs
#![no_main]
use libfuzzer_sys::fuzz_target;
use myapp::config::parse_config;

fuzz_target!(|data: &[u8]| {
    if let Ok(config_str) = std::str::from_utf8(data) {
        // Parser should never panic on any input
        let _ = parse_config(config_str);
    }
});
```

```rust
// fuzz/fuzz_targets/api_handler.rs
#![no_main]
use libfuzzer_sys::fuzz_target;
use myapp::api::handle_request;

fuzz_target!(|data: &[u8]| {
    if let Ok(json_str) = std::str::from_utf8(data) {
        // API handler should handle malformed JSON gracefully
        let _ = handle_request(json_str);
    }
});
```

#### Running Fuzz Tests

```bash
# List available targets
cargo fuzz list

# Run specific target
cargo +nightly fuzz run config_parser

# Run for specific time
cargo +nightly fuzz run config_parser -- -max_total_time=300  # 5 minutes

# Run with specific number of iterations
cargo +nightly fuzz run config_parser -- -runs=10000
```

#### Analyzing Results

```bash
# View coverage information
cargo +nightly fuzz coverage config_parser

# Minimize crashing inputs
cargo +nightly fuzz tmin config_parser crash-file

# View crash details
cargo +nightly fuzz run config_parser fuzz/artifacts/config_parser/crash-file
```

#### CI/CD Integration

```bash
# Short fuzzing run for CI
timeout 300 cargo +nightly fuzz run config_parser || true
timeout 300 cargo +nightly fuzz run api_handler || true

# Check if any crashes were found
if [ -d "fuzz/artifacts" ] && [ "$(ls -A fuzz/artifacts)" ]; then
    echo "Fuzzing found crashes!"
    ls -la fuzz/artifacts/
    exit 1
fi
```

---

## Dependency Management Tools

### Comprehensive Dependency Security

#### Cargo.lock Management

```bash
# Verify dependency integrity
cargo verify-project

# Update dependencies to latest compatible versions
cargo update

# Update specific dependency
cargo update -p serde

# Generate dependency tree
cargo tree
```

#### Security-Focused Dependency Selection

**Evaluation Criteria:**

1. **Maintenance Status** - Active development, recent commits
2. **Security Track Record** - No recent critical CVEs
3. **Code Quality** - Good test coverage, documentation
4. **Community Trust** - Wide adoption, known maintainers

```bash
# Research dependency before adding
cargo search serde
cargo info serde
```

#### Vendoring for Air-Gap Deployments

```bash
# Create vendor directory with all dependencies
cargo vendor vendor/

# Configure Cargo to use vendored dependencies
cat >> .cargo/config.toml << 'EOF'
[source.crates-io]
replace-with = "vendored-sources"

[source.vendored-sources]
directory = "vendor"
EOF

# Verify vendored build works
cargo build --offline
```

---

## Development Environment Security

### Container Security Best Practices

Since this is a development-only environment, we focus on secure development practices rather than production container scanning.

#### Docker Security Best Practices

```dockerfile
# Security-hardened Dockerfile example
FROM rust:1.70-slim as builder

# Create non-root user
RUN adduser --disabled-password --gecos '' --uid 1000 builder
USER builder

# Build application
WORKDIR /app
COPY --chown=builder:builder . .
RUN cargo build --release

# Runtime image
FROM debian:bookworm-slim

# Install security updates only
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Create runtime user
RUN adduser --disabled-password --gecos '' --uid 1000 appuser

# Copy application
COPY --from=builder /app/target/release/myapp /usr/local/bin/
COPY --chown=appuser:appuser config/ /etc/myapp/

# Switch to non-root user
USER appuser
EXPOSE 8080

# Security labels
LABEL security.scan.required="true"
LABEL security.non-root="true"

ENTRYPOINT ["/usr/local/bin/myapp"]
```

---

## SBOM Generation Tools

### cargo-sbom - Software Bill of Materials

**Purpose:** Generate comprehensive software inventory
**NIST 800-218:** PS.3.1 (Specify and verify dependency requirements)

#### Installation

```bash
cargo install cargo-sbom
```

#### Basic Usage

```bash
# Generate SPDX format SBOM
cargo sbom --output-format spdx-json > myapp-sbom.spdx.json

# Generate CycloneDX format
cargo sbom --output-format cyclone-dx-json > myapp-sbom.cyclone.json

# Include development dependencies
cargo sbom --output-format spdx-json --include-dev > full-sbom.json
```

#### SBOM Validation

```bash
# Validate SPDX SBOM
python -c "import json; json.load(open('myapp-sbom.spdx.json'))"

# Analyze SBOM for security insights
grype sbom:myapp-sbom.spdx.json
```

#### Integration with Release Process

```bash
#!/bin/bash
# scripts/create-release.sh

VERSION=$(git describe --tags)

echo "Creating release $VERSION with SBOM..."

# Build release
cargo build --release

# Generate SBOM
cargo sbom --output-format spdx-json > myapp-$VERSION.sbom.json

# Create checksums
sha256sum target/release/myapp > myapp-$VERSION.sha256
sha256sum myapp-$VERSION.sbom.json >> myapp-$VERSION.sha256

# Sign checksums (requires GPG setup)
gpg --detach-sign --armor myapp-$VERSION.sha256

echo "Release artifacts created:"
ls -la myapp-$VERSION.*
```

---

## CI/CD Integration

### GitHub Actions Security Pipeline

The security tools integrate seamlessly with CI/CD:

```yaml
# .github/workflows/security-pipeline.yml (excerpt)
jobs:
  security-audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rust
        uses: dtolnay/rust-toolchain@stable
        with:
          components: clippy

      - name: Install Security Tools
        run: |
          cargo install cargo-audit
          cargo install cargo-deny
          pip install semgrep

      - name: Dependency Audit
        run: cargo audit --deny warnings

      - name: License Check
        run: cargo deny check

      - name: Security Lints
        run: |
          cargo clippy --all-targets -- \
            -D warnings \
            -D clippy::expect_used \
            -D clippy::unwrap_used

      - name: Static Analysis
        run: semgrep --config=auto --error src/
```

### Pre-commit Security Validation

The template automatically installs git hooks that enforce security checks before commits:

```bash
# Pre-commit hook runs automatically on git commit
git commit -m "feat: add new feature"

# Runs the following security checks:
# 1. Code formatting (cargo fmt --check)
# 2. Security lints (cargo clippy with security flags)
# 3. Dependency audit (cargo audit)
# 4. License compliance (cargo deny check licenses)
```

If any security check fails, the commit is blocked:

```
❌ Security lints failed
   Fix issues and try again
```

#### Manual Pre-commit Validation

```bash
# Test what the pre-commit hook will do
./scripts/security-test.sh

# Or run individual checks
cargo fmt --check
cargo clippy --all-targets -- -D warnings -D clippy::expect_used
cargo audit
```

---

## Troubleshooting

### Common Issues and Solutions

#### Tool Installation Problems

**Issue:** `cargo install` fails with compilation errors

```bash
# Solution: Update Rust toolchain
rustup update stable
rustup default stable
```

**Issue:** `semgrep` installation fails

```bash
# Solution: Use specific Python version
python3.9 -m pip install semgrep
# Or use container version
docker run --rm -v "${PWD}:/src" returntocorp/semgrep --config=auto /src
```

#### Configuration Issues

**Issue:** Clippy lints too strict, blocking development

```toml
# Temporary solution: Reduce to warnings in Cargo.toml
[lints.clippy]
expect_used = "warn"  # Instead of "deny"
unwrap_used = "warn"  # Instead of "deny"
```

**Issue:** Cargo deny blocking legitimate dependencies

```toml
# Solution: Add exception with justification in deny.toml
[bans]
allow = [
    { name = "openssl-sys", reason = "Required for system SSL integration" }
]
```

#### Performance Issues

**Issue:** Security pipeline takes too long

```bash
# Solution: Run checks in parallel
cargo clippy --all-targets & \
cargo audit & \
semgrep --config=auto src/ & \
wait
```

**Issue:** Container builds too slow

```dockerfile
# Solution: Use multi-stage builds and caching
FROM rust:1.70-slim as cache
RUN cargo install cargo-audit cargo-deny
# Cache tools in separate layer

FROM cache as builder
# Build application
```

#### False Positives

**Issue:** Semgrep reports false positives

```rust
// Solution: Add specific suppression
// nosemgrep: hardcoded-secret
let test_key = "not-a-real-secret-for-testing";
```

**Issue:** Cargo audit reports irrelevant vulnerabilities

```toml
# Solution: Add to audit.toml with justification
[advisories]
ignore = [
    "RUSTSEC-2023-0001",  # Not applicable: we don't use affected feature
]
```

### Getting Help

#### Tool Documentation

- **cargo-audit:** <https://github.com/RustSec/rustsec/tree/main/cargo-audit>
- **cargo-deny:** <https://embarkstudios.github.io/cargo-deny/>
- **semgrep:** <https://semgrep.dev/docs/>
- **OWASP ZAP:** <https://www.zaproxy.org/docs/>

#### Internal Support

- **Security Team:** <security@yourorg.gov>
- **DevOps Team:** <devops@yourorg.gov>
- **Internal Wiki:** <https://wiki.internal/security-tools>

#### Reporting Tool Issues

1. Check if issue is known in tool's GitHub repository
2. Provide minimal reproduction case
3. Include tool version and environment details
4. For security-related issues, contact security team first

---

## Security Tool Summary Matrix

| Tool | NIST Practice | Purpose | Frequency | Automation |
|------|---------------|---------|-----------|------------|
| cargo-audit | PS.3.2 | Vulnerability scanning | Daily | CI/CD + Pre-commit |
| cargo-deny | PS.3.1 | Policy enforcement | Every commit | CI/CD + Pre-commit |
| cargo-geiger | PW.1.1 | Unsafe code detection | Every commit | CI/CD |
| clippy | PW.1.3 | Security linting | Every commit | IDE + CI/CD |
| semgrep | PW.5.2 | Pattern detection | Every commit | CI/CD |
| OWASP ZAP | PW.5.2 | Web app scanning | Weekly | CI/CD |
| cargo-fuzz | PW.2.1 | Fuzzing | Weekly | CI/CD |
| cargo-sbom | PS.3.1 | SBOM generation | Every release | Release pipeline |

---

**Last Updated:** 2025-08-07
**Document Version:** 1.0
**Review Schedule:** Monthly
**Next Review:** 2025-09-07
