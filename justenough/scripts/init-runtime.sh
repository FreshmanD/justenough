#!/usr/bin/env bash
# JustEnough Runtime Initializer (v0.2)
# Creates the .just-enough/ directory structure — JSON files are written by Claude
# Usage: init-runtime.sh

set -euo pipefail

RUNTIME_DIR=".just-enough"

# Check if runtime already exists
if [ -d "$RUNTIME_DIR" ]; then
  echo "ERROR: .just-enough/ already exists. Use /justenough:resume to continue, or /justenough:switch to manage tasks."
  exit 1
fi

# Create directory structure
mkdir -p "$RUNTIME_DIR/checkpoints"
mkdir -p "$RUNTIME_DIR/knowledge"
mkdir -p "$RUNTIME_DIR/stash"

# Initialize knowledge file with template
cat > "$RUNTIME_DIR/knowledge/rules.md" << 'EOF'
# Task Rules & Constraints

## Constraints
<!-- Add constraints here as they are identified -->

## Verification Requirements
<!-- Add verification requirements here as they are identified -->
EOF

echo "JustEnough runtime initialized at $RUNTIME_DIR/"
echo "Directories created:"
echo "  $RUNTIME_DIR/checkpoints/"
echo "  $RUNTIME_DIR/knowledge/"
echo "  $RUNTIME_DIR/stash/"
