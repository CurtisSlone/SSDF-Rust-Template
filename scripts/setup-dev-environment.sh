#!/bin/bash
# Development Environment Setup
# Implements: PO.5.1, PO.3.2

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
