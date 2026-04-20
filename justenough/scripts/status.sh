#!/usr/bin/env bash
# JustEnough Status Display (v0.2)
# Outputs state.json + checkpoint count + stash tasks — Claude formats the display
# Usage: status.sh

set -euo pipefail

RUNTIME_DIR=".just-enough"

if [ ! -d "$RUNTIME_DIR" ]; then
  echo "No JustEnough runtime found. Run /justenough:init to start a task."
  exit 0
fi

echo "=== JustEnough Status ==="
echo ""

# Output full state.json
if [ -f "$RUNTIME_DIR/state.json" ]; then
  echo "--- State ---"
  cat "$RUNTIME_DIR/state.json"
  echo ""
else
  echo "WARNING: state.json not found"
  echo ""
fi

# Checkpoint count
CP_COUNT=$(ls "$RUNTIME_DIR/checkpoints/"cp-*.json 2>/dev/null | wc -l)
echo "Checkpoints: $CP_COUNT"
if [ "$CP_COUNT" -gt 0 ]; then
  LATEST_CP=$(ls -t "$RUNTIME_DIR/checkpoints/"cp-*.json 2>/dev/null | head -1)
  echo "Latest: $(basename "$LATEST_CP")"
fi
echo ""

# Stash tasks
if [ -d "$RUNTIME_DIR/stash" ] && [ "$(ls -A "$RUNTIME_DIR/stash/" 2>/dev/null)" ]; then
  echo "Stashed Tasks:"
  for stash_dir in "$RUNTIME_DIR/stash"/*/; do
    if [ -f "$stash_dir/state.json" ]; then
      STASH_ID=$(basename "$stash_dir")
      STASH_TITLE=$(grep -o '"title"[[:space:]]*:[[:space:]]*"[^"]*"' "$stash_dir/state.json" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
      STASH_STAGE=$(grep -o '"current_stage"[[:space:]]*:[[:space:]]*"[^"]*"' "$stash_dir/state.json" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
      echo "  $STASH_ID — ${STASH_TITLE:-unknown} (stage: ${STASH_STAGE:-?})"
    fi
  done
  echo ""
fi
