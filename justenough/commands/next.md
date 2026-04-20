---
description: Advance to the next stage with auto-checkpoint
allowed-tools: [Bash, Read, Write, Edit]
---

# /justenough:next

Advance the current task to the next stage. Auto-checkpoints before advancing, then immediately starts working on the new stage.

## Instructions

### Step 1: Read Current State

Read `.just-enough/state.json`. If not found: "No JustEnough runtime found. Run /justenough:init first."

If task status is not `active`: "Task is not active (status: <status>). Resume with /justenough:resume first."

### Step 2: Auto-Checkpoint Current Stage

1. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/write-checkpoint.sh"` to get timestamp and path
2. Write checkpoint file using the Write tool with:
   - `checkpoint_id`: the generated ID
   - `task_id`: from state.json
   - `stage`: current stage
   - `summary`: current stage summary from `stages.<current_stage>.summary`
   - `next_action`: what the next stage will start with
   - `verification`: copy from state.json verification array
   - `timestamp`: the generated ISO timestamp
3. Update `state.json`: set `last_checkpoint` to the new checkpoint ID

### Step 3: Determine Next Stage

Stage progression: clarify → plan → execute → verify → done

**Light mode shortcut**: clarify → execute → done (skip plan and verify)

If current stage is `done`: "Task is already complete. No further stages."

### Step 4: Advance Stage

Update `state.json` using the Edit tool:
- Set `current_stage` to the next stage
- Update `stages.<next_stage>.pending` with appropriate steps for the new stage
- Update `next_action` to the first action of the new stage
- Update `updated_at` to current timestamp

### Step 5: Confirm and Continue

```
Stage advanced: <previous> → <next>
  Checkpoint: <checkpoint_id>

Starting <next> stage...
```

**Immediately begin working on the new stage.** Do not wait for user input.
