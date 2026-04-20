---
name: lifecycle
description: "Use when ending a JustEnough task — handles pause, done, and cancel lifecycle transitions. Replaces the separate done and pause skills with a unified lifecycle handler."
---

# Task Lifecycle

Unified handler for task lifecycle endpoints: pause, done, and cancel.

## Pause

Use when:
- Temporarily stopping work
- Switching to another task (auto-drive handles this via stash)
- Context is getting full and you want to preserve state
- User explicitly says to pause or stop

### Steps

1. **Auto-checkpoint**: Create a checkpoint with current progress summary
2. **Update state.json**:
   - Set `status` to `paused`
   - Update `updated_at`
3. **Confirm**:
   ```
   Task paused!
     Task: <title>
     Stage: <current_stage> | Mode: <mode>
     Checkpoint: <checkpoint_id>
     Next Action: <next_action>

   Use /justenough:resume to continue later.
   ```

## Done

Use when:
- All work is finished and verified
- All verification requirements have been satisfied
- User says the task is done
- At end of verify stage when everything passes

### Steps

1. **Check verification**: Read `state.json` `verification` array. Confirm each item has `status: "passed"`. If any are pending or failed, warn the user before proceeding.

2. **Create final checkpoint**: Save a completion checkpoint with a comprehensive summary of what was accomplished.

3. **Update state.json**:
   - Set `status` to `completed`
   - Set `current_stage` to `done`
   - Set `stages.done.summary` to completion summary
   - Update `updated_at`
   - Set `next_action` to ""

4. **Check for stashed tasks**: If `.just-enough/stash/` has tasks, inform the user:
   ```
   Task completed!
     Task: <title>
     Verification: All <count> requirements passed

   Stashed task(s) available:
     <task_id> — <title> (stage: <stage>)

   Use /justenough:switch <task_id> to resume a stashed task.
   ```

5. **If no stashed tasks**:
   ```
   Task completed!
     Task: <title>
     Verification: All <count> requirements passed

   Start a new task with /justenough:init
   ```

## Cancel

Use when:
- User wants to abandon the task without saving
- Task is no longer relevant

### Steps

1. **Update state.json**:
   - Set `status` to `cancelled`
   - Update `updated_at`
2. **No checkpoint** — cancelled tasks don't get saved
3. **Confirm**:
   ```
   Task cancelled.
     Task: <title>

   The runtime directory is preserved. Start fresh with /justenough:init or clean up manually.
   ```

## Important Notes

- **Never mark done without verification check**: Always confirm all verification requirements are passed
- **Pause vs stash**: Pause keeps the task in active position; stash (via auto-drive) moves it to `stash/` for multi-task support
- **Cancelled tasks preserve state.json**: The file remains for audit purposes but status is `cancelled`
