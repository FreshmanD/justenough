---
name: verification-memory
description: "Use when entering the verify stage, creating a checkpoint, or resuming a task — ensures verification requirements from state.json are NOT forgotten. Syncs requirements between knowledge/rules.md and state.json verification field. Critical: never mark a task done without checking all verification requirements."
---

# Verification Memory (v0.2)

Preserve and re-inject verification requirements so they are not lost across stages, compactions, or sessions.

## What Changed in v0.2

Verification requirements now live in two places:
1. **`state.json` `verification` array** — structured: `[{requirement, status}]`
2. **`knowledge/rules.md`** — human-readable markdown checklist

These are kept in sync. The structured `verification` array is the source of truth for automated checks; the markdown file is the source of truth for human review.

## Storing Verification Requirements

When verification requirements are identified:

1. Add to `state.json` `verification` array:
   ```json
   { "requirement": "All existing tests must pass", "status": "pending" }
   ```

2. Add to `.just-enough/knowledge/rules.md` under `## Verification Requirements`:
   ```markdown
   ## Verification Requirements
   - [ ] All existing tests must pass
   ```

3. Both formats must be kept in sync.

## Re-injecting Verification Requirements

When resuming or entering the verify stage:

1. Read `state.json` `verification` array
2. Read `knowledge/rules.md` verification section
3. If they're out of sync, reconcile:
   - Items in `verification` but not in rules.md → add to rules.md
   - Items in rules.md but not in `verification` → add to `verification` with `status: "pending"`
4. Present all requirements to ensure they are not forgotten

## At Checkpoint Time

When creating a checkpoint:
1. Copy the current `verification` array from `state.json` into the checkpoint's `verification` field
2. This creates a snapshot of verification state at checkpoint time

## At Verify Stage

When entering the verify stage:

1. Read all verification requirements from `state.json`
2. Present them as a checklist with current status
3. Systematically verify each requirement:
   - Run tests, check behavior, validate output
   - Update `status` to `"passed"` or `"failed"` in `state.json`
   - Update corresponding checkbox in `knowledge/rules.md`
4. If any fail, consult user (auto-drive decision point)
5. Only mark task as done when ALL requirements are `"passed"`

## Sync Algorithm

```
for each item in state.json.verification:
  if no matching checkbox in rules.md:
    add "- [ ] <requirement>" to rules.md

for each checkbox in rules.md verification section:
  if no matching item in state.json.verification:
    add { requirement: "<text>", status: "pending" } to state.json.verification

for each item in state.json.verification where status == "passed":
  ensure matching checkbox in rules.md is "- [x]"
```

## Key Principles

1. **Write early**: Capture verification requirements as soon as they are identified
2. **Sync always**: Keep state.json and rules.md in sync
3. **Re-inject on resume**: Always remind about verification requirements when resuming
4. **Check before done**: Never mark a task complete without verifying ALL requirements
5. **Structured status**: Use the three-state system (pending/passed/failed) for clear tracking
