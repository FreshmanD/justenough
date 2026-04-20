---
description: List all JustEnough tasks (active + stashed)
allowed-tools: [Bash, Read]
---

# /justenough:tasks

List all tasks — the active task and any stashed tasks.

## Instructions

### Step 1: Read Active Task

If `.just-enough/state.json` exists, read it and display:

```
ACTIVE:
  <task_id> — <title>
  Mode: <mode> | Stage: <current_stage> | Status: <status>
  Goal: <goal>
  Next: <next_action>
```

### Step 2: List Stashed Tasks

```bash
ls .just-enough/stash/ 2>/dev/null
```

For each stash directory, read `.just-enough/stash/<id>/state.json` and display:

```
STASHED:
  <task_id> — <title>
  Mode: <mode> | Stage: <current_stage>
```

### Step 3: Summary

If no active task and no stashed tasks:
```
No JustEnough tasks found. Run /justenough:init to start a task.
```

If only active task:
```
1 active task, 0 stashed.
Switch: /justenough:switch <id>
```

If stashed tasks exist:
```
1 active task, <n> stashed.
Resume stashed: /justenough:switch <task_id>
```
