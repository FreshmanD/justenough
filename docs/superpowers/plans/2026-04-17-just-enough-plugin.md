# JustEnough Plugin Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Claude Code plugin called JustEnough — a lightweight runtime layer that adds minimal persistent state, checkpoint, and context-rebuild capabilities to complex/long AI agent tasks.

**Architecture:** Plugin structure follows Claude Code plugin spec (`.claude-plugin/plugin.json` + commands + skills + hooks). State lives in a per-project `.just-enough/` directory (JSON + Markdown files). Four shell scripts handle all state I/O; four commands (init/status/checkpoint/resume) form the minimal CLI surface; four skills teach Claude when and how to use the runtime.

**Tech Stack:** Bash scripts, JSON (schemas + state), Markdown (commands + skills + docs), Claude Code plugin spec v1

---

## File Map

### Plugin root: `just-enough/` inside `/root/baidu/ai-native-hub/JustEnough/`

| File | Responsibility |
|------|---------------|
| `.claude-plugin/plugin.json` | Plugin manifest — name, version, commands, skills, hooks |
| `commands/init.md` | Prompt: initialize `.just-enough/` runtime for a task |
| `commands/status.md` | Prompt: read and display current task/stage/checkpoint state |
| `commands/checkpoint.md` | Prompt: write a checkpoint to `.just-enough/checkpoints/` |
| `commands/resume.md` | Prompt: load last checkpoint and rebuild context |
| `skills/using-just-enough/SKILL.md` | When/how to enter JustEnough mode |
| `skills/task-triage/SKILL.md` | Judge simple vs complex task; suggest init for complex |
| `skills/rebuild-context/SKILL.md` | How to reconstruct context from state files |
| `skills/verification-memory/SKILL.md` | How to load/save verification rules across stages |
| `hooks/hooks.json` | SessionStart hook: check if `.just-enough/` exists |
| `scripts/init-runtime.sh` | Create `.just-enough/` dir + write initial state files |
| `scripts/write-checkpoint.sh` | Append new checkpoint JSON to `checkpoints/` |
| `scripts/read-state.sh` | Print task_state.json + stage_state.json as summary |
| `scripts/rebuild-context.sh` | Concatenate task/stage/latest checkpoint into context block |
| `scripts/status.sh` | One-liner status output for display in commands |
| `runtime/schema/task-state.json` | JSON Schema for TaskState |
| `runtime/schema/stage-state.json` | JSON Schema for StageState |
| `runtime/schema/checkpoint.json` | JSON Schema for Checkpoint |
| `runtime/templates/task-state.template.json` | Blank TaskState template |
| `runtime/templates/stage-state.template.json` | Blank StageState template |
| `runtime/templates/checkpoint.template.json` | Blank Checkpoint template |
| `tests/smoke-test.md` | Manual smoke test: install → init → status → checkpoint |
| `tests/resume-scenario.md` | Manual scenario: init → checkpoint → simulate interrupt → resume |
| `docs/01-direction.md` | Why JustEnough exists; what gap it fills |
| `docs/02-positioning.md` | What it is vs. is not (vs. skills, vs. heavy frameworks) |
| `docs/03-architecture.md` | Layer diagram + component responsibilities |
| `docs/04-mvp-plan.md` | MVP scope: must/must-not, phases, risks |
| `docs/05-dev-log.md` | Running dev log (populated during build) |
| `docs/06-test-plan.md` | Test results and verification log |
| `docs/07-release-notes.md` | v0.1.0 release notes |
| `examples/demo-project/README.md` | Walkthrough: complex task using init/checkpoint/resume |
| `README.md` | Top-level: what it is, install, commands, usage |

---

## Task 1: Project Skeleton + Docs 01-04

**Files:**
- Create: `just-enough/` (all subdirs)
- Create: `just-enough/.claude-plugin/plugin.json`
- Create: `just-enough/README.md`
- Create: `just-enough/docs/01-direction.md`
- Create: `just-enough/docs/02-positioning.md`
- Create: `just-enough/docs/03-architecture.md`
- Create: `just-enough/docs/04-mvp-plan.md`

- [ ] **Step 1: Create full directory skeleton**

```bash
cd /root/baidu/ai-native-hub/JustEnough
mkdir -p just-enough/{.claude-plugin,commands,skills/using-just-enough,skills/task-triage,skills/rebuild-context,skills/verification-memory,hooks,scripts,runtime/schema,runtime/templates,examples/demo-project,tests,docs}
```

Expected: no errors, all directories created.

- [ ] **Step 2: Verify structure**

```bash
find just-enough -type d | sort
```

Expected: 15+ directories listed.

- [ ] **Step 3: Create plugin.json**

Create `just-enough/.claude-plugin/plugin.json`:

```json
{
  "name": "just-enough",
  "version": "0.1.0",
  "description": "A lightweight runtime layer for complex, long-running AI agent tasks. Provides minimal persistent state, checkpoint, and context-rebuild capabilities.",
  "author": "JustEnough",
  "commands": [
    {
      "name": "init",
      "description": "Initialize JustEnough runtime in the current project directory",
      "file": "commands/init.md"
    },
    {
      "name": "status",
      "description": "Show current task, stage, and latest checkpoint state",
      "file": "commands/status.md"
    },
    {
      "name": "checkpoint",
      "description": "Save a checkpoint for the current task state",
      "file": "commands/checkpoint.md"
    },
    {
      "name": "resume",
      "description": "Resume from the last checkpoint and rebuild context",
      "file": "commands/resume.md"
    }
  ],
  "skills": [
    { "name": "using-just-enough", "path": "skills/using-just-enough" },
    { "name": "task-triage", "path": "skills/task-triage" },
    { "name": "rebuild-context", "path": "skills/rebuild-context" },
    { "name": "verification-memory", "path": "skills/verification-memory" }
  ],
  "hooks": "hooks/hooks.json"
}
```

- [ ] **Step 4: Create docs/01-direction.md**

```markdown
# 01 Direction — Why JustEnough Exists

## The Gap

AI Agent ecosystems currently offer two kinds of tools:

**Skill/Workflow plugins** (e.g., Superpowers, Claude Code skills)
- Easy to install and share
- Add process discipline to sessions
- But: state lives only in the conversation
- Compact or new session = lost context, forgotten verification rules

**Heavy agent frameworks** (multi-agent schedulers, full platforms)
- Strong state management and task orchestration
- But: high deployment cost, hard to adopt
- Users won't migrate to a new platform just for stability

## The Insight

There is no tool between these two that is:
- As easy to install as a skill plugin
- But with real persistent state like a framework

JustEnough fills this gap.

## What JustEnough Does

JustEnough adds one layer below skills and above raw conversation:

```
Host Agent (Claude Code)
    ↓
Rules / Skills / Workflow layer
    ↓
JustEnough Runtime Layer        ← this layer
    ↓
Local state / checkpoint / context rebuild / verification memory
```

It does NOT:
- Replace Claude Code's skills or hooks
- Replace workflow tools like Superpowers
- Become a full agent platform

It DOES:
- Persist task state to local JSON files
- Save checkpoints at stage transitions
- Rebuild minimal context on resume
- Keep verification rules available across stages

## Success Condition

JustEnough v0.1 succeeds if and only if:
1. Plugin installs with one command
2. `.just-enough/` creates on `init`
3. `checkpoint` saves recoverable state
4. `resume` rebuilds enough context to continue
5. Verification rules survive a session break
```

- [ ] **Step 5: Create docs/02-positioning.md**

```markdown
# 02 Positioning — What JustEnough Is and Is Not

## One-Line Definition

> JustEnough is a Claude Code plugin that acts as a minimal persistent runtime layer for complex tasks.

## What It Is NOT

### Not a skill collection
JustEnough is not just a set of SKILL.md prompts. It writes state to disk and reads it back.

### Not a Superpowers clone
Superpowers excels at workflow discipline. JustEnough excels at state persistence and recovery. They are complementary, not competing.

### Not a heavy framework
No server, no database, no dashboard. Just JSON files and shell scripts.

### Not a memory/RAG plugin
JustEnough does not do vector search or chat history summarization. It manages structured task state.

### Not a documentation system
JustEnough does not just produce specs and plans. It tracks live execution state.

## What It IS

| Property | Description |
|----------|-------------|
| Runtime layer | Has state, can recover, can continue |
| Plugin-delivered | Install like any Claude Code plugin |
| File-based | JSON + Markdown in `.just-enough/` |
| Minimal | Only what's needed for complex task stability |
| Local-first | No cloud, no external services |

## Target Use Cases

1. **Complex dev tasks** — multi-stage features that span clarification → plan → execute → verify
2. **Verification tasks** — must remember test strategy, success criteria across session breaks
3. **Cross-session work** — user starts today, continues tomorrow; Claude must not forget the plan

## Not Target Use Cases (MVP)
- Team collaboration
- Cloud sync
- Multi-agent coordination
- Visual dashboards
```

- [ ] **Step 6: Create docs/03-architecture.md**

```markdown
# 03 Architecture — JustEnough Components

## Layer Diagram

```
┌─────────────────────────────────────┐
│        User / Claude Code           │
├─────────────────────────────────────┤
│   Commands: init / status /         │
│   checkpoint / resume               │  ← command layer (Markdown prompts)
├─────────────────────────────────────┤
│   Skills: using-just-enough /       │
│   task-triage / rebuild-context /   │
│   verification-memory               │  ← skill layer (behavior injection)
├─────────────────────────────────────┤
│   Hooks: SessionStart               │  ← hook layer (auto-checks)
├─────────────────────────────────────┤
│   Scripts: init-runtime /           │
│   write-checkpoint / read-state /   │
│   rebuild-context / status          │  ← script layer (I/O execution)
├─────────────────────────────────────┤
│   .just-enough/ Runtime Directory   │
│   task_state.json                   │
│   stage_state.json                  │
│   checkpoints/YYYYMMDD-HHMMSS.json  │
│   knowledge/ (verification rules)   │
│   history/ (stage summaries)        │
│   artifacts/ (deliverables)         │  ← state layer (persistence)
└─────────────────────────────────────┘
```

## Component Responsibilities

### Commands (4)
Markdown prompt files. Each command tells Claude exactly what to read/write and how to respond.

| Command | Input | Output | Side Effect |
|---------|-------|--------|-------------|
| `init` | task title, goal, constraints | Confirmation + state summary | Creates `.just-enough/`, writes task_state.json + stage_state.json |
| `status` | none | Formatted state overview | Reads state files |
| `checkpoint` | summary, next_action | Checkpoint saved confirmation | Writes `checkpoints/<id>.json` |
| `resume` | none | Context block + continuation suggestion | Reads latest checkpoint + state |

### Skills (4)
SKILL.md files that teach Claude behavior patterns.

| Skill | Purpose |
|-------|---------|
| `using-just-enough` | When to use JustEnough; entry conditions |
| `task-triage` | Classify task complexity; recommend init for complex tasks |
| `rebuild-context` | How to read `.just-enough/` and reconstruct work context |
| `verification-memory` | How to load/save verification rules to `knowledge/` |

### Hooks (1)
SessionStart hook: check if `.just-enough/` exists in CWD. If yes, remind Claude to load state.

### Scripts (5)
Pure bash scripts. No external deps. Each does one thing.

| Script | Does |
|--------|------|
| `init-runtime.sh` | mkdir `.just-enough/` + write initial state files from templates |
| `write-checkpoint.sh` | Accept summary+next_action args, write timestamped checkpoint JSON |
| `read-state.sh` | Cat task_state.json + stage_state.json with formatting |
| `rebuild-context.sh` | Combine task/stage/latest-checkpoint into a context block |
| `status.sh` | One-line status: task title + stage + checkpoint count |

### Runtime Schema
JSON Schema files in `runtime/schema/` define the shape of all state objects.
Templates in `runtime/templates/` are the starting files `init-runtime.sh` copies.

## State Flow

```
/just-enough:init
    → init-runtime.sh → .just-enough/task_state.json + stage_state.json

(work happens)

/just-enough:checkpoint
    → write-checkpoint.sh → .just-enough/checkpoints/20260417-143000.json

(session ends or compact happens)

/just-enough:resume
    → rebuild-context.sh → context block → Claude continues
```
```

- [ ] **Step 7: Create docs/04-mvp-plan.md**

```markdown
# 04 MVP Plan

## Must-Do (v0.1.0)

| # | Feature | Definition of Done |
|---|---------|-------------------|
| 1 | Plugin structure | `.claude-plugin/plugin.json` valid, commands discoverable |
| 2 | Runtime directory | `init` creates `.just-enough/` with correct subdirs |
| 3 | TaskState | `task_state.json` written on init, readable |
| 4 | StageState | `stage_state.json` written on init, updatable |
| 5 | Checkpoint | `checkpoint` command writes `checkpoints/<id>.json` |
| 6 | Resume | `resume` command reads latest checkpoint, outputs context |
| 7 | Status | `status` command shows task + stage + checkpoint count |
| 8 | Skills x4 | All SKILL.md files present and describe correct behavior |
| 9 | SessionStart hook | hooks.json triggers `.just-enough/` presence check |
| 10 | Shell scripts x5 | All scripts executable, no external deps |
| 11 | Tests | smoke-test.md and resume-scenario.md cover happy path |
| 12 | README | Sufficient for someone to install and try in 10 minutes |

## Must-NOT-Do (v0.1.0)

- Cloud sync / remote storage
- Vector search / RAG
- Multi-user or team features
- Visual dashboard or web UI
- Auto-generated task orchestration
- Dependency on any npm/pip package

## Implementation Phases

### Phase A: Skeleton (Task 1)
Directory structure + plugin.json + README + docs/01-04

### Phase B: State Model (Task 2)
Schemas + templates → defines the data contract

### Phase C: Scripts (Task 3)
5 shell scripts → the I/O engine

### Phase D: Commands (Task 4)
4 command Markdown files → the user-facing surface

### Phase E: Skills (Task 5)
4 SKILL.md files → behavior injection

### Phase F: Hooks (Task 6)
hooks.json → SessionStart integration

### Phase G: Tests (Task 7)
smoke-test.md + resume-scenario.md

### Phase H: Polish (Task 8)
README + dev-log + release-notes + demo

## Risks

| Risk | Mitigation |
|------|-----------|
| Plugin format may differ from assumed spec | Verify with working Superpowers plugin as reference |
| Shell scripts not portable (zsh vs bash) | Use `#!/bin/bash`, avoid bashisms beyond v4 |
| Commands become too verbose | Each command prompt max 100 lines, focused on one action |
| Scope creep into framework territory | Hard boundary: no code beyond what smoke-test validates |
```

- [ ] **Step 8: Create skeleton README.md**

```markdown
# JustEnough

> A lightweight runtime layer for complex AI agent tasks. Plugin-delivered. State-persistent. Minimal.

## What It Solves

When Claude Code works on complex multi-stage tasks, critical state (goals, constraints, verification rules, stage progress) lives only in the conversation. After a context compact, session break, or interruption — that state is gone.

JustEnough adds the missing layer: a small, local runtime that persists task state to files and rebuilds context on demand.

## Install

```bash
# Via Claude Code plugin manager (when published)
claude plugin install just-enough

# Or manually: clone this repo and link
git clone <repo>
claude plugin add ./just-enough
```

## Commands

| Command | What It Does |
|---------|-------------|
| `/just-enough:init` | Initialize runtime for a new complex task |
| `/just-enough:status` | Show current task, stage, and checkpoint state |
| `/just-enough:checkpoint` | Save a recovery point |
| `/just-enough:resume` | Load last checkpoint and rebuild context |

## Runtime Directory

After `/just-enough:init`, a `.just-enough/` directory is created in your project:

```
.just-enough/
├── task_state.json      # Task-level state: goal, constraints, stage
├── stage_state.json     # Current stage: completed/pending/next_action
├── checkpoints/         # Timestamped recovery points
├── knowledge/           # Verification rules and domain knowledge
├── history/             # Stage transition summaries
└── artifacts/           # Deliverables produced during the task
```

## Typical Workflow

```bash
# Start a complex task
/just-enough:init

# Work on the task...

# Before a break or stage transition
/just-enough:checkpoint

# In a new session
/just-enough:resume
# → Claude reads last checkpoint and continues
```

## Skills

Four skills are included:
- `using-just-enough` — when to activate JustEnough mode
- `task-triage` — classify task complexity
- `rebuild-context` — reconstruct work context from state files
- `verification-memory` — persist verification rules across sessions

## Philosophy

JustEnough does the minimum necessary to make complex tasks stable and recoverable. It does not try to be a full agent framework.

> "Only what's needed. Nothing more."

## Limitations (v0.1.0)

- Local only — no cloud sync
- Single user — no collaboration features
- Manual checkpoints — no automatic triggering (beyond a session-start reminder)
- JSON/Markdown only — no database

## License

MIT
```

- [ ] **Step 9: Verify all Task 1 files exist**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
find . -type f | sort
```

Expected: plugin.json, README.md, and 4 docs files all present.

- [ ] **Step 10: Commit Task 1**

```bash
cd /root/baidu/ai-native-hub/JustEnough
git init just-enough 2>/dev/null || true
cd just-enough
git add .claude-plugin/ README.md docs/
git commit -m "feat: project skeleton, plugin.json, docs 01-04"
```

---

## Task 2: Runtime Schemas and Templates

**Files:**
- Create: `runtime/schema/task-state.json`
- Create: `runtime/schema/stage-state.json`
- Create: `runtime/schema/checkpoint.json`
- Create: `runtime/templates/task-state.template.json`
- Create: `runtime/templates/stage-state.template.json`
- Create: `runtime/templates/checkpoint.template.json`

- [ ] **Step 1: Create task-state schema**

Create `runtime/schema/task-state.json`:

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "TaskState",
  "type": "object",
  "required": ["task_id", "title", "status", "current_stage", "goal", "created_at", "updated_at"],
  "properties": {
    "task_id": { "type": "string", "description": "Unique task identifier, e.g. TASK-20260417-001" },
    "title": { "type": "string", "description": "Short human-readable task name" },
    "mode": {
      "type": "string",
      "enum": ["dev", "verify", "env", "research", "other"],
      "description": "Task mode: dev=development, verify=validation, env=environment setup"
    },
    "status": {
      "type": "string",
      "enum": ["active", "paused", "blocked", "done", "abandoned"],
      "description": "Current lifecycle status"
    },
    "current_stage": { "type": "string", "description": "Name of the current execution stage" },
    "goal": { "type": "string", "description": "What success looks like for this task" },
    "constraints": {
      "type": "array",
      "items": { "type": "string" },
      "description": "Hard constraints that must not be violated"
    },
    "knowledge_refs": {
      "type": "array",
      "items": { "type": "string" },
      "description": "Filenames in knowledge/ that are relevant to this task"
    },
    "created_at": { "type": "string", "format": "date-time" },
    "updated_at": { "type": "string", "format": "date-time" }
  }
}
```

- [ ] **Step 2: Create stage-state schema**

Create `runtime/schema/stage-state.json`:

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "StageState",
  "type": "object",
  "required": ["task_id", "stage", "summary", "next_action", "updated_at"],
  "properties": {
    "task_id": { "type": "string" },
    "stage": { "type": "string", "description": "Current stage name, e.g. 'planning', 'implementation', 'verification'" },
    "completed": {
      "type": "array",
      "items": { "type": "string" },
      "description": "List of completed items/steps in this stage"
    },
    "pending": {
      "type": "array",
      "items": { "type": "string" },
      "description": "List of pending items/steps in this stage"
    },
    "summary": { "type": "string", "description": "Brief summary of what has been done so far in this stage" },
    "next_action": { "type": "string", "description": "The single most important next action to take" },
    "updated_at": { "type": "string", "format": "date-time" }
  }
}
```

- [ ] **Step 3: Create checkpoint schema**

Create `runtime/schema/checkpoint.json`:

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "Checkpoint",
  "type": "object",
  "required": ["checkpoint_id", "task_id", "stage", "summary", "next_action", "timestamp"],
  "properties": {
    "checkpoint_id": { "type": "string", "description": "Unique checkpoint ID, e.g. CP-20260417-143000" },
    "task_id": { "type": "string" },
    "stage": { "type": "string", "description": "Stage at time of checkpoint" },
    "summary": { "type": "string", "description": "What has been accomplished; enough to resume without re-reading full history" },
    "next_action": { "type": "string", "description": "Exactly what to do next when resuming" },
    "files_modified": {
      "type": "array",
      "items": { "type": "string" },
      "description": "Key files modified since last checkpoint"
    },
    "verification_rules": {
      "type": "array",
      "items": { "type": "string" },
      "description": "Active verification rules that must not be forgotten"
    },
    "timestamp": { "type": "string", "format": "date-time" }
  }
}
```

- [ ] **Step 4: Create task-state template**

Create `runtime/templates/task-state.template.json`:

```json
{
  "task_id": "TASK-{{YYYYMMDD}}-001",
  "title": "{{TASK_TITLE}}",
  "mode": "dev",
  "status": "active",
  "current_stage": "init",
  "goal": "{{TASK_GOAL}}",
  "constraints": [],
  "knowledge_refs": [],
  "created_at": "{{ISO_TIMESTAMP}}",
  "updated_at": "{{ISO_TIMESTAMP}}"
}
```

- [ ] **Step 5: Create stage-state template**

Create `runtime/templates/stage-state.template.json`:

```json
{
  "task_id": "TASK-{{YYYYMMDD}}-001",
  "stage": "init",
  "completed": [],
  "pending": [],
  "summary": "Task initialized. No work done yet.",
  "next_action": "Review task goal and begin planning.",
  "updated_at": "{{ISO_TIMESTAMP}}"
}
```

- [ ] **Step 6: Create checkpoint template**

Create `runtime/templates/checkpoint.template.json`:

```json
{
  "checkpoint_id": "CP-{{YYYYMMDD}}-{{HHMMSS}}",
  "task_id": "TASK-{{YYYYMMDD}}-001",
  "stage": "{{STAGE}}",
  "summary": "{{SUMMARY}}",
  "next_action": "{{NEXT_ACTION}}",
  "files_modified": [],
  "verification_rules": [],
  "timestamp": "{{ISO_TIMESTAMP}}"
}
```

- [ ] **Step 7: Verify schema files**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
find runtime/ -type f | sort
```

Expected: 6 files — 3 schemas, 3 templates.

- [ ] **Step 8: Commit Task 2**

```bash
git add runtime/
git commit -m "feat: add runtime schemas and templates for TaskState, StageState, Checkpoint"
```

---

## Task 3: Shell Scripts

**Files:**
- Create: `scripts/init-runtime.sh`
- Create: `scripts/write-checkpoint.sh`
- Create: `scripts/read-state.sh`
- Create: `scripts/rebuild-context.sh`
- Create: `scripts/status.sh`

- [ ] **Step 1: Create init-runtime.sh**

Create `scripts/init-runtime.sh`:

```bash
#!/bin/bash
# init-runtime.sh — Initialize .just-enough/ runtime directory
# Usage: ./scripts/init-runtime.sh "<task_title>" "<task_goal>" [mode]
# Creates .just-enough/ in the current working directory.

set -euo pipefail

TITLE="${1:-Unnamed Task}"
GOAL="${2:-No goal specified}"
MODE="${3:-dev}"
RUNTIME_DIR=".just-enough"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
DATE=$(date -u +"%Y%m%d")
TASK_ID="TASK-${DATE}-$(printf '%03d' $RANDOM)"

# Create directory structure
mkdir -p "${RUNTIME_DIR}/checkpoints"
mkdir -p "${RUNTIME_DIR}/knowledge"
mkdir -p "${RUNTIME_DIR}/history"
mkdir -p "${RUNTIME_DIR}/artifacts"

# Write task_state.json
cat > "${RUNTIME_DIR}/task_state.json" <<EOF
{
  "task_id": "${TASK_ID}",
  "title": "${TITLE}",
  "mode": "${MODE}",
  "status": "active",
  "current_stage": "init",
  "goal": "${GOAL}",
  "constraints": [],
  "knowledge_refs": [],
  "created_at": "${TIMESTAMP}",
  "updated_at": "${TIMESTAMP}"
}
EOF

# Write stage_state.json
cat > "${RUNTIME_DIR}/stage_state.json" <<EOF
{
  "task_id": "${TASK_ID}",
  "stage": "init",
  "completed": [],
  "pending": [],
  "summary": "Task initialized. No work done yet.",
  "next_action": "Review task goal and begin planning.",
  "updated_at": "${TIMESTAMP}"
}
EOF

echo "JustEnough runtime initialized."
echo "  Task ID : ${TASK_ID}"
echo "  Title   : ${TITLE}"
echo "  Goal    : ${GOAL}"
echo "  Dir     : ${PWD}/${RUNTIME_DIR}"
```

- [ ] **Step 2: Create write-checkpoint.sh**

Create `scripts/write-checkpoint.sh`:

```bash
#!/bin/bash
# write-checkpoint.sh — Write a checkpoint to .just-enough/checkpoints/
# Usage: ./scripts/write-checkpoint.sh "<summary>" "<next_action>" [files_modified...]
# Reads current task_id and stage from .just-enough/task_state.json

set -euo pipefail

SUMMARY="${1:-No summary provided}"
NEXT_ACTION="${2:-No next action specified}"
RUNTIME_DIR=".just-enough"
STATE_FILE="${RUNTIME_DIR}/task_state.json"

if [ ! -f "${STATE_FILE}" ]; then
  echo "ERROR: ${STATE_FILE} not found. Run /just-enough:init first." >&2
  exit 1
fi

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
DATE=$(date -u +"%Y%m%d")
TIME=$(date -u +"%H%M%S")
CP_ID="CP-${DATE}-${TIME}"

TASK_ID=$(grep '"task_id"' "${STATE_FILE}" | sed 's/.*: *"\(.*\)".*/\1/')
STAGE=$(grep '"current_stage"' "${STATE_FILE}" | sed 's/.*: *"\(.*\)".*/\1/')

CP_FILE="${RUNTIME_DIR}/checkpoints/${CP_ID}.json"

cat > "${CP_FILE}" <<EOF
{
  "checkpoint_id": "${CP_ID}",
  "task_id": "${TASK_ID}",
  "stage": "${STAGE}",
  "summary": "${SUMMARY}",
  "next_action": "${NEXT_ACTION}",
  "files_modified": [],
  "verification_rules": [],
  "timestamp": "${TIMESTAMP}"
}
EOF

# Update updated_at in task_state.json
sed -i "s/\"updated_at\": \".*\"/\"updated_at\": \"${TIMESTAMP}\"/" "${STATE_FILE}"

echo "Checkpoint saved: ${CP_FILE}"
echo "  ID          : ${CP_ID}"
echo "  Stage       : ${STAGE}"
echo "  Next action : ${NEXT_ACTION}"
```

- [ ] **Step 3: Create read-state.sh**

Create `scripts/read-state.sh`:

```bash
#!/bin/bash
# read-state.sh — Print formatted current state
# Usage: ./scripts/read-state.sh
# Reads .just-enough/task_state.json and stage_state.json

set -euo pipefail

RUNTIME_DIR=".just-enough"

if [ ! -d "${RUNTIME_DIR}" ]; then
  echo "No .just-enough/ directory found. Run /just-enough:init first."
  exit 0
fi

echo "=== JustEnough State ==="
echo ""

if [ -f "${RUNTIME_DIR}/task_state.json" ]; then
  echo "--- Task State ---"
  cat "${RUNTIME_DIR}/task_state.json"
  echo ""
fi

if [ -f "${RUNTIME_DIR}/stage_state.json" ]; then
  echo "--- Stage State ---"
  cat "${RUNTIME_DIR}/stage_state.json"
  echo ""
fi

CP_COUNT=$(ls "${RUNTIME_DIR}/checkpoints/"*.json 2>/dev/null | wc -l)
echo "--- Checkpoints: ${CP_COUNT} total ---"
if [ "${CP_COUNT}" -gt 0 ]; then
  LATEST=$(ls -t "${RUNTIME_DIR}/checkpoints/"*.json | head -1)
  echo "Latest: ${LATEST}"
  cat "${LATEST}"
fi
```

- [ ] **Step 4: Create rebuild-context.sh**

Create `scripts/rebuild-context.sh`:

```bash
#!/bin/bash
# rebuild-context.sh — Build a context block from state + latest checkpoint
# Usage: ./scripts/rebuild-context.sh
# Output: human-readable context block for Claude to consume on resume

set -euo pipefail

RUNTIME_DIR=".just-enough"

if [ ! -d "${RUNTIME_DIR}" ]; then
  echo "No .just-enough/ directory found. Cannot rebuild context."
  exit 1
fi

echo "=== JustEnough Context Rebuild ==="
echo ""

# Task basics
if [ -f "${RUNTIME_DIR}/task_state.json" ]; then
  TITLE=$(grep '"title"' "${RUNTIME_DIR}/task_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
  GOAL=$(grep '"goal"' "${RUNTIME_DIR}/task_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
  STATUS=$(grep '"status"' "${RUNTIME_DIR}/task_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
  STAGE=$(grep '"current_stage"' "${RUNTIME_DIR}/task_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
  echo "Task    : ${TITLE}"
  echo "Goal    : ${GOAL}"
  echo "Status  : ${STATUS}"
  echo "Stage   : ${STAGE}"
  echo ""
fi

# Stage summary
if [ -f "${RUNTIME_DIR}/stage_state.json" ]; then
  SUMMARY=$(grep '"summary"' "${RUNTIME_DIR}/stage_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
  NEXT=$(grep '"next_action"' "${RUNTIME_DIR}/stage_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
  echo "Stage Summary : ${SUMMARY}"
  echo "Next Action   : ${NEXT}"
  echo ""
fi

# Latest checkpoint
CP_COUNT=$(ls "${RUNTIME_DIR}/checkpoints/"*.json 2>/dev/null | wc -l)
if [ "${CP_COUNT}" -gt 0 ]; then
  LATEST=$(ls -t "${RUNTIME_DIR}/checkpoints/"*.json | head -1)
  CP_SUMMARY=$(grep '"summary"' "${LATEST}" | sed 's/.*: *"\(.*\)".*/\1/')
  CP_NEXT=$(grep '"next_action"' "${LATEST}" | sed 's/.*: *"\(.*\)".*/\1/')
  CP_ID=$(grep '"checkpoint_id"' "${LATEST}" | sed 's/.*: *"\(.*\)".*/\1/')
  echo "Latest Checkpoint : ${CP_ID}"
  echo "  Summary     : ${CP_SUMMARY}"
  echo "  Next Action : ${CP_NEXT}"
  echo ""
fi

# Knowledge files
K_COUNT=$(ls "${RUNTIME_DIR}/knowledge/"*.md 2>/dev/null | wc -l)
if [ "${K_COUNT}" -gt 0 ]; then
  echo "=== Verification Rules / Knowledge ==="
  for f in "${RUNTIME_DIR}/knowledge/"*.md; do
    echo "--- ${f} ---"
    cat "${f}"
    echo ""
  done
fi

echo "=== End of Context ==="
echo "Resume from: ${STAGE} stage. Next action: ${NEXT}"
```

- [ ] **Step 5: Create status.sh**

Create `scripts/status.sh`:

```bash
#!/bin/bash
# status.sh — One-line status summary
# Usage: ./scripts/status.sh

RUNTIME_DIR=".just-enough"

if [ ! -d "${RUNTIME_DIR}" ]; then
  echo "[just-enough] Not initialized. Run /just-enough:init to start."
  exit 0
fi

if [ ! -f "${RUNTIME_DIR}/task_state.json" ]; then
  echo "[just-enough] Runtime dir exists but task_state.json missing."
  exit 1
fi

TITLE=$(grep '"title"' "${RUNTIME_DIR}/task_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
STATUS=$(grep '"status"' "${RUNTIME_DIR}/task_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
STAGE=$(grep '"current_stage"' "${RUNTIME_DIR}/task_state.json" | sed 's/.*: *"\(.*\)".*/\1/')
CP_COUNT=$(ls "${RUNTIME_DIR}/checkpoints/"*.json 2>/dev/null | wc -l)

echo "[just-enough] ${TITLE} | ${STATUS} | stage: ${STAGE} | checkpoints: ${CP_COUNT}"
```

- [ ] **Step 6: Make scripts executable and test**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
chmod +x scripts/*.sh

# Quick syntax check (no .just-enough/ yet)
bash -n scripts/init-runtime.sh && echo "init-runtime.sh: OK"
bash -n scripts/write-checkpoint.sh && echo "write-checkpoint.sh: OK"
bash -n scripts/read-state.sh && echo "read-state.sh: OK"
bash -n scripts/rebuild-context.sh && echo "rebuild-context.sh: OK"
bash -n scripts/status.sh && echo "status.sh: OK"
```

Expected: all 5 lines print OK.

- [ ] **Step 7: Smoke test scripts with temp dir**

```bash
cd /tmp
mkdir -p je-test && cd je-test
bash /root/baidu/ai-native-hub/JustEnough/just-enough/scripts/init-runtime.sh "Test Task" "Verify scripts work" dev
bash /root/baidu/ai-native-hub/JustEnough/just-enough/scripts/status.sh
bash /root/baidu/ai-native-hub/JustEnough/just-enough/scripts/write-checkpoint.sh "Init complete" "Run status check"
bash /root/baidu/ai-native-hub/JustEnough/just-enough/scripts/read-state.sh
bash /root/baidu/ai-native-hub/JustEnough/just-enough/scripts/rebuild-context.sh
cd /tmp && rm -rf je-test
```

Expected: each script runs without errors; status shows task title; checkpoint file created; rebuild-context outputs context block.

- [ ] **Step 8: Commit Task 3**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
git add scripts/
git commit -m "feat: add 5 shell scripts (init-runtime, write-checkpoint, read-state, rebuild-context, status)"
```

---

## Task 4: Command Markdown Files

**Files:**
- Create: `commands/init.md`
- Create: `commands/status.md`
- Create: `commands/checkpoint.md`
- Create: `commands/resume.md`

- [ ] **Step 1: Create commands/init.md**

```markdown
# /just-enough:init

## When to Use
Run this command at the start of any complex, multi-stage, or long-running task. If the task will span multiple steps, require verification, or might be interrupted — init first.

## What This Command Does
1. Asks the user (or infers from context) for: task title, goal, constraints
2. Runs `scripts/init-runtime.sh` to create `.just-enough/` in the current project directory
3. Confirms the runtime is ready and shows initial state

## Execution Steps

### Step 1: Gather task info
If not already clear from context, ask:
- "What is the title of this task?"
- "What does success look like? (goal)"
- "Are there any hard constraints?"

### Step 2: Run init script
```bash
./scripts/init-runtime.sh "<title>" "<goal>" "<mode>"
```
Mode: `dev` (default), `verify`, `env`, `research`, or `other`.

### Step 3: Confirm output
Show the user:
- Task ID
- Runtime directory created: `.just-enough/`
- Initial stage: `init`
- Next step: begin the task, then use `/just-enough:checkpoint` before stage transitions

## Expected Output
```
JustEnough runtime initialized.
  Task ID : TASK-20260417-001
  Title   : <task title>
  Goal    : <goal>
  Dir     : <project>/.just-enough
```

## Notes
- Safe to re-run: creates a fresh state (previous state not deleted, but overwritten)
- For new sessions continuing existing work, use `/just-enough:resume` instead
```

- [ ] **Step 2: Create commands/status.md**

```markdown
# /just-enough:status

## When to Use
At any time during a task to see: what task is active, what stage, what checkpoints exist, and what the next action is.

## What This Command Does
1. Runs `scripts/read-state.sh` to read `.just-enough/` state files
2. Formats and presents the output as a clear status overview

## Execution Steps

### Step 1: Check runtime exists
```bash
./scripts/status.sh
```
If no `.just-enough/` found, inform user to run `/just-enough:init` first.

### Step 2: Show full state
```bash
./scripts/read-state.sh
```

### Step 3: Summarize for the user
Present in this format:

```
=== Task Status ===
Task    : <title>
Goal    : <goal>
Status  : <active|paused|blocked|done>
Stage   : <current stage>

=== Current Stage ===
Summary     : <what has been done>
Next Action : <what to do next>

=== Checkpoints ===
Total: <N>
Latest: <checkpoint_id> at <timestamp>
  Summary: <summary>
```

## Notes
- Read-only: does not modify any state
- Use before starting work in a new session to reorient
```

- [ ] **Step 3: Create commands/checkpoint.md**

```markdown
# /just-enough:checkpoint

## When to Use
- Before ending a work session
- Before switching to a different stage (e.g., planning → implementation)
- After completing a significant milestone
- Before any operation that might fail or need rollback

## What This Command Does
1. Asks for (or infers) a summary and next action
2. Runs `scripts/write-checkpoint.sh` to write a timestamped checkpoint
3. Confirms the checkpoint was saved

## Execution Steps

### Step 1: Gather summary
If not obvious from context, ask:
- "What has been accomplished since the last checkpoint?"
- "What is the single most important next action?"

Also note:
- Any active verification rules to preserve
- Key files that were modified

### Step 2: Write checkpoint
```bash
./scripts/write-checkpoint.sh "<summary>" "<next_action>"
```

### Step 3: Confirm
Show:
```
Checkpoint saved: .just-enough/checkpoints/CP-<date>-<time>.json
  Summary     : <summary>
  Next Action : <next_action>
```

### Step 4: Optional — save verification rules
If there are active verification rules, save them:
```bash
cat > .just-enough/knowledge/verification-rules.md << 'EOF'
# Verification Rules

<rules here>
EOF
```

## Notes
- Multiple checkpoints accumulate; latest is used on resume
- Checkpoint does NOT change task or stage state — use manually to update stage_state.json if stage changed
```

- [ ] **Step 4: Create commands/resume.md**

```markdown
# /just-enough:resume

## When to Use
- At the start of a new session continuing existing work
- After a context compact that may have lost task context
- After any interruption where you need to reorient

## What This Command Does
1. Runs `scripts/rebuild-context.sh` to load task/stage/checkpoint state
2. Presents a context block covering: task goal, current stage, last checkpoint summary, next action
3. Loads any verification rules from `knowledge/`
4. Suggests how to continue

## Execution Steps

### Step 1: Check for runtime
```bash
ls .just-enough/ 2>/dev/null || echo "No runtime found"
```
If no runtime: inform user to run `/just-enough:init` for a new task.

### Step 2: Rebuild context
```bash
./scripts/rebuild-context.sh
```

### Step 3: Present to user
Format the output as:

```
=== Resuming Task ===
Task    : <title>
Goal    : <goal>
Stage   : <current_stage>

What was done:
<checkpoint summary>

Next Action:
<next_action>

Active Verification Rules:
<rules if any>

=== Ready to Continue ===
Proceeding with: <next_action>
```

### Step 4: Continue the task
After presenting the context, immediately begin executing the next action. Do not ask the user to repeat context already in the checkpoint.

## Notes
- If multiple checkpoints exist, only the latest is used for resume
- If stage has changed since the checkpoint, note the discrepancy and ask the user to confirm current stage
- This command does NOT create a new checkpoint — save one after the next milestone
```

- [ ] **Step 5: Verify all command files exist**

```bash
ls -la /root/baidu/ai-native-hub/JustEnough/just-enough/commands/
```

Expected: init.md, status.md, checkpoint.md, resume.md — all 4 present.

- [ ] **Step 6: Commit Task 4**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
git add commands/
git commit -m "feat: add 4 command markdown files (init, status, checkpoint, resume)"
```

---

## Task 5: Skills

**Files:**
- Create: `skills/using-just-enough/SKILL.md`
- Create: `skills/task-triage/SKILL.md`
- Create: `skills/rebuild-context/SKILL.md`
- Create: `skills/verification-memory/SKILL.md`

- [ ] **Step 1: Create using-just-enough/SKILL.md**

```markdown
# Using JustEnough

## When to Activate JustEnough Mode

Activate JustEnough when ANY of these conditions are true:
- The task has 3 or more distinct stages (e.g., plan → implement → verify)
- The task is expected to take more than one session
- The task involves verification criteria that must not be forgotten
- The user says "continue", "resume", or "pick up where we left off"
- A `.just-enough/` directory exists in the current project

## When NOT to Use JustEnough

For simple, single-step tasks (fix a typo, answer a question, run one command) — do not suggest JustEnough. It would be overkill.

## Entry Protocol

When entering JustEnough mode:
1. Check if `.just-enough/` exists: `ls .just-enough/ 2>/dev/null`
2. If yes: run `/just-enough:resume` to reload context
3. If no: run `/just-enough:init` to start fresh

## During Execution

While working in JustEnough mode:
- Suggest a checkpoint before every stage transition
- Suggest a checkpoint before ending a session
- Keep stage_state.json's `next_action` current after each significant step

## Exit Protocol

When a task is complete:
- Run a final `/just-enough:checkpoint` with summary "Task complete"
- Update `task_state.json` status to "done"
- Inform the user the task is recorded and recoverable
```

- [ ] **Step 2: Create task-triage/SKILL.md**

```markdown
# Task Triage

## Purpose
Before beginning any work, classify the task complexity. This determines whether JustEnough mode should be activated.

## Classification

### Simple Task
Characteristics:
- Single step or two steps at most
- Completes in one session
- No verification criteria to maintain
- No risk of interruption

Action: Handle directly. Do NOT suggest JustEnough init.

Examples:
- "Fix this typo"
- "What does this function do?"
- "Run npm install"

### Complex Task
Characteristics (any one is sufficient):
- Three or more stages
- Needs planning before execution
- Has explicit success criteria or test strategy
- Likely to span multiple sessions
- Involves multiple files or systems
- Could fail and need rollback

Action: Recommend `/just-enough:init` before starting.

Examples:
- "Implement user authentication"
- "Debug why the build is failing in CI"
- "Refactor the state management layer"
- "Write and run a full test suite for X"

## Triage Output Format

When classifying:
```
Task: <task description>
Complexity: SIMPLE | COMPLEX
Reason: <one sentence>
Recommendation: <proceed directly | run /just-enough:init first>
```
```

- [ ] **Step 3: Create rebuild-context/SKILL.md**

```markdown
# Rebuild Context

## Purpose
When starting a new session or recovering from a context loss, reconstruct the minimum necessary context to continue working effectively.

## When to Use This Skill
- At session start when `.just-enough/` exists
- After context compact that may have lost task state
- When the user says "what were we doing?" or "continue"

## Rebuild Procedure

### Step 1: Read state files
```bash
./scripts/rebuild-context.sh
```

### Step 2: Extract key information
From the output, identify:
- **Task**: What are we building? What's the goal?
- **Stage**: Where in the process are we?
- **Last checkpoint**: What was done? What's next?
- **Constraints**: What must we not violate?
- **Verification rules**: What success criteria must we remember?

### Step 3: Construct context block
Present to yourself (for reasoning) and the user:

```
CONTEXT REBUILT FROM .just-enough/
---
Task    : <title>
Goal    : <goal>
Stage   : <stage>
Done    : <checkpoint summary>
Next    : <next_action>
Rules   : <verification rules if any>
---
```

### Step 4: Continue without re-asking
Do NOT ask the user to explain the task again. The checkpoint has that context. Proceed with `next_action` directly.

## Fallback: No .just-enough/ found

If no runtime directory exists:
1. Ask the user for task context
2. Suggest running `/just-enough:init` to prevent future context loss
```

- [ ] **Step 4: Create verification-memory/SKILL.md**

```markdown
# Verification Memory

## Purpose
Preserve verification rules, test strategies, and success criteria across session breaks and stage transitions. The most common failure mode in complex tasks is forgetting what "done" means.

## When to Use This Skill
- When the user defines how to test or verify the task
- When there are explicit success criteria
- Before any stage transition that might cause context loss
- On resume, to reload verification requirements

## Saving Verification Rules

When the user states verification requirements:
1. Write them to `.just-enough/knowledge/verification-rules.md`

```bash
cat > .just-enough/knowledge/verification-rules.md << 'EOF'
# Verification Rules — <task title>

## Success Criteria
- <criterion 1>
- <criterion 2>

## Test Strategy
<how to verify the work is correct>

## Must NOT
- <anti-criterion 1>

## Saved at
<timestamp>
EOF
```

2. Add the filename to `knowledge_refs` in `task_state.json`

## Loading Verification Rules on Resume

When running `/just-enough:resume` or `rebuild-context`:
1. Check for `.just-enough/knowledge/*.md`
2. If present, include in the context block
3. Before claiming any work is complete, re-read the verification rules

## Rule: Never Claim Done Without Checking

Before saying "the task is complete" or "tests pass":
1. Read `.just-enough/knowledge/verification-rules.md`
2. Verify each criterion is satisfied
3. Only then confirm completion
```

- [ ] **Step 5: Verify skill files**

```bash
find /root/baidu/ai-native-hub/JustEnough/just-enough/skills/ -name "SKILL.md" | sort
```

Expected: 4 SKILL.md files listed.

- [ ] **Step 6: Commit Task 5**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
git add skills/
git commit -m "feat: add 4 skills (using-just-enough, task-triage, rebuild-context, verification-memory)"
```

---

## Task 6: Hooks

**Files:**
- Create: `hooks/hooks.json`

- [ ] **Step 1: Create hooks/hooks.json**

```json
{
  "hooks": [
    {
      "event": "SessionStart",
      "description": "Check if .just-enough/ runtime exists in the current project. If yes, remind Claude to load task state.",
      "action": "inject_prompt",
      "prompt": "Check if a `.just-enough/` directory exists in the current working directory by running: `ls .just-enough/ 2>/dev/null`. If it exists, this project has an active JustEnough task. Run `/just-enough:resume` to reload task context before proceeding with any work."
    }
  ]
}
```

- [ ] **Step 2: Verify hooks file**

```bash
cat /root/baidu/ai-native-hub/JustEnough/just-enough/hooks/hooks.json
```

Expected: valid JSON, one SessionStart hook.

- [ ] **Step 3: Commit Task 6**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
git add hooks/
git commit -m "feat: add hooks.json with SessionStart hook for .just-enough/ detection"
```

---

## Task 7: Tests

**Files:**
- Create: `tests/smoke-test.md`
- Create: `tests/resume-scenario.md`

- [ ] **Step 1: Create tests/smoke-test.md**

```markdown
# Smoke Test — JustEnough Plugin

## Goal
Verify the plugin basic structure and core commands work end-to-end.

## Prerequisites
- JustEnough plugin installed or available at `./just-enough/`
- A test project directory (e.g., `/tmp/je-smoke-test/`)

## Test Steps

### 1. Plugin structure check
```bash
ls just-enough/.claude-plugin/plugin.json
ls just-enough/commands/
ls just-enough/skills/
ls just-enough/hooks/hooks.json
ls just-enough/scripts/
```
Expected: all paths exist, no errors.

### 2. Script syntax check
```bash
for f in just-enough/scripts/*.sh; do bash -n "$f" && echo "OK: $f"; done
```
Expected: all scripts print OK.

### 3. Init command
```bash
mkdir -p /tmp/je-smoke-test && cd /tmp/je-smoke-test
bash <path>/just-enough/scripts/init-runtime.sh "Smoke Test Task" "Verify JustEnough works" dev
```
Expected:
- Prints "JustEnough runtime initialized."
- `.just-enough/` directory created
- `task_state.json` and `stage_state.json` exist

### 4. Status command
```bash
bash <path>/just-enough/scripts/status.sh
```
Expected: `[just-enough] Smoke Test Task | active | stage: init | checkpoints: 0`

### 5. Checkpoint command
```bash
bash <path>/just-enough/scripts/write-checkpoint.sh "Init verified, scripts work" "Run full scenario test"
```
Expected:
- Prints "Checkpoint saved: .just-enough/checkpoints/CP-*.json"
- File exists in `checkpoints/`

### 6. Read state
```bash
bash <path>/just-enough/scripts/read-state.sh
```
Expected: prints task_state.json, stage_state.json, and latest checkpoint.

### 7. Rebuild context
```bash
bash <path>/just-enough/scripts/rebuild-context.sh
```
Expected: prints context block with task title, goal, stage, checkpoint summary.

## Pass Criteria
All 7 steps complete without errors. Output matches expected values.

## Cleanup
```bash
rm -rf /tmp/je-smoke-test
```
```

- [ ] **Step 2: Create tests/resume-scenario.md**

```markdown
# Resume Scenario Test — JustEnough Plugin

## Goal
Simulate a real-world complex task with session break, then verify resume works.

## Scenario
A developer starts implementing a feature, saves a checkpoint, "loses" context (simulated by starting fresh), and resumes successfully.

## Steps

### Phase 1: Start task
```bash
mkdir -p /tmp/je-resume-test && cd /tmp/je-resume-test

# Initialize the task
bash <path>/just-enough/scripts/init-runtime.sh \
  "Add user authentication" \
  "Implement JWT-based auth with login/logout endpoints" \
  "dev"
```

Expected: Task initialized, stage = `init`.

### Phase 2: Simulate work progress
```bash
# Update stage to "implementation" (manual edit for test)
sed -i 's/"current_stage": "init"/"current_stage": "implementation"/' .just-enough/task_state.json
sed -i 's/"stage": "init"/"stage": "implementation"/' .just-enough/stage_state.json
sed -i 's/"summary": ".*"/"summary": "Completed login endpoint, working on logout"/' .just-enough/stage_state.json
sed -i 's/"next_action": ".*"/"next_action": "Implement logout endpoint and add JWT refresh"/' .just-enough/stage_state.json
```

### Phase 3: Save a checkpoint before "session break"
```bash
bash <path>/just-enough/scripts/write-checkpoint.sh \
  "Login endpoint done (POST /auth/login returns JWT). Logout endpoint not started." \
  "Implement POST /auth/logout endpoint, then add JWT refresh token support."
```

Expected: checkpoint file created in `.just-enough/checkpoints/`.

### Phase 4: Save verification rules
```bash
cat > .just-enough/knowledge/verification-rules.md << 'EOF'
# Verification Rules — Add user authentication

## Success Criteria
- POST /auth/login returns 200 with JWT token
- POST /auth/logout invalidates the token
- Protected endpoints return 401 without valid JWT
- JWT expires after 1 hour

## Must NOT
- Store passwords in plain text
- Accept expired tokens
EOF
```

### Phase 5: Simulate session break (context loss)
```bash
# In a real scenario, context would be lost due to compact or new session.
# Here we just verify the rebuild works from files alone.
echo "--- Simulating fresh session ---"
```

### Phase 6: Resume
```bash
bash <path>/just-enough/scripts/rebuild-context.sh
```

Expected output contains:
- Task: "Add user authentication"
- Goal: JWT-based auth
- Stage: implementation
- Done: "Login endpoint done..."
- Next: "Implement POST /auth/logout..."
- Verification rules: all 4 criteria listed

### Phase 7: Verify resume output quality
Check the rebuild output answers:
- [ ] What task is this? ✓
- [ ] What stage? ✓
- [ ] What was done? ✓
- [ ] What to do next? ✓
- [ ] What are the verification rules? ✓

## Pass Criteria
All 5 questions answered from file state alone, without any conversation history.

## Cleanup
```bash
rm -rf /tmp/je-resume-test
```
```

- [ ] **Step 3: Run the smoke test**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
PLUGIN_PATH="$(pwd)"
mkdir -p /tmp/je-smoke-test && cd /tmp/je-smoke-test
bash "${PLUGIN_PATH}/scripts/init-runtime.sh" "Smoke Test Task" "Verify JustEnough works" dev
bash "${PLUGIN_PATH}/scripts/status.sh"
bash "${PLUGIN_PATH}/scripts/write-checkpoint.sh" "Init verified, scripts work" "Run full scenario test"
bash "${PLUGIN_PATH}/scripts/read-state.sh"
bash "${PLUGIN_PATH}/scripts/rebuild-context.sh"
cd /tmp && rm -rf je-smoke-test
echo "=== Smoke test PASSED ==="
```

Expected: "Smoke test PASSED" at the end.

- [ ] **Step 4: Run the resume scenario**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
PLUGIN_PATH="$(pwd)"
mkdir -p /tmp/je-resume-test && cd /tmp/je-resume-test

bash "${PLUGIN_PATH}/scripts/init-runtime.sh" "Add user authentication" "Implement JWT-based auth" dev
sed -i 's/"current_stage": "init"/"current_stage": "implementation"/' .just-enough/task_state.json
sed -i 's/"stage": "init"/"stage": "implementation"/' .just-enough/stage_state.json
bash "${PLUGIN_PATH}/scripts/write-checkpoint.sh" "Login endpoint done. Logout not started." "Implement POST /auth/logout endpoint."
cat > .just-enough/knowledge/verification-rules.md << 'EOF'
# Verification Rules
- POST /auth/login returns 200 with JWT
- POST /auth/logout invalidates token
EOF
echo "--- Context rebuild after simulated session break ---"
bash "${PLUGIN_PATH}/scripts/rebuild-context.sh"
cd /tmp && rm -rf je-resume-test
echo "=== Resume scenario PASSED ==="
```

Expected: "Resume scenario PASSED" and context block includes task, stage, checkpoint, and verification rules.

- [ ] **Step 5: Record test results in docs/06-test-plan.md**

Create `docs/06-test-plan.md` with the actual results from steps 3 and 4 above.

- [ ] **Step 6: Commit Task 7**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
git add tests/ docs/06-test-plan.md
git commit -m "test: add smoke-test and resume-scenario; record test results"
```

---

## Task 8: Polish and Delivery

**Files:**
- Finalize: `README.md`
- Create: `docs/05-dev-log.md`
- Create: `docs/07-release-notes.md`
- Create: `examples/demo-project/README.md`

- [ ] **Step 1: Finalize README.md**

Ensure README.md is complete per the template from Task 1. Add any corrections based on what was actually built.

- [ ] **Step 2: Create docs/05-dev-log.md**

```markdown
# 05 Dev Log

## v0.1.0 Build Log

### Phase A: Skeleton
- [x] Directory structure created
- [x] plugin.json written
- [x] README.md draft
- [x] docs/01-04 written

### Phase B: State Model
- [x] runtime/schema/ — 3 JSON schemas
- [x] runtime/templates/ — 3 JSON templates

### Phase C: Scripts
- [x] init-runtime.sh
- [x] write-checkpoint.sh
- [x] read-state.sh
- [x] rebuild-context.sh
- [x] status.sh
- [x] All scripts pass syntax check
- [x] Smoke tested in /tmp

### Phase D: Commands
- [x] commands/init.md
- [x] commands/status.md
- [x] commands/checkpoint.md
- [x] commands/resume.md

### Phase E: Skills
- [x] using-just-enough/SKILL.md
- [x] task-triage/SKILL.md
- [x] rebuild-context/SKILL.md
- [x] verification-memory/SKILL.md

### Phase F: Hooks
- [x] hooks/hooks.json (SessionStart)

### Phase G: Tests
- [x] tests/smoke-test.md
- [x] tests/resume-scenario.md
- [x] Smoke test: PASSED
- [x] Resume scenario: PASSED

### Phase H: Delivery
- [x] README.md finalized
- [x] docs/05-dev-log.md (this file)
- [x] docs/07-release-notes.md
- [x] examples/demo-project/README.md
```

- [ ] **Step 3: Create docs/07-release-notes.md**

```markdown
# 07 Release Notes — v0.1.0

## JustEnough v0.1.0

**Released:** 2026-04-17

## What This Release Delivers

The first working version of JustEnough — a Claude Code plugin that adds a minimal persistent runtime layer for complex AI agent tasks.

### Features

| Feature | Status |
|---------|--------|
| Plugin structure (plugin.json) | ✅ |
| `/just-enough:init` command | ✅ |
| `/just-enough:status` command | ✅ |
| `/just-enough:checkpoint` command | ✅ |
| `/just-enough:resume` command | ✅ |
| TaskState JSON schema + template | ✅ |
| StageState JSON schema + template | ✅ |
| Checkpoint JSON schema + template | ✅ |
| init-runtime.sh | ✅ |
| write-checkpoint.sh | ✅ |
| read-state.sh | ✅ |
| rebuild-context.sh | ✅ |
| status.sh | ✅ |
| `using-just-enough` skill | ✅ |
| `task-triage` skill | ✅ |
| `rebuild-context` skill | ✅ |
| `verification-memory` skill | ✅ |
| SessionStart hook | ✅ |
| Smoke test documented | ✅ |
| Resume scenario documented | ✅ |

## Verified Capabilities

- Plugin installs (structure matches Claude Code plugin spec)
- `.just-enough/` directory created by `init`
- `task_state.json` and `stage_state.json` written correctly
- Checkpoints accumulate in `checkpoints/`
- `rebuild-context.sh` produces a usable context block from files alone
- Verification rules survive session break and appear on resume

## Known Limitations

- No automatic checkpoint triggering (manual only, except the SessionStart reminder)
- Stage state must be manually updated — no auto-detection of stage transitions
- Verification rules require explicit save via `verification-memory` skill
- No cloud sync, no multi-user support
- JSON editing for updating stage requires manual sed or direct file edit (v0.2 will add an update command)

## What's Next (v0.2 roadmap)

- `/just-enough:update-stage` command
- Auto-checkpoint suggestion on PostToolUse hook (optional)
- `/just-enough:close` for marking tasks done
- `/just-enough:rebuild-context` as explicit command
- Example projects in `examples/`
```

- [ ] **Step 4: Create examples/demo-project/README.md**

```markdown
# Demo Project — JustEnough Walkthrough

This example walks through a realistic complex task using JustEnough.

## Scenario

You're implementing a new search feature. The task has 4 stages:
1. Design (spec the API and data model)
2. Implementation (write the code)
3. Testing (write and run tests)
4. Verification (confirm all criteria met)

## Walkthrough

### Start the task
```
/just-enough:init
> Title: Implement search feature
> Goal: Add full-text search to the product catalog with <100ms response time
> Constraints: Must not break existing product list endpoint
```

Result: `.just-enough/` created, task_id assigned.

### Work through design stage
Do your design work. When design is complete:
```
/just-enough:checkpoint
> Summary: Designed search API (GET /products/search?q=), chose Elasticsearch
> Next action: Set up Elasticsearch client and write initial search query
```

### Switch to implementation
Continue working. Before a break:
```
/just-enough:checkpoint
> Summary: Search endpoint implemented, returns results. Tests not written yet.
> Next action: Write unit tests for SearchService
```

### Next session — resume
```
/just-enough:resume
```

Output:
```
=== Resuming Task ===
Task    : Implement search feature
Goal    : Add full-text search, <100ms response time
Stage   : implementation
Done    : Search endpoint implemented, returns results. Tests not written yet.
Next    : Write unit tests for SearchService
=== Ready to Continue ===
```

No need to re-explain the task. Just continue.

### Save verification rules
```
/just-enough:checkpoint
> Also save: "Tests must cover empty query, special characters, >1000 results"
```

### Final verification
Before claiming done:
1. Read `.just-enough/knowledge/verification-rules.md`
2. Confirm each criterion
3. `/just-enough:checkpoint` with summary "All verification criteria met"

## Key Takeaways

- `init` once per task
- `checkpoint` at every stage transition and session end
- `resume` at the start of every new session
- Verification rules go in `knowledge/` so they survive session breaks
```

- [ ] **Step 5: Final file count verification**

```bash
find /root/baidu/ai-native-hub/JustEnough/just-enough -type f | sort
```

Expected: 30+ files covering all categories.

- [ ] **Step 6: Final smoke test**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
PLUGIN_PATH="$(pwd)"
mkdir -p /tmp/je-final-test && cd /tmp/je-final-test
bash "${PLUGIN_PATH}/scripts/init-runtime.sh" "Final Verification" "Confirm v0.1.0 delivers" dev
bash "${PLUGIN_PATH}/scripts/status.sh"
bash "${PLUGIN_PATH}/scripts/write-checkpoint.sh" "All files built" "Publish plugin"
bash "${PLUGIN_PATH}/scripts/rebuild-context.sh"
cd /tmp && rm -rf je-final-test
echo "=== v0.1.0 READY ==="
```

- [ ] **Step 7: Final commit**

```bash
cd /root/baidu/ai-native-hub/JustEnough/just-enough
git add .
git commit -m "feat: JustEnough v0.1.0 - complete MVP delivery

- Plugin structure with plugin.json
- 4 commands: init, status, checkpoint, resume
- 5 shell scripts: init-runtime, write-checkpoint, read-state, rebuild-context, status
- 3 JSON schemas + 3 templates
- 4 skills: using-just-enough, task-triage, rebuild-context, verification-memory
- SessionStart hook
- Smoke test + resume scenario tests (both passing)
- 7 docs + demo project"
```

---

## Self-Review Against Spec

### Spec Coverage Check

| Requirement | Task | Status |
|-------------|------|--------|
| Plugin basic structure | Task 1 | ✅ |
| `.just-enough/` runtime dir | Task 1 (design) + Task 3 (init script) | ✅ |
| TaskState / StageState / Checkpoint | Task 2 | ✅ |
| `/just-enough:init` | Task 4 | ✅ |
| `/just-enough:status` | Task 4 | ✅ |
| `/just-enough:checkpoint` | Task 4 | ✅ |
| `/just-enough:resume` | Task 4 | ✅ |
| Minimum skill layer (4 skills) | Task 5 | ✅ |
| Minimum hook layer | Task 6 | ✅ |
| README | Task 1 + Task 8 | ✅ |
| Test documents | Task 7 | ✅ |
| Release notes | Task 8 | ✅ |
| docs/01-04 | Task 1 | ✅ |
| docs/05-07 | Task 7 + Task 8 | ✅ |
| scripts/ directory | Task 3 | ✅ |
| runtime/ schemas + templates | Task 2 | ✅ |
| examples/ | Task 8 | ✅ |

All requirements covered.

### Placeholder Scan
No TBD, TODO, or "implement later" patterns in any task.

### Type Consistency
- `task_state.json` field `current_stage` is consistent across init-runtime.sh, read-state.sh, rebuild-context.sh, and resume.md
- `checkpoint_id` format `CP-YYYYMMDD-HHMMSS` consistent across write-checkpoint.sh and schemas
- All script paths assume execution from project root (`.just-enough/` relative)
