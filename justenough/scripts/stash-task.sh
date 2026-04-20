#!/usr/bin/env bash
# JustEnough Stash Manager (v0.2)
# Moves current task to stash/ or restores a stashed task
# Usage:
#   stash-task.sh save          — move current task to stash/<task_id>/
#   stash-task.sh pop <task_id> — restore a stashed task to active

set -euo pipefail

RUNTIME_DIR=".just-enough"
STASH_DIR="$RUNTIME_DIR/stash"
STATE_FILE="$RUNTIME_DIR/state.json"

if [ ! -d "$RUNTIME_DIR" ]; then
  echo "ERROR: .just-enough/ not found. Run /justenough:init first."
  exit 1
fi

ACTION="${1:-}"

case "$ACTION" in
  save)
    # Read task_id from state.json (simple grep — task_id is always ASCII)
    if [ ! -f "$STATE_FILE" ]; then
      echo "ERROR: state.json not found. Nothing to stash."
      exit 1
    fi

    TASK_ID=$(grep -o '"task_id"[[:space:]]*:[[:space:]]*"[^"]*"' "$STATE_FILE" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')

    if [ -z "$TASK_ID" ]; then
      echo "ERROR: Could not read task_id from state.json."
      exit 1
    fi

    STASH_TARGET="$STASH_DIR/$TASK_ID"

    if [ -d "$STASH_TARGET" ]; then
      echo "ERROR: Stash target $STASH_TARGET already exists."
      exit 1
    fi

    # Create stash target and move files
    mkdir -p "$STASH_TARGET"
    mv "$STATE_FILE" "$STASH_TARGET/state.json"

    if [ -d "$RUNTIME_DIR/checkpoints" ] && [ "$(ls -A "$RUNTIME_DIR/checkpoints" 2>/dev/null)" ]; then
      mkdir -p "$STASH_TARGET/checkpoints"
      mv "$RUNTIME_DIR/checkpoints"/* "$STASH_TARGET/checkpoints/"
    fi

    if [ -d "$RUNTIME_DIR/knowledge" ] && [ "$(ls -A "$RUNTIME_DIR/knowledge" 2>/dev/null)" ]; then
      mkdir -p "$STASH_TARGET/knowledge"
      mv "$RUNTIME_DIR/knowledge"/* "$STASH_TARGET/knowledge/"
    fi

    # Recreate empty dirs for next task
    mkdir -p "$RUNTIME_DIR/checkpoints"
    mkdir -p "$RUNTIME_DIR/knowledge"

    # Recreate knowledge template
    if [ ! -f "$RUNTIME_DIR/knowledge/rules.md" ]; then
      cat > "$RUNTIME_DIR/knowledge/rules.md" << 'TMPL'
# Task Rules & Constraints

## Constraints
<!-- Add constraints here as they are identified -->

## Verification Requirements
<!-- Add verification requirements here as they are identified -->
TMPL
    fi

    echo "Task $TASK_ID stashed to $STASH_TARGET"
    ;;

  pop)
    TARGET_ID="${2:-}"

    if [ -z "$TARGET_ID" ]; then
      echo "ERROR: Usage: stash-task.sh pop <task_id>"
      echo "Available stashed tasks:"
      ls "$STASH_DIR/" 2>/dev/null || echo "  (none)"
      exit 1
    fi

    STASH_SOURCE="$STASH_DIR/$TARGET_ID"

    if [ ! -d "$STASH_SOURCE" ]; then
      echo "ERROR: Stash $STASH_SOURCE not found."
      echo "Available stashed tasks:"
      ls "$STASH_DIR/" 2>/dev/null || echo "  (none)"
      exit 1
    fi

    # If there's an active task, refuse — must stash it first
    if [ -f "$STATE_FILE" ]; then
      echo "ERROR: Active task exists. Stash it first with 'stash-task.sh save'."
      exit 1
    fi

    # Restore files
    mv "$STASH_SOURCE/state.json" "$STATE_FILE"

    if [ -d "$STASH_SOURCE/checkpoints" ] && [ "$(ls -A "$STASH_SOURCE/checkpoints" 2>/dev/null)" ]; then
      mkdir -p "$RUNTIME_DIR/checkpoints"
      mv "$STASH_SOURCE/checkpoints"/* "$RUNTIME_DIR/checkpoints/"
    fi

    if [ -d "$STASH_SOURCE/knowledge" ] && [ "$(ls -A "$STASH_SOURCE/knowledge" 2>/dev/null)" ]; then
      mkdir -p "$RUNTIME_DIR/knowledge"
      mv "$STASH_SOURCE/knowledge"/* "$RUNTIME_DIR/knowledge/"
    fi

    # Clean up stash directory
    rm -rf "$STASH_SOURCE"

    echo "Task $TARGET_ID restored from stash"
    ;;

  *)
    echo "Usage: stash-task.sh <save|pop> [task_id]"
    echo "  save       — stash current task"
    echo "  pop <id>   — restore stashed task"
    exit 1
    ;;
esac
