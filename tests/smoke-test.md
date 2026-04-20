# Smoke Test — JustEnough Plugin

## Purpose

Verify that the JustEnough plugin is correctly installed and its basic functions work.

## Prerequisites

- JustEnough plugin is installed in Claude Code
- Working directory is a project directory

## Test Cases

### TC-01: Plugin is recognized

**Steps:**
1. Start Claude Code in a project directory
2. Check available commands — `/just-enough:init`, `/just-enough:status`, `/just-enough:checkpoint`, `/just-enough:resume` should appear

**Expected:**
- All 4 commands are available
- Skills are discoverable (using-just-enough, task-triage, rebuild-context, verification-memory)

**Result:** [ ] Pass [ ] Fail

---

### TC-02: init-runtime.sh creates directory structure

**Steps:**
1. Run: `bash /path/to/just-enough/scripts/init-runtime.sh`
2. Check created files and directories

**Expected:**
```
.just-enough/
├── checkpoints/     (directory exists)
├── knowledge/
│   └── rules.md     (exists with template content)
├── history/
│   └── actions.jsonl (exists, empty)
└── artifacts/
    └── manifest.json (exists, contains [])
```

**Result:** [ ] Pass [ ] Fail

---

### TC-03: init-runtime.sh rejects re-initialization

**Steps:**
1. With `.just-enough/` already existing
2. Run: `bash /path/to/just-enough/scripts/init-runtime.sh`

**Expected:**
- Script exits with error
- Error message indicates `.just-enough/` already exists
- No files are overwritten

**Result:** [ ] Pass [ ] Fail

---

### TC-04: task_state.json can be written and read

**Steps:**
1. Write a valid task_state.json to `.just-enough/`
2. Run: `bash /path/to/just-enough/scripts/read-state.sh task`

**Expected:**
- Output contains the task state content
- All fields are present and correctly formatted

**Result:** [ ] Pass [ ] Fail

---

### TC-05: stage_state.json can be written and read

**Steps:**
1. Write a valid stage_state.json to `.just-enough/`
2. Run: `bash /path/to/just-enough/scripts/read-state.sh stage`

**Expected:**
- Output contains the stage state content
- All fields are present and correctly formatted

**Result:** [ ] Pass [ ] Fail

---

### TC-06: Checkpoint can be created

**Steps:**
1. With valid task_state.json and stage_state.json in `.just-enough/`
2. Run: `bash /path/to/just-enough/scripts/write-checkpoint.sh "Test summary" "Test next action"`
3. Check `.just-enough/checkpoints/` for the new file

**Expected:**
- A checkpoint file `cp-<timestamp>.json` exists
- File contains: checkpoint_id, task_id, stage, summary, next_action, verification_requirements, timestamp
- History log has a new entry

**Result:** [ ] Pass [ ] Fail

---

### TC-07: status.sh displays correct info

**Steps:**
1. With valid state files and at least one checkpoint
2. Run: `bash /path/to/just-enough/scripts/status.sh`

**Expected:**
- Output shows task title, mode, status, stage
- Output shows stage summary and next action
- Output shows checkpoint count

**Result:** [ ] Pass [ ] Fail

---

### TC-08: rebuild-context.sh produces summary

**Steps:**
1. With valid state files and at least one checkpoint
2. Run: `bash /path/to/just-enough/scripts/rebuild-context.sh`

**Expected:**
- Output includes task identity (title, mode, status, stage, goal)
- Output includes progress summary
- Output includes latest checkpoint info
- Output includes knowledge/rules content

**Result:** [ ] Pass [ ] Fail

---

### TC-09: SessionStart hook detects existing runtime

**Steps:**
1. With `.just-enough/` present in project directory
2. Run: `bash /path/to/just-enough/hooks/session-start.sh`

**Expected:**
- Output is valid JSON
- Contains hookSpecificOutput with additionalContext
- Message mentions resume command

**Result:** [ ] Pass [ ] Fail

---

### TC-10: SessionStart hook is silent when no runtime exists

**Steps:**
1. Without `.just-enough/` in project directory
2. Run: `bash /path/to/just-enough/hooks/session-start.sh`

**Expected:**
- No output (script exits silently)

**Result:** [ ] Pass [ ] Fail
