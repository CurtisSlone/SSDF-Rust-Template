# NIST SP 800-218 Development Security Checklist

## Daily Security Practices

### Before Starting Work

- [ ] `cargo audit` - Check for new vulnerabilities
- [ ] `git pull` - Get latest security updates
- [ ] Verify development environment is secure

### During Development

- [ ] Use `cargo clippy` with security lints
- [ ] No `unwrap()`, `expect()`, or `panic!()` in code
- [ ] Validate all inputs at boundaries
- [ ] Use secure error handling patterns
- [ ] Document security assumptions

### Before Committing

- [ ] `./scripts/security-test.sh` - Run full security tests
- [ ] `cargo fmt` - Code formatting
- [ ] `cargo deny check` - License compliance
- [ ] No secrets in code or comments
- [ ] Security-focused code review

### Weekly Security Tasks

- [ ] `cargo outdated` - Check for dependency updates
- [ ] Review security advisories
- [ ] Update threat model if architecture changed
- [ ] Verify SBOM is current

## Security Tools Available

- `cargo audit` - Vulnerability scanning
- `cargo deny` - License/policy compliance
- `cargo geiger` - Unsafe code detection
- `cargo clippy` - Security linting
- `cargo fuzz` - Fuzzing support
- `cargo sbom` - SBOM generation
- `semgrep` - Static analysis
