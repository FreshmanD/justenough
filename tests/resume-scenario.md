# Resume Scenario Test — JustEnough Plugin

## Purpose

Verify that the full init → checkpoint → interrupt → resume cycle works correctly.

## Scenario

Simulate a complex task lifecycle:
1. Initialize a task
2. Do some work (update stage state)
3. Create a checkpoint
4. Simulate interruption (clear conversation context)
5. Resume from checkpoint

## Test Steps

### Step 1: Initialize Task

**Action:**
```
/just-enough:init
```

**Input:**
- Title: "Refactor user authentication module"
- Mode: complex
- Goal: "Refactor the auth module to support OAuth2 while maintaining backward compatibility with existing sessions"
- Constraints: ["All existing tests must pass", "No downtime during migration", "API backward compatible"]

**Verify:**
- [ ] `.just-enough/` directory exists
- [ ] `task_state.json` has correct title, mode, goal, constraints
- [ ] `stage_state.json` has stage="clarify"
- [ ] `knowledge/rules.md` exists with constraints listed

---

### Step 2: Progress Through Clarify Stage

**Action:** (Simulate Claude updating state)

Update `.just-enough/stage_state.json`:
```json
{
  "stage": "clarify",
  "completed": [
    "Identified current auth implementation",
    "Mapped all API endpoints using auth",
    "Defined OAuth2 integration scope"
  ],
  "pending": [
    "Confirm backward compatibility requirements with team"
  ],
  "summary": "Clarification mostly complete. OAuth2 scope defined, existing implementation mapped.",
  "next_action": "Confirm backward compatibility requirements, then transition to plan stage",
  "updated_at": "<timestamp>"
}
```

**Verify:**
- [ ] Stage state reflects completed items
- [ ] Summary is informative

---

### Step 3: Create First Checkpoint

**Action:**
```
/just-enough:checkpoint
```

**Verify:**
- [ ] Checkpoint file exists in `.just-enough/checkpoints/`
- [ ] Checkpoint contains: task_id, stage="clarify", summary, next_action
- [ ] Checkpoint includes verification requirements
- [ ] History log has a new entry

---

### Step 4: Transition to Plan Stage

Update `task_state.json`: current_stage → "plan"
Update `stage_state.json`:
```json
{
  "stage": "plan",
  "completed": [
    "Defined OAuth2 provider integration approach",
    "Designed session migration strategy"
  ],
  "pending": [
    "Plan database schema changes",
    "Define migration rollback plan"
  ],
  "summary": "Plan stage in progress. OAuth2 approach defined, session migration designed.",
  "next_action": "Plan database schema changes for OAuth2 tokens",
  "updated_at": "<timestamp>"
}
```

---

### Step 5: Create Second Checkpoint

**Action:**
```
/just-enough:checkpoint
```

**Verify:**
- [ ] Second checkpoint file exists
- [ ] Checkpoint stage="plan"
- [ ] Two checkpoints now exist in `.just-enough/checkpoints/`

---

### Step 6: Simulate Interruption

**Action:** Imagine the session ended. Start a "new session."

**Verify context loss:**
- [ ] Pretend you don't know what task is being worked on
- [ ] Pretend you don't know the constraints or verification requirements

---

### Step 7: Resume

**Action:**
```
/just-enough:resume
```

**Verify the resumed context includes:**
- [ ] Task identity: "Refactor user authentication module"
- [ ] Goal: OAuth2 with backward compatibility
- [ ] Current stage: plan
- [ ] What's been completed (both clarify and plan items)
- [ ] What's pending
- [ ] Constraints: All existing tests must pass, No downtime, API backward compatible
- [ ] Verification requirements are NOT forgotten
- [ ] Next action: Plan database schema changes

---

### Step 8: Verify State Consistency

**After resume, check:**
- [ ] `task_state.json` status is "active"
- [ ] `task_state.json` updated_at has been refreshed
- [ ] History log shows the resume action
- [ ] All previous checkpoints are still intact

---

## Success Criteria

The resume scenario passes if:
1. After resume, Claude has enough context to continue without asking the user to re-explain the task
2. All verification requirements and constraints are preserved
3. The "next action" from the checkpoint is correctly identified
4. No state is lost or corrupted during the cycle
