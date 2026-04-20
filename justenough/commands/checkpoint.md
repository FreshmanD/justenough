---
description: Save a checkpoint for the current JustEnough task
argument-hint: [summary]
allowed-tools: [Bash, Read, Write, Edit]
---

# /justenough:checkpoint

Save a checkpoint capturing the current task progress. Manual checkpoints are still available, but auto-drive creates them automatically at milestones.

## Instructions

### Step 1: Verify Runtime

If `.just-enough/` not found: "No JustEnough runtime found. Run /justenough:init first."

### Step 2: Read Current State

Read `.just-enough/state.json`.

### Step 3: Gather Checkpoint Information

If the user provided a summary as $ARGUMENTS, use it. Otherwise, construct a summary from the current stage progress in `stages.<current_stage>`.

Also determine:
- **next_action**: What should be done when resuming (from state.json)
- **verification**: Copy the current verification array from state.json

### Step 4: Generate Checkpoint File

1. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/write-checkpoint.sh"` to get timestamp, ISO timestamp, and file path
2. Write the checkpoint JSON file at the returned path using the Write tool:

```json
{
  "checkpoint_id": "cp-<timestamp>",
  "task_id": "<from state.json>",
  "stage": "<current_stage from state.json>",
  "summary": "<checkpoint summary>",
  "next_action": "<what to do next>",
  "verification": [<copy from state.json verification>],
  "timestamp": "<ISO-8601>"
}
```

3. Update `state.json`: set `last_checkpoint` to the checkpoint ID, update `updated_at`

### Step 5: Confirm

```
Checkpoint saved!
  ID: <checkpoint_id>
  Stage: <stage>
  Summary: <summary>
  Next: <next_action>
  Verification: <passed>/<total> passed
```

Checkpoints are append-only — they never overwrite existing ones.
