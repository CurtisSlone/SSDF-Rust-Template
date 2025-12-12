# Contribution Guidelines with Security Requirements

# Implements: PO.1.2, PW.1.3

Thank you for your interest in contributing! This project follows NIST SP 800-218 Secure Software Development Framework (SSDF) requirements.

## Security-First Development

This project prioritizes security in all contributions. Please review our security requirements before contributing.

## Getting Started

### Prerequisites

- Rust stable toolchain
- Docker (for development container)
- Git with commit signing configured

### Development Environment Setup

1. Clone the repository
2. Open in VS Code with Dev Containers extension
3. Container will automatically install all security tools
4. Run `./scripts/setup-dev-environment.sh`

## Security Requirements

### Code Security Standards (PW.1.1)

All contributions must meet these security requirements:

- **No `unsafe` code** without security team review and documentation
- **Input validation** for all external inputs
- **Error handling** that doesn't leak sensitive information
- **No hardcoded secrets** or credentials
- **Memory safety** - leverage Rust's safety features

### Security Testing (PW.2.1)

- All security-related code changes require security tests
- Property-based tests for input validation
- Fuzzing tests for parsers and external interfaces
- Security integration tests for API endpoints

### Code Review Process (PW.1.3)

#### Required Reviews

- **Standard changes**: Minimum 1 peer review
- **Security-sensitive changes**: Security team review required
- **Authentication/Authorization**: Minimum 2 reviews including security team
- **Cryptographic code**: Security architect approval required

#### Security Review Checklist

All pull requests must complete this checklist:

**Input Validation & Data Handling**

- [ ] All user inputs validated at entry points
- [ ] No SQL injection vulnerabilities (use parameterized queries)
- [ ] No command injection (avoid shell execution with user input)
- [ ] Path traversal prevention (validate file paths)
- [ ] Data size limits enforced

**Authentication & Authorization**

- [ ] Authentication required for protected operations
- [ ] Authorization checked at appropriate granularity
- [ ] Session management follows security standards
- [ ] No privilege escalation vulnerabilities

**Error Handling & Logging**

- [ ] Errors don't expose sensitive information
- [ ] Security events logged appropriately
- [ ] No sensitive data in logs
- [ ] Proper error handling for all code paths

**Cryptography & Data Protection**

- [ ] Strong cryptographic algorithms used
- [ ] Proper key management practices
- [ ] Sensitive data encrypted at rest
- [ ] Secure communication protocols

**Dependencies & Supply Chain**

- [ ] New dependencies approved and scanned
- [ ] No known vulnerabilities in dependencies
- [ ] License compatibility verified
- [ ] SBOM updated if dependencies change

### Commit Requirements (PS.1.1)

- **Signed commits required** for all contributions
- **Descriptive commit messages** with security implications noted
- **Atomic commits** - one logical change per commit
- **No merge commits** - use rebase workflow

Example commit message:

```
feat: add input validation for user profile updates

- Prevents XSS through profile field validation
- Adds length limits to prevent DoS
- Implements OWASP validation patterns

Addresses: Security requirement PW.1.1
Tests: Added property-based validation tests
```

## Branch Protection & Workflow

### Branch Strategy

- `main` - Production ready code, protected branch
- `develop` - Integration branch for features
- `security/*` - Security fixes and improvements
- `feature/*` - New functionality development

### Pull Request Process

1. **Create feature branch** from `develop`
2. **Implement changes** following security standards
3. **Run security tests** locally: `./scripts/security-test.sh`
4. **Create pull request** with completed security checklist
5. **Address review feedback** including security concerns
6. **Squash and merge** after approval

### Required Status Checks

All PRs must pass:

- ✅ Security pipeline (SAST, dependency scan)
- ✅ All security tests
- ✅ Code quality checks (clippy, fmt)
- ✅ Security team approval (for security-sensitive changes)

## Security Vulnerability Reporting

**Do NOT report security vulnerabilities through GitHub issues.**

- **Email**: security@[organization].gov
- **Process**: See SECURITY.md for full disclosure process
- **Response**: We respond to security reports within 48 hours

## Compliance Requirements

This project maintains compliance with:

- NIST SP 800-218 Secure Software Development Framework
- [Additional compliance frameworks as applicable]

### Documentation Updates

Changes that affect compliance require:

- [ ] Threat model updates (if architecture changes)
- [ ] Security documentation updates
- [ ] Compliance mapping updates
- [ ] Risk assessment updates (for significant changes)

## Development Workflow

### Daily Development

```bash
# Start development
./scripts/setup-dev-environment.sh

# Before committing
cargo fmt
cargo clippy -- -D warnings
cargo test
cargo audit

# Commit with security context
git commit -S -m "Your secure commit message"
```

### Security Testing

```bash
# Run full security test suite
./scripts/security-test.sh

# Run specific security tests
cargo test security_
cargo fuzz run target_name -- -max_total_time=60

# Generate security reports
./scripts/generate-security-report.sh
```

### Before Submitting PR

- [ ] All security tests pass
- [ ] No new security warnings
- [ ] Dependencies scanned and clean
- [ ] Security checklist completed
- [ ] Documentation updated if needed

## Recognition

We recognize contributors who enhance our security posture:

- Security vulnerability reporters (with permission)
- Security improvement contributors
- Security documentation contributors
- Security testing contributors

## Questions?

- **General questions**: Create a GitHub discussion
- **Security questions**: <security@scanset.io>
- **Process questions**: Check docs/development/ directory

## License

By contributing, you agree that your contributions will be licensed under the project's license terms.

---

**Remember**: Security is everyone's responsibility. Every contribution should consider security implications and follow our security-first development approach.
