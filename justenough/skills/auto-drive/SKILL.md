---
name: auto-drive
description: "Use when .just-enough/ exists in the project, or when the user describes a multi-step task. Auto-drive is JustEnough's core engine — it detects complexity, drives stage progression, creates milestones automatically, and only consults the user at critical decision points. Always active when a task is running."
---

# Auto-Drive Engine

Auto-drive transforms JustEnough from a passive container into an active engine. When a task is running, auto-drive pushes work forward automatically.

## Activation

Auto-drive activates when:
1. `.just-enough/state.json` exists (task is running)
2. The user describes a task that warrants JustEnough init

Once active, auto-drive runs continuously — you do not need to explicitly invoke it.

## Complexity Detection (at init time)

When initializing a task via `/justenough:init`, automatically detect the mode:

| Signal | Score |
|--------|-------|
| Involves >3 files | +1 |
| Has test/verification requirements | +1 |
| Has constraints/backward compatibility | +1 |
| Cross-component/cross-module | +1 |
| May span sessions | +1 |
| Involves migration/architecture refactor | +1 |

**Scoring**: 0-1 → `light`, 2-3 → `standard`, 4+ → `deep`. When uncertain, default to `standard`.

## Mode Behaviors

| Behavior | light | standard | deep |
|----------|-------|----------|------|
| Stage flow | clarify→execute→done | All 5 stages | All 5 stages |
| Plan review | None (execute directly) | User confirms then execute | User confirms + step-by-step review |
| Auto checkpoint | Stage transitions only | Stage transitions + key steps | Stage transitions + every step |
| Verification | Simple check | Verification checklist | Strict verification gate |

**light mode shortcut**: In light mode, skip the `plan` and `verify` stages entirely. Go clarify→execute→done. Only checkpoint when transitioning between stages.

## Core Loop

After activation, auto-drive runs this loop:

```
1. Read state.json → determine current_stage and next_action
2. If next_action is clear → execute it immediately
3. If user decision is needed → ask (see Decision Matrix below)
4. After completing action → update state.json:
   - Move completed item from pending → completed
   - Update next_action
   - Update updated_at
5. If milestone reached → auto-checkpoint (see Milestone Rules)
6. If stage complete → advance stage (see Stage Progression)
7. Go to step 2
```

## Stage Auto-Progression Rules

| Stage | Auto-advance condition | Ask user |
|-------|----------------------|----------|
| clarify | Goal clear, scope defined, constraints collected | Goal is ambiguous |
| plan | Approach decided, steps listed | Multiple approaches with major trade-offs |
| execute | All planned steps completed | Unexpected complexity requiring plan change |
| verify | All verification items passed | Verification failure needs decision |
| done | Auto-mark complete | Never |

**Light mode**: clarify auto-advances when the user's request is already clear from init. No need to re-confirm.

## Decision Point Matrix

| Decision Point | Ask User? | Reason |
|---------------|-----------|--------|
| Goal unclear | YES | Wrong direction = total loss |
| Multiple approaches with major trade-offs | YES | Architecture decisions belong to user |
| Unexpected complexity discovered | YES | Scope change needs approval |
| Verification failure | YES | User decides fix vs accept |
| All other situations | NO | Auto-drive maintains momentum |

When you ask the user, be specific about the decision and present clear options. Then resume auto-drive immediately after the decision.

## Milestone Checkpoint Rules

Auto-checkpoint at these milestones (no user action needed):

- **Stage transitions** (all modes)
- **Key step completion** in standard mode (e.g., "API design complete", "database schema finalized")
- **Every step** in deep mode
- **Before any risky operation** (e.g., large refactoring, migration)

To auto-checkpoint:
1. Call `bash "${CLAUDE_PLUGIN_ROOT}/scripts/write-checkpoint.sh"` to get timestamp and file path
2. Use the Write tool to create the checkpoint JSON file at the returned path
3. Update `state.json`: set `last_checkpoint` to the new checkpoint ID, update `updated_at`

## Multi-Task Switching

### Detecting Task Switch

When the user describes work unrelated to the current task:
1. Auto-checkpoint current task
2. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/stash-task.sh save"` to move current task to stash
3. Execute `/justenough:init` for the new task
4. Begin working on the new task

### Task Completion with Stashed Tasks

When the current task reaches `done` and there are stashed tasks:
1. Inform user: "Task completed. Stashed task(s) available: [list]"
2. Ask if they want to resume a stashed task
3. If yes → run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/stash-task.sh pop <task_id>"` and continue

### Explicit Switch

When user says "switch to task X" or "go back to task Y":
1. Auto-checkpoint current task
2. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/stash-task.sh save"` to stash current task
3. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/stash-task.sh pop <target_id>"` to restore target task
4. Read restored `state.json` and continue auto-drive

## State Updates

After every action, update `state.json` using the Edit tool:

- Move completed items: `stages.<stage>.pending` → `stages.<stage>.completed`
- Update `stages.<stage>.summary` with progress
- Update `next_action` with the immediate next step
- Update `updated_at` with current ISO-8601 timestamp
- Update `last_checkpoint` when a checkpoint is created

When advancing stages:
- Set `current_stage` to the new stage
- Update `next_action` to the first action of the new stage

## Context Loss Prevention

If context is compacted or session is interrupted:
1. The session-start hook injects key context (title, mode, stage, next_action)
2. The AUTO-DRIVE directive tells Claude to proceed with `next_action`
3. Only use `/justenough:resume` for full context rebuild when needed

## Migration from v0.1

If `.just-enough/` has `task_state.json` but no `state.json`:
1. Read `task_state.json` + `stage_state.json`
2. Merge into `state.json` with the new schema
3. Mode mapping: complex→standard, verification→deep, environment→standard
4. Copy stage_state fields into `stages` object
5. Mark `version: "0.2"`
6. Old files are preserved but all subsequent operations use `state.json`
