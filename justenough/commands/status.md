---
description: Show the current JustEnough task status and progress
allowed-tools: [Bash, Read]
---

# /justenough:status

Display the current task status, stage progress, verification, and stashed tasks. Read-only operation.

## Instructions

### Step 1: Verify Runtime

If `.just-enough/` not found: "No JustEnough runtime found. Run /justenough:init to start a task."

### Step 2: Check for v0.1 Migration

If `.just-enough/task_state.json` exists but no `state.json`, note that migration is available.

### Step 3: Read State

Read `.just-enough/state.json` and extract all fields.

### Step 4: Find Latest Checkpoint

List files in `.just-enough/checkpoints/` and find the most recent one.

### Step 5: Format and Display

```
=== JustEnough Task Status ===

Task: <title>
ID: <task_id>
Mode: <mode> | Status: <status> | Stage: <current_stage>
Goal: <goal>

--- Stage: <current_stage> ---
Summary: <stages.<current_stage>.summary>
Next Action: <next_action>

Completed:
  ✓ <stages.<current_stage>.completed>

Pending:
  ○ <stages.<current_stage>.pending>

Constraints:
  • <constraints>

Verification (<passed>/<total> passed):
  ✓ <passed requirements>
  ✗ <failed requirements>
  ○ <pending requirements>

--- Checkpoints ---
Count: <n>
Latest: <checkpoint_id>

--- Stashed Tasks ---
  <task_id> — <title> (stage: <stage>)

(No stashed tasks)
```

This is a read-only operation — no files are modified.
