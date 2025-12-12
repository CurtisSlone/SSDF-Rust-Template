# Development Guide

## Overview

This guide provides step-by-step instructions for secure development following NIST SP 800-218 Secure Software Development Framework (SSDF) requirements.

## Quick Start

After cloning this repository, follow these steps to set up your secure development environment:

### 1. Setup Development Environment

```bash
# Run the development environment setup task
# This installs all required security tools and configures the environment
./scripts/setup-dev-environment.sh
```

### 2. Setup Git Configuration

```bash
# Configure Git for secure development with signed commits
# This sets up GPG signing and security-focused Git settings
./scripts/setup-git-configuration.sh
```

## Development Environment

### Prerequisites

- Docker and Docker Compose
- VS Code with Remote-Containers extension
- Git with GPG configured for commit signing

### Container Development

```bash
# Open in VS Code development container
code .
# VS Code will prompt to "Reopen in Container"
# This provides a fully configured secure development environment
```

### Development Tools Overview

The development environment includes these NIST 800-218 compliant security tools:

| Tool | Purpose | NIST Control |
|------|---------|--------------|
| `cargo-audit` | Vulnerability scanning | PS.3.2 |
| `cargo-deny` | License and security policy | PS.3.1 |
| `cargo-geiger` | Unsafe code detection | PW.1.1 |
| `clippy` | Security-focused linting | PW.3.2 |
| `semgrep` | Static security analysis | PW.5.2 |
| `cargo-fuzz` | Fuzzing framework | PW.2.1 |

## Secure Development Workflow

### 1. Feature Development Process

#### Create Feature Branch

```bash
git checkout -b feature/your-feature-name
```

#### Development Guidelines

- Follow secure coding standards in `docs/development/secure-coding.md`
- Write security tests alongside functionality
- Use input validation for all user inputs
- Implement proper error handling without information leakage

#### Pre-commit Validation

```bash
# Run security checks before committing
./scripts/security-test.sh
```

### 2. Security Testing Requirements

#### Automated Security Testing

```bash
# Run complete security test suite
cargo test security_

# Static analysis
cargo clippy --all-targets -- -D warnings

# Dependency vulnerability scan
cargo audit

# License compliance check
cargo deny check

# Unsafe code detection
cargo geiger
```

#### Manual Security Testing

- Review threat model for changes
- Validate input sanitization
- Test authentication and authorization
- Verify secure error handling

### 3. Code Review Process

#### Security Review Checklist

Before submitting pull requests, ensure:

- [ ] No hardcoded secrets or credentials
- [ ] Input validation implemented for all user inputs
- [ ] Error handling doesn't leak sensitive information
- [ ] Authentication/authorization properly implemented
- [ ] No unsafe code blocks without justification and review
- [ ] Security tests added for new functionality
- [ ] Documentation updated with security considerations

#### Pull Request Requirements

- Automated security tests must pass
- Security-focused code review required for sensitive changes
- Compliance verification for NIST 800-218 requirements

### 4. Build and Release Process

#### Secure Build

```bash
# Create secure release build
./scripts/create-release.sh
```

#### Release Artifacts

- Signed binary with checksum verification
- Software Bill of Materials (SBOM)
- Security scan results
- Build provenance attestation

## Security Configuration

### Cargo Security Settings

Security configurations are pre-configured in:

- `Cargo.toml` - Security-focused dependencies and build profiles
- `.cargo/config.toml` - Security-focused build flags
- `deny.toml` - Dependency security and license policies

### VS Code Security Settings

IDE security configurations in:

- `.vscode/settings.json` - Rust analyzer security settings
- `.vscode/tasks.json` - Security-focused development tasks

## Compliance Requirements

### NIST SP 800-218 Implementation

This project implements all NIST SP 800-218 practices:

- **PO (Prepare Organization)**: Secure development environment and processes
- **PS (Protect Software)**: Source code protection and vulnerability disclosure
- **PW (Produce Well-Secured Software)**: Secure coding and testing practices
- **RV (Respond to Vulnerabilities)**: Vulnerability management and response

### Evidence and Documentation

Compliance evidence maintained in:

- `docs/compliance/nist-800-218/` - Implementation documentation
- `compliance/evidence/` - Audit evidence artifacts
- `security/` - Vulnerability management records

## Common Development Tasks

### Running Security Scans

```bash
# Complete security pipeline
./scripts/security-test.sh

# Individual security tools
cargo audit                    # Vulnerability scan
cargo deny check              # License/policy check
cargo clippy -- -D warnings   # Security lints
cargo geiger                  # Unsafe code detection
semgrep --config=auto src/    # Static security analysis
```

### Adding Dependencies

```bash
# Check new dependencies for security issues
cargo audit
cargo deny check

# Verify licenses are approved
cargo license
```

### Fuzzing

```bash
# Run fuzzing tests
cargo fuzz run target_name

# View fuzzing results
cargo fuzz coverage target_name
```

### Generate SBOM

```bash
# Generate Software Bill of Materials
cargo sbom --output-format spdx-json > project.sbom.json
```

## Troubleshooting

### Common Issues

#### Development Container Won't Start

- Ensure Docker is running
- Check VS Code Remote-Containers extension is installed
- Verify `.devcontainer/devcontainer.json` configuration

#### Security Tools Not Found

- Run `./scripts/setup-dev-environment.sh` again
- Verify tools are in PATH: `which cargo-audit`
- Check container rebuild may be needed

#### Git Commit Signing Issues

- Verify GPG key configuration: `git config --list | grep signing`
- Run `./scripts/setup-git-configuration.sh` again
- Check GPG key is properly imported

#### CI/CD Pipeline Failures

- Verify all security tests pass locally first
- Check GitHub Actions logs for specific failures
- Ensure all required secrets are configured

## Documentation

### Security Documentation

- `SECURITY.md` - Vulnerability disclosure policy
- `docs/security/` - Security architecture and deployment guides
- `docs/development/` - Secure coding standards and review process

### API Documentation

- `docs/api/` - API security documentation
- Generated docs: `cargo doc --open`

## Support and Resources

### Internal Resources

- Security team: <security@scanset.io>
- Development team: <dev-team@scanset.io>
- Compliance questions: <compliance@scanset.io>

### External Resources

- [NIST SP 800-218 SSDF](https://csrc.nist.gov/publications/detail/sp/800-218/final)
- [Rust Security Guidelines](https://rust-secure-code.github.io/)
- [OWASP Secure Coding Practices](https://owasp.org/www-project-secure-coding-practices-quick-reference-guide/)

## Updates and Maintenance

This development guide is maintained alongside the project. Updates include:

- Security tool version updates
- New NIST guidance integration
- Process improvements based on lessons learned
- Tool configuration optimizations

**Last Updated**: [Current Date]
**Version**: 1.0
**Next Review**: [Date + 3 months]
