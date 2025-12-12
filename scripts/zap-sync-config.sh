#!/bin/bash
# sync-zap-config.sh
# Syncs workspace ZAP configuration to daemon configuration directory
# Usage: ./sync-zap-config.sh

set -euo pipefail

WORKSPACE_ZAP="/workspace/.zap"
DAEMON_ZAP="/root/.ZAP"

echo "🔄 Syncing ZAP configuration from workspace to daemon..."

# Create daemon config directory if it doesn't exist
mkdir -p "$DAEMON_ZAP"

# Check if workspace .zap directory exists
if [ ! -d "$WORKSPACE_ZAP" ]; then
    echo "❌ Workspace .zap directory not found: $WORKSPACE_ZAP"
    echo "   Please create the directory and add your ZAP configuration files"
    exit 1
fi

# Track what gets copied
COPIED_FILES=0

# Copy configuration files if they exist
if [ -f "$WORKSPACE_ZAP/rules.tsv" ]; then
    cp "$WORKSPACE_ZAP/rules.tsv" "$DAEMON_ZAP/" 
    echo "✅ Copied rules.tsv to daemon configuration"
    COPIED_FILES=$((COPIED_FILES + 1))
else
    echo "⚠️ No rules.tsv found in workspace"
fi

if [ -f "$WORKSPACE_ZAP/context.xml" ]; then
    cp "$WORKSPACE_ZAP/context.xml" "$DAEMON_ZAP/"
    echo "✅ Copied context.xml to daemon configuration" 
    COPIED_FILES=$((COPIED_FILES + 1))
else
    echo "⚠️ No context.xml found in workspace"
fi

# Copy any additional ZAP configuration files
for pattern in properties policy script; do
    for config_file in "$WORKSPACE_ZAP"/*."$pattern" 2>/dev/null; do
        if [ -f "$config_file" ]; then
            cp "$config_file" "$DAEMON_ZAP/"
            echo "✅ Copied $(basename "$config_file") to daemon configuration"
            COPIED_FILES=$((COPIED_FILES + 1))
        fi
    done
done

# Summary
echo ""
if [ $COPIED_FILES -gt 0 ]; then
    echo "✅ ZAP configuration sync complete - $COPIED_FILES files copied"
    echo "   Workspace: $WORKSPACE_ZAP"
    echo "   Daemon: $DAEMON_ZAP"
else
    echo "⚠️ No configuration files found to sync"
    echo "   Create files in: $WORKSPACE_ZAP"
fi