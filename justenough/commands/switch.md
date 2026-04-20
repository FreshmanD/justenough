---
description: Switch to a different task by stashing current and restoring target
argument-hint: [task-id or keyword]
allowed-tools: [Bash, Read, Write, Edit]
---

# /justenough:switch

Switch between tasks. Stashes the current task and restores the target task from stash.

## Instructions

### Step 1: Read Current State

Read `.just-enough/state.json`. If found, note the current `task_id`.

### Step 2: Identify Target Task

If `$ARGUMENTS` is a task_id (matches `ts-\d+`): use it directly.

If `$ARGUMENTS` is a keyword: list stashed tasks and find the best match by title.

If no arguments: list available stashed tasks and ask which one.

List stashed tasks:
```bash
ls .just-enough/stash/
```

For each stash directory, read `state.json` to get title and stage.

### Step 3: Auto-Checkpoint Current Task

If an active task exists:
1. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/write-checkpoint.sh"` to get timestamp and path
2. Write checkpoint file with current progress
3. Update `state.json`: set `last_checkpoint`

### Step 4: Stash Current Task

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/stash-task.sh save"
```

### Step 5: Restore Target Task

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/stash-task.sh pop <target_task_id>"
```

### Step 6: Rebuild Context and Continue

1. Read the restored `.just-enough/state.json`
2. Set `status` to `active` if it was `paused`
3. Update `updated_at`
4. Present the restored task context:

```
Switched to task: <title>
  ID: <task_id>
  Mode: <mode> | Stage: <current_stage>
  Next Action: <next_action>

Continuing...
```

**Immediately continue with the `next_action`.** Do not wait for user input.
