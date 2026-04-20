---
description: Initialize a JustEnough task with zero-questions auto-detection
argument-hint: [task-description]
allowed-tools: [Bash, Read, Write, Edit, Glob, Grep, AskUserQuestion]
---

# /justenough:init

Initialize a JustEnough task runtime. Zero-questions by default — extracts everything from the user's description.

## What This Command Does

1. If an active task exists → auto-stash it
2. Creates the `.just-enough/` directory structure
3. Auto-detects mode (light/standard/deep) from task description
4. Writes `state.json` with extracted metadata
5. Creates initial checkpoint
6. **Immediately starts working on the clarify stage**

## Instructions

### Step 1: Handle Existing Task

If `.just-enough/state.json` exists:
1. Auto-checkpoint the current task
2. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/stash-task.sh save"` to stash it
3. Proceed with init

If `.just-enough/` exists but no `state.json` (v0.1 runtime):
1. Migrate first (see v0.1 migration below)
2. Then stash the migrated task
3. Proceed with init

### Step 2: Extract Task Information

From `$ARGUMENTS` (the user's description), extract:
- **title**: Concise task title
- **goal**: What the desired outcome is
- **constraints**: Any explicit constraints mentioned
- **verification**: Any success criteria or acceptance requirements mentioned

Only ask the user a question if the goal is completely unclear. One question maximum:
"你具体想要什么结果？" / "What specific outcome do you want?"

### Step 3: Auto-Detect Mode

Score the task using these signals:

| Signal | Score |
|--------|-------|
| Involves >3 files | +1 |
| Has test/verification requirements | +1 |
| Has constraints/backward compatibility | +1 |
| Cross-component/cross-module | +1 |
| May span sessions | +1 |
| Involves migration/architecture refactor | +1 |

0-1 → `light`, 2-3 → `standard`, 4+ → `deep`. Default to `standard` when uncertain.

### Step 4: Create Runtime Directory

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/init-runtime.sh"
```

If script is unavailable, manually create:
```bash
mkdir -p .just-enough/checkpoints .just-enough/knowledge .just-enough/stash
```

### Step 5: Write state.json

Generate timestamp: `date -u +"%Y%m%d%H%M%S"`

Use the Write tool to create `.just-enough/state.json`:

```json
{
  "version": "0.2",
  "task_id": "ts-<timestamp>",
  "title": "<extracted title>",
  "mode": "<light|standard|deep>",
  "status": "active",
  "current_stage": "clarify",
  "goal": "<extracted goal>",
  "constraints": [<extracted constraints>],
  "verification": [<extracted verification items with status "pending">],
  "stages": {
    "clarify": { "completed": [], "pending": ["<clarify steps based on mode>"], "summary": "" },
    "plan":    { "completed": [], "pending": [], "summary": "" },
    "execute": { "completed": [], "pending": [], "summary": "" },
    "verify":  { "completed": [], "pending": [], "summary": "" },
    "done":    { "completed": [], "pending": [], "summary": "" }
  },
  "next_action": "<first clarify action>",
  "last_checkpoint": "",
  "created_at": "<ISO-8601>",
  "updated_at": "<ISO-8601>"
}
```

### Step 6: Write Knowledge File

If constraints or verification requirements were identified, write `.just-enough/knowledge/rules.md`:

```markdown
# Task Rules & Constraints

## Constraints
- <constraint 1>
- <constraint 2>

## Verification Requirements
- [ ] <verification requirement 1>
- [ ] <verification requirement 2>
```

### Step 7: Create Initial Checkpoint

1. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/write-checkpoint.sh"` to get timestamp and path
2. Write the checkpoint file using the Write tool at the returned path
3. Update `state.json`: set `last_checkpoint` to the checkpoint ID

### Step 8: Add to .gitignore

If `.gitignore` exists and doesn't contain `.just-enough/`, add it.

### Step 9: Start Working

Output a brief summary and **immediately begin the clarify stage**:

```
JustEnough initialized!
  Task: <title>
  Mode: <mode> | Stage: clarify
  Goal: <goal>

Starting clarification...
```

Then proceed with the first clarify action. Do not wait for the user.

## v0.1 Migration

If `.just-enough/task_state.json` exists but no `state.json`:
1. Read `task_state.json` + `stage_state.json`
2. Create `state.json` by merging:
   - Map mode: complex→standard, verification→deep, environment→standard
   - Copy stage_state fields into `stages` object
   - Set `version: "0.2"`
   - Convert verification requirements from rules.md to `verification` array
3. Keep old files (don't delete) — new operations use `state.json`
