# NIST SP 800-218 Compliant Rust Development Container
# Implements: PO.5.1 (Secure development environments)
# Running as root user as requested

FROM rust:1.83-slim

# Security: Set labels for container identification and compliance
LABEL maintainer="Security Team" \
      description="NIST SP 800-218 Compliant Rust Development Environment" \
      version="1.0" \
      compliance="NIST-SP-800-218" \
      security.scan.required="true"

# Security: Update package lists and install essential packages with minimal attack surface
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Essential development tools
    git \
    curl \
    wget \
    ca-certificates \
    gnupg \
    lsb-release \
    # GitHub CLI dependencies
    software-properties-common \
    # Build tools
    build-essential \
    pkg-config \
    libssl-dev \
    # Security and debugging tools
    lldb \
    gdb \
    strace \
    # Additional utilities
    unzip \
    musl-tools \
    # NIST 800-218: Security scanning tools dependencies
    python3 \
    python3-pip \
    python3-venv \
    # Network security tools
    openssh-client \
    # File utilities
    file \
    jq \
    # Additional security tools
    binutils \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Install GitHub CLI
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
    && apt-get update \
    && apt-get install gh -y \
    && rm -rf /var/lib/apt/lists/*

# Security: Set up workspace directory
RUN mkdir -p /workspace
WORKDIR /workspace

# NIST 800-218: Configure environment variables for root user
ENV HOME=/root
ENV CARGO_HOME=/root/.cargo
ENV RUSTUP_HOME=/root/.rustup
ENV PATH=$CARGO_HOME/bin:$PATH

# Set default Rust toolchain and install components with security focus
RUN rustup default stable \
    && rustup component add clippy rustfmt rust-src rust-analyzer llvm-tools-preview

# NIST 800-218: Install required security tools for SSDF compliance
RUN cargo install --locked \
    # PS.3.2: Dependency vulnerability scanning
    cargo-audit \
    # PS.3.1: License and security policy enforcement
    cargo-deny \
    # PW.1.3: Unsafe code detection
    cargo-geiger \
    # PW.2.1: Fuzzing support
    cargo-fuzz \
    # PS.3.1: SBOM generation
    cargo-sbom \
    # Development productivity (with security focus)
    cargo-watch \
    cargo-edit \
    cargo-tree \
    cargo-outdated \
    cargo-expand \
    cargo-udeps \
    # PW.5.2: Additional security analysis
    cargo-bloat

# NIST 800-218: Configure git for secure development (PO.5.1)
RUN git config --global init.defaultBranch main \
    && git config --global pull.rebase false \
    && git config --global --add safe.directory /workspace \
    && git config --global user.email "template@nist-800-218.local" \
    && git config --global user.name "NIST Template User"

# Security: Create directories for security tools and logs
RUN mkdir -p /root/.local/bin \
    && mkdir -p /root/.cache \
    && mkdir -p /root/security-logs

# Security: Set secure environment variables
ENV RUST_BACKTRACE=1
ENV RUST_LOG=info
ENV CARGO_AUDIT_DISABLE_INFORMATIONAL=false
ENV CARGO_DENY_WARNINGS=true
ENV RUSTFLAGS="-D warnings"

# Security: Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD rustc --version && cargo --version || exit 1

# Security: Default command
CMD ["sleep", "infinity"]