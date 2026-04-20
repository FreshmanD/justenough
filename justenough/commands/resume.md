---
description: Resume a JustEnough task from its current state with context rebuild
allowed-tools: [Bash, Read, Write, Edit]
---

# /justenough:resume

Resume the current task, rebuild context, and immediately continue working.

## Instructions

### Step 1: Verify Runtime

If `.just-enough/` not found: "No JustEnough runtime found. Run /justenough:init to start a new task."

### Step 2: Check for v0.1 Migration

If `.just-enough/task_state.json` exists but no `state.json`:
1. Read `task_state.json` + `stage_state.json`
2. Merge into `state.json` (mode mapping: complex→standard, verification→deep, environment→standard)
3. Copy stage_state into `stages` object
4. Set `version: "0.2"`
5. Old files are preserved but not used anymore

### Step 3: Read State

Read `.just-enough/state.json`. If status is `completed` or `cancelled`, inform the user.

### Step 4: Read Latest Checkpoint

Find and read the most recent checkpoint in `.just-enough/checkpoints/`.

### Step 5: Read Knowledge

Read `.just-enough/knowledge/rules.md` if it exists.

### Step 6: Rebuild Context

Present a concise context summary:

```
=== Task Resumed ===

Task: <title>
Mode: <mode> | Stage: <current_stage>
Goal: <goal>

Progress: <stages.<current_stage>.summary>
Completed: ✓ <stages.<current_stage>.completed>
Pending: ○ <stages.<current_stage>.pending>
Constraints: • <constraints>
Verification: <verification items with status>

Next Action: <next_action>
```

### Step 7: Update State

- Set `status` to `active`
- Update `updated_at`

### Step 8: Continue Work

**Immediately proceed with `next_action`.** Do not wait for the user to tell you what to do next. The key value of resume: Claude has enough context to continue without the user re-explaining the task.
