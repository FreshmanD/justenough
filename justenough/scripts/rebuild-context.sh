#!/usr/bin/env bash
# JustEnough Context Rebuilder (v0.2)
# Outputs state.json and latest checkpoint — Claude interprets the content
# Usage: rebuild-context.sh

set -euo pipefail

RUNTIME_DIR=".just-enough"

if [ ! -d "$RUNTIME_DIR" ]; then
  echo "ERROR: .just-enough/ not found. Run /justenough:init first."
  exit 1
fi

echo "=== JustEnough Context ==="
echo ""

# Output full state.json (Claude parses it natively)
if [ -f "$RUNTIME_DIR/state.json" ]; then
  echo "--- State ---"
  cat "$RUNTIME_DIR/state.json"
  echo ""
else
  echo "WARNING: state.json not found"
  echo ""
fi

# Output latest checkpoint
LATEST_CP=$(ls -t "$RUNTIME_DIR/checkpoints/"cp-*.json 2>/dev/null | head -1)
if [ -n "$LATEST_CP" ] && [ -f "$LATEST_CP" ]; then
  echo "--- Latest Checkpoint ($(basename "$LATEST_CP")) ---"
  cat "$LATEST_CP"
  echo ""
else
  echo "No checkpoints found."
  echo ""
fi

# Output knowledge/rules.md
if [ -f "$RUNTIME_DIR/knowledge/rules.md" ]; then
  echo "--- Knowledge ---"
  cat "$RUNTIME_DIR/knowledge/rules.md"
  echo ""
fi
