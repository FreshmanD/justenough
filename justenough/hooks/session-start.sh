#!/usr/bin/env bash
# JustEnough SessionStart hook (v0.2)
# Injects task context + AUTO-DRIVE directive when .just-enough/ exists

RUNTIME_DIR=".just-enough"

if [ -d "$RUNTIME_DIR" ]; then
  MSG="JustEnough: Found an active task runtime in .just-enough/"

  # Read from unified state.json (v0.2)
  if [ -f "$RUNTIME_DIR/state.json" ]; then
    # Extract key fields (task_id and stage are always ASCII — safe to grep)
    TASK_ID=$(grep -o '"task_id"[[:space:]]*:[[:space:]]*"[^"]*"' "$RUNTIME_DIR/state.json" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
    CURRENT_STAGE=$(grep -o '"current_stage"[[:space:]]*:[[:space:]]*"[^"]*"' "$RUNTIME_DIR/state.json" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
    MODE=$(grep -o '"mode"[[:space:]]*:[[:space:]]*"[^"]*"' "$RUNTIME_DIR/state.json" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
    NEXT_ACTION=$(grep -o '"next_action"[[:space:]]*:[[:space:]]*"[^"]*"' "$RUNTIME_DIR/state.json" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')

    if [ -n "$TASK_ID" ]; then
      MSG="$MSG\n  Task ID: $TASK_ID"
    fi
    if [ -n "$MODE" ]; then
      MSG="$MSG | Mode: $MODE"
    fi
    if [ -n "$CURRENT_STAGE" ]; then
      MSG="$MSG | Stage: $CURRENT_STAGE"
    fi
    if [ -n "$NEXT_ACTION" ]; then
      MSG="$MSG\n  Next: $NEXT_ACTION"
    fi
    MSG="$MSG\n  AUTO-DRIVE: Proceed with the next action unless the user has a different request."

  # Fallback: v0.1 format
  elif [ -f "$RUNTIME_DIR/task_state.json" ]; then
    CURRENT_STAGE=$(grep -o '"current_stage"[[:space:]]*:[[:space:]]*"[^"]*"' "$RUNTIME_DIR/task_state.json" 2>/dev/null | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
    MSG="$MSG | Stage: ${CURRENT_STAGE:-unknown}"
    MSG="$MSG\n  v0.1 runtime detected — run /justenough:resume to auto-migrate to v0.2."
  fi

  # Check for stashed tasks
  STASH_COUNT=0
  if [ -d "$RUNTIME_DIR/stash" ]; then
    STASH_COUNT=$(ls -d "$RUNTIME_DIR/stash"/*/ 2>/dev/null | wc -l)
  fi
  if [ "$STASH_COUNT" -gt 0 ]; then
    MSG="$MSG\n  Stashed tasks: $STASH_COUNT — use /justenough:tasks to list or /justenough:switch to resume."
  fi

  MSG="$MSG\n  /justenough:resume for full context rebuild, /justenough:status for quick check."

  # Output as JSON for Claude Code hook system
  echo "{\"hookSpecificOutput\": {\"hookEventName\": \"SessionStart\", \"additionalContext\": \"$MSG\"}}"
fi
