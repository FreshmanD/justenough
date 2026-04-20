#!/usr/bin/env bash
# JustEnough Checkpoint Helper (v0.2)
# Generates timestamp and checkpoint file path — JSON content written by Claude
# Usage: write-checkpoint.sh
# Output: <timestamp> <iso-timestamp> <checkpoint-file-path>

set -euo pipefail

RUNTIME_DIR=".just-enough"

if [ ! -d "$RUNTIME_DIR" ]; then
  echo "ERROR: .just-enough/ not found. Run /justenough:init first."
  exit 1
fi

if [ ! -d "$RUNTIME_DIR/checkpoints" ]; then
  mkdir -p "$RUNTIME_DIR/checkpoints"
fi

# Generate timestamp
TIMESTAMP=$(date -u +"%Y%m%d%H%M%S")
ISO_TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

CHECKPOINT_ID="cp-${TIMESTAMP}"
CHECKPOINT_FILE="$RUNTIME_DIR/checkpoints/${CHECKPOINT_ID}.json"

# Output format: timestamp iso-timestamp checkpoint-file-path
echo "$TIMESTAMP $ISO_TIMESTAMP $CHECKPOINT_FILE"
