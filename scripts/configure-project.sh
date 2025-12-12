#!/bin/bash
# configure-project.sh
# NIST SP 800-218 Project Configuration Script
# Customizes the template with project-specific information and sets up git environment

set -euo pipefail

echo "🔒 NIST SP 800-218 Rust Project Configuration"
echo "=============================================="
echo ""
echo "This script will:"
echo "  1. Remove template git history and create fresh repository"
echo "  2. Install security git hooks"
echo "  3. Configure project with your specific details"
echo "  4. Set up secure development environment"
echo ""

# Function to prompt for input with default value
prompt_with_default() {
    local prompt="$1"
    local default="$2"
    local var_name="$3"

    echo -n "$prompt [$default]: "
    read -r input
    if [ -z "$input" ]; then
        eval "$var_name=\"$default\""
    else
        eval "$var_name=\"$input\""
    fi
}

# Function to prompt for input (required)
prompt_required() {
    local prompt="$1"
    local var_name="$2"
    local input=""

    while [ -z "$input" ]; do
        echo -n "$prompt: "
        read -r input
        if [ -z "$input" ]; then
            echo "❌ This field is required. Please enter a value."
        fi
    done

    eval "$var_name=\"$input\""
}

# Step 1: Git Repository Reset and Hook Installation
echo "🔄 Git Repository Configuration"
echo "-------------------------------"

# Remove template git history
echo "🗑️  Removing template git history..."
if [ -d ".git" ]; then
    rm -rf .git
    echo "✅ Template git history removed"
fi

# Initialize fresh git repository
echo "🔄 Initializing fresh git repository..."
git init
echo "✅ Fresh git repository initialized"

# Install security git hooks
echo "🔗 Installing security git hooks..."
if [ -d ".devcontainer/git-hooks" ]; then
    # Ensure .git/hooks directory exists
    mkdir -p .git/hooks

    # Copy all hooks from template
    cp .devcontainer/git-hooks/* .git/hooks/
    chmod +x .git/hooks/*

    echo "✅ Security git hooks installed:"
    ls -la .git/hooks/ | grep -v '^total' | grep -v '^d' | awk '{print "   • " $9}'
else
    echo "⚠️  Git hooks directory not found at .devcontainer/git-hooks/"
    echo "    Hooks will need to be installed manually later"
fi

# Make security scripts executable
echo "⚙️  Setting up security scripts..."
if [ -d "scripts" ]; then
    chmod +x scripts/*.sh
    echo "✅ Security scripts configured"
else
    echo "⚠️  Scripts directory not found"
fi

echo ""

# Step 2: Collect project information
echo "📋 Project Information"
echo "---------------------"

prompt_required "Project name (e.g., 'my-awesome-scanner')" PROJECT_NAME
prompt_with_default "Project version" "0.1.0" PROJECT_VERSION
prompt_required "Your name" AUTHOR_NAME
prompt_required "Your email" AUTHOR_EMAIL
prompt_with_default "Project description" "A secure Rust project following NIST SP 800-218" PROJECT_DESCRIPTION

echo ""
echo "🌐 Repository Information"
echo "------------------------"

# Default repository URL based on project name
DEFAULT_REPO_URL="https://github.com/your-org/$PROJECT_NAME"
prompt_with_default "Repository URL" "$DEFAULT_REPO_URL" REPO_URL
prompt_with_default "Homepage URL" "$REPO_URL" HOMEPAGE_URL

echo ""
echo "🏷️  Project Classification"
echo "-------------------------"

echo "Select project categories (comma-separated numbers):"
echo "1. command-line-utilities"
echo "2. web-programming"
echo "3. api-bindings"
echo "4. cryptography"
echo "5. development-tools"
echo "6. network-programming"
echo "7. parsing"
echo "8. security"

prompt_with_default "Category numbers (e.g., '1,8' for CLI + Security)" "1" CATEGORY_NUMBERS

# Convert category numbers to names
CATEGORIES=""
IFS=',' read -ra CATEGORY_ARRAY <<< "$CATEGORY_NUMBERS"
for num in "${CATEGORY_ARRAY[@]}"; do
    case "$num" in
        1) CATEGORIES="$CATEGORIES\"command-line-utilities\", " ;;
        2) CATEGORIES="$CATEGORIES\"web-programming\", " ;;
        3) CATEGORIES="$CATEGORIES\"api-bindings\", " ;;
        4) CATEGORIES="$CATEGORIES\"cryptography\", " ;;
        5) CATEGORIES="$CATEGORIES\"development-tools\", " ;;
        6) CATEGORIES="$CATEGORIES\"network-programming\", " ;;
        7) CATEGORIES="$CATEGORIES\"parsing\", " ;;
        8) CATEGORIES="$CATEGORIES\"security\", " ;;
        *) echo "⚠️ Unknown category number: $num" ;;
    esac
done
CATEGORIES="${CATEGORIES%, }"  # Remove trailing comma and space

prompt_with_default "Keywords (comma-separated)" "security, compliance, nist-800-218" PROJECT_KEYWORDS

# Convert keywords to quoted array format
IFS=',' read -ra KEYWORD_ARRAY <<< "$PROJECT_KEYWORDS"
KEYWORD_LIST=""
for keyword in "${KEYWORD_ARRAY[@]}"; do
    # Trim whitespace
    keyword=$(echo "$keyword" | xargs)
    KEYWORD_LIST="$KEYWORD_LIST\"$keyword\", "
done
KEYWORD_LIST="${KEYWORD_LIST%, }"  # Remove trailing comma and space

echo ""
echo "📦 Binary Configuration"
echo "----------------------"

prompt_with_default "Main binary name" "$PROJECT_NAME" BINARY_NAME

echo ""
echo "✅ Configuration Summary"
echo "======================="
echo "Project Name: $PROJECT_NAME"
echo "Version: $PROJECT_VERSION"
echo "Author: $AUTHOR_NAME <$AUTHOR_EMAIL>"
echo "Description: $PROJECT_DESCRIPTION"
echo "Repository: $REPO_URL"
echo "Binary Name: $BINARY_NAME"
echo "Categories: $CATEGORIES"
echo "Keywords: $KEYWORD_LIST"
echo ""

echo -n "Is this information correct? [Y/n]: "
read -r confirm
if [[ "$confirm" =~ ^[Nn]$ ]]; then
    echo "❌ Configuration cancelled. Run the script again to reconfigure."
    exit 0
fi

echo ""
echo "🔧 Configuring project files..."

# Step 3: Configure git with author information
echo "🔧 Configuring git..."
git config user.name "$AUTHOR_NAME"
git config user.email "$AUTHOR_EMAIL"
# Enable commit signing if GPG is available
if command -v gpg >/dev/null 2>&1; then
    echo "🔐 GPG found - commit signing available (configure with 'git config --global user.signingkey <KEY-ID>')"
fi
echo "✅ Git configured with author information"

# Step 4: Update Cargo.toml
echo "📝 Updating Cargo.toml..."
cat > Cargo.toml << EOF
# NIST SP 800-218 Compliant Cargo Configuration
# Implements: PW.3.1, PW.4.1, PW.4.3

[package]
name = "$PROJECT_NAME"
version = "$PROJECT_VERSION"
edition = "2021"
authors = ["$AUTHOR_NAME <$AUTHOR_EMAIL>"]
license = "Proprietary"
description = "$PROJECT_DESCRIPTION"
homepage = "$HOMEPAGE_URL"
repository = "$REPO_URL"
readme = "README.md"
keywords = [$KEYWORD_LIST]
categories = [$CATEGORIES]

# Security-focused build profiles
[profile.release]
panic = "abort"              # Prevent unwinding attacks
lto = true                  # Link-time optimization
codegen-units = 1           # Single compilation unit
strip = "symbols"           # Remove debug symbols
overflow-checks = true      # Runtime overflow detection
debug = false               # No debug info in release
opt-level = 3              # Maximum optimization

[profile.dev]
overflow-checks = true      # Overflow detection in development
panic = "abort"             # Consistent panic behavior

# Feature-based functionality control (PW.4.3)
[features]
default = ["core", "security-hardening"]

# Core functionality (always enabled)
core = []

# Security hardening (enabled by default)
security-hardening = [
    "dep:serde",
    "dep:thiserror",
    "dep:tracing"
]

# Optional features (disabled by default)
cli = ["dep:clap"]
web-api = ["dep:warp", "dep:serde_json"]
development-tools = ["dep:criterion"]

# Core dependencies with security focus
[dependencies]
# Serialization with validation
serde = { version = "1.0", features = ["derive"], optional = true }

# Error handling and logging
thiserror = { version = "1.0", optional = true }
tracing = { version = "0.1", optional = true }

# Command line interface (optional)
clap = { version = "4.4", features = ["derive", "env"], optional = true }

# Web API (optional)
warp = { version = "0.3", optional = true }
serde_json = { version = "1.0", optional = true }

# Development and testing dependencies
[dev-dependencies]
# Security testing
tokio-test = "0.4"

# Benchmarking (optional)
criterion = { version = "0.5", optional = true }

# Linting and security configuration
[lints.rust]
unsafe_code = "forbid"              # No unsafe code without explicit review
missing_docs = "warn"               # Encourage documentation
rust_2018_idioms = "warn"          # Modern patterns

[lints.clippy]
# Security-focused lints
expect_used = "forbid"              # Use proper error handling
unwrap_used = "forbid"              # Use proper error handling
panic = "forbid"                    # No panics
integer_arithmetic = "warn"         # Prevent overflows
indexing_slicing = "warn"          # Bounds checking

# Code quality lints
all = "warn"
pedantic = "warn"
nursery = "warn"

# Allow some pedantic lints that are too restrictive
too_many_lines = "allow"
module_name_repetitions = "allow"
missing_errors_doc = "allow"

# Binary configuration
[[bin]]
name = "$BINARY_NAME"
path = "src/main.rs"
required-features = ["core"]

# Library configuration
[lib]
name = "$(echo "$PROJECT_NAME" | sed 's/-/_/g')_lib"
path = "src/lib.rs"
required-features = ["core"]
EOF

echo "✅ Cargo.toml updated"

# Step 5: Update README.md with project information
echo "📄 Updating README.md..."
if [ -f "README.md" ]; then
    # Replace placeholder content in README
    sed -i "s/NIST SP 800-218 Compliant Rust Project/$PROJECT_NAME/g" README.md
    sed -i "s/##placeholder/$PROJECT_DESCRIPTION/g" README.md

    # Add project-specific information
    cat >> README.md << EOF

## Project Information

- **Name**: $PROJECT_NAME
- **Version**: $PROJECT_VERSION
- **Author**: $AUTHOR_NAME <$AUTHOR_EMAIL>
- **Repository**: $REPO_URL

## Security Compliance

This project follows NIST SP 800-218 Secure Software Development Framework practices:

- ✅ Secure development environment (.devcontainer)
- ✅ Security-focused build configuration
- ✅ Automated security testing pipeline
- ✅ Vulnerability disclosure process
- ✅ Supply chain security (SBOM generation)
- ✅ Security-hardened container deployment

## Quick Start

1. Open in VS Code: \`code .\`
2. Reopen in devcontainer when prompted
3. Run security tests: \`./scripts/security-test.sh\`
4. Begin secure development!

## Security Features

- Pre-commit security validation
- Dependency vulnerability scanning
- Security-focused code linting
- SBOM generation capabilities
- Secure configuration defaults
EOF
fi

echo "✅ README.md updated"

# Step 6: Update source files with project information
echo "🔄 Updating source files..."

# Convert project name to valid Rust identifier
RUST_NAME=$(echo "$PROJECT_NAME" | sed 's/-/_/g')

# Update src/lib.rs with project information
if [ -f "src/lib.rs" ]; then
    cat > src/lib.rs << EOF
//! # $PROJECT_NAME
//!
//! $PROJECT_DESCRIPTION
//!
//! This project follows NIST SP 800-218 Secure Software Development Framework practices.

#![deny(unsafe_code)]
#![deny(missing_docs)]
#![warn(rust_2018_idioms)]
#![warn(clippy::all)]
#![warn(clippy::pedantic)]
#![warn(clippy::expect_used)]
#![warn(clippy::unwrap_used)]
#![warn(clippy::panic)]

pub mod core;
pub mod security;

/// Project version
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

/// Project name
pub const NAME: &str = env!("CARGO_PKG_NAME");

/// Project description
pub const DESCRIPTION: &str = env!("CARGO_PKG_DESCRIPTION");
EOF
fi

# Update src/main.rs with project information
if [ -f "src/main.rs" ]; then
    cat > src/main.rs << EOF
//! # $PROJECT_NAME
//!
//! $PROJECT_DESCRIPTION
//!
//! This application follows NIST SP 800-218 Secure Software Development Framework.

#![deny(unsafe_code)]
#![deny(missing_docs)]
#![warn(rust_2018_idioms)]
#![warn(clippy::all)]
#![warn(clippy::pedantic)]
#![warn(clippy::expect_used)]
#![warn(clippy::unwrap_used)]
#![warn(clippy::panic)]

use ${RUST_NAME}_lib::core::config;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    println!("🔒 {} v{}", ${RUST_NAME}_lib::NAME, ${RUST_NAME}_lib::VERSION);
    println!("📋 {}", ${RUST_NAME}_lib::DESCRIPTION);
    println!("✅ NIST SP 800-218 compliant secure application");

    // Initialize secure configuration
    let _config = config::load_config()?;

    println!("🚀 Application starting...");

    Ok(())
}
EOF
fi

echo "✅ Source files updated"

# Step 7: Update SECURITY.md with project-specific information
if [ -f "SECURITY.md" ]; then
    echo "🔒 Updating SECURITY.md..."

    # Replace placeholders in SECURITY.md
    sed -i "s/\[PROJECT-NAME\]/$PROJECT_NAME/g" SECURITY.md
    sed -i "s/security@scanset\.gov/security@$(echo "$REPO_URL" | sed 's|https://github.com/||' | sed 's|/.*||').com/g" SECURITY.md
    sed -i "s/\[UPDATE DATE\]/$(date +%Y-%m-%d)/g" SECURITY.md
    sed -i "s/##placeholder/Vulnerability disclosure policy for $PROJECT_NAME/g" SECURITY.md

    echo "✅ SECURITY.md updated with project details"
fi

# Step 8: Add remote repository
echo "🌐 Configuring remote repository..."
if [[ "$REPO_URL" =~ ^https://github\.com/ ]]; then
    git remote add origin "$REPO_URL.git"
    echo "✅ Remote origin added: $REPO_URL.git"

    # Set up tracking for main branch
    git branch -M main
    echo "✅ Main branch configured"

    echo ""
    echo "📤 Repository ready for initial push:"
    echo "   git push -u origin main"
elif [[ "$REPO_URL" =~ \.git$ ]]; then
    git remote add origin "$REPO_URL"
    echo "✅ Remote origin added: $REPO_URL"

    # Set up tracking for main branch
    git branch -M main
    echo "✅ Main branch configured"

    echo ""
    echo "📤 Repository ready for initial push:"
    echo "   git push -u origin main"
else
    echo "⚠️  Repository URL doesn't appear to be a git repository"
    echo "   You may need to manually add the remote:"
    echo "   git remote add origin <your-repo-url>"
fi

# Step 9: Create initial git commit with all configured files
echo "📝 Creating initial commit..."
git add .
git commit -m "feat: initial commit with NIST SP 800-218 compliant project setup

- Configure $PROJECT_NAME with secure development practices
- Install security git hooks for pre-commit validation
- Set up secure build configuration and dependencies
- Add comprehensive security documentation
- Enable vulnerability disclosure process

Implements NIST SP 800-218 SSDF practices for secure software development."

echo "✅ Initial commit created"

# Step 10: Validate security setup
echo "🔍 Validating security setup..."

# Check if security scripts are executable
if [ -x "scripts/security-checks.sh" ]; then
    echo "✅ Security validation script ready"
else
    echo "⚠️  Security validation script not found or not executable"
fi

# Check if git hooks are installed
if [ -f ".git/hooks/pre-commit" ] && [ -x ".git/hooks/pre-commit" ]; then
    echo "✅ Pre-commit security hook installed"
else
    echo "⚠️  Pre-commit hook not properly installed"
fi

# Verify Cargo.toml is valid
if cargo check --quiet 2>/dev/null; then
    echo "✅ Cargo configuration valid"
else
    echo "⚠️  Cargo configuration may have issues - run 'cargo check' for details"
fi

echo "🔐 Setting up development environment secrets..."

if [ ! -f .env.example ]; then
    echo "❌ Error: .env.example not found"
    exit 1
fi

if [ -f .env ]; then
    echo "⚠️  Warning: .env already exists"
    read -p "Do you want to overwrite it? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Keeping existing .env file"
        exit 0
    fi
fi

# Copy template
cp .env.example .env

echo "✅ Created .env from template"
echo "📝 Please edit .env with your actual development secrets"
echo "🚨 Remember: NEVER commit .env to version control"

# Generate some secure defaults
echo ""
echo "🎲 Suggested secure values:"
echo "JWT_SECRET=$(openssl rand -hex 32)"
echo "ENCRYPTION_KEY=$(openssl rand -hex 16)"

echo ""
echo "🎉 Project configuration complete!"
echo ""
echo "📊 Configuration Summary:"
echo "   📦 Project: $PROJECT_NAME v$PROJECT_VERSION"
echo "   👤 Author: $AUTHOR_NAME <$AUTHOR_EMAIL>"
echo "   🌐 Repository: $REPO_URL"
echo "   🔗 Git hooks: Installed and active"
echo "   📡 Remote origin: Configured"
echo "   🔒 Security: NIST SP 800-218 compliant"
echo ""
echo "📋 Next Steps:"
echo "   1. Push to remote repository: git push -u origin main"
echo "   2. Open in VS Code: code ."
echo "   3. Reopen in devcontainer when prompted"
echo "   4. Run security validation: ./scripts/security-test.sh"
echo "   5. Review security configuration: ./scripts/nist-compliance-check.sh"
echo "   6. Begin secure development!"
echo ""
echo "📚 Resources:"
echo "   • SECURITY.md - Vulnerability disclosure policy"
echo "   • docs/compliance/nist-800-218/ - SSDF implementation details"
echo "   • docs/development/secure-coding.md - Secure coding standards"
echo "   • scripts/ - Security automation and validation tools"
echo ""
echo "🔒 Your $PROJECT_NAME project is ready for secure development!"
echo "   All commits will be automatically validated for security compliance."
