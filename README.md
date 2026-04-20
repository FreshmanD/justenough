# JustEnough

> A lightweight task runtime plugin for Claude Code — auto-drives tasks with persistent state, checkpoints, multi-task switching, and complexity-adaptive workflows.

## What is JustEnough?

JustEnough is not a regular skill collection. It's a **lightweight task runtime delivered as a Claude Code plugin**. It fills the gap between simple skills (which lack state persistence) and heavy agent frameworks (which are too complex to adopt).

**Core philosophy**: Only implement what's "just enough" to keep complex tasks stable and recoverable — and **push the task forward automatically** instead of waiting for manual commands.

## What Changed in v0.2

v0.1 was a passive container: you had to manually trigger every operation, manually edit JSON to advance stages. v0.2 is an **active engine**:

| | v0.1 | v0.2 |
|--|------|------|
| Init | 4 questions before starting | Zero questions, auto-detect mode |
| Stage advance | Manually edit 2 JSON files | `/justenough:next` or auto-drive |
| Checkpoints | Manual only | Auto at milestones |
| Multi-task | Not supported | Stash & switch between tasks |
| Skills | 6 overlapping skills | 3 focused skills |
| JSON parsing | Shell grep/sed (fragile) | Claude Read/Write/Edit (robust) |
| State files | task_state + stage_state | Unified state.json |

## Commands

| Command | Description |
|---------|-------------|
| `/justenough:init [描述]` | Initialize task — zero questions, auto-detect mode, start immediately |
| `/justenough:next` | Advance to next stage — auto-checkpoint, then start new stage |
| `/justenough:switch <task>` | Switch to a different task — stash current, restore target |
| `/justenough:tasks` | List all tasks — active + stashed |
| `/justenough:checkpoint [摘要]` | Save a manual checkpoint |
| `/justenough:status` | Show current task status and progress |
| `/justenough:resume` | Rebuild context and continue from where you left off |

## Quick Start

### 1. Install the plugin

```bash
# Add to your Claude Code plugin configuration
claude plugin add /path/to/justenough
```

### 2. Start a task

```
/justenough:init 重构认证模块
```

That's it. No follow-up questions — auto-drive detects complexity, picks a mode, and starts working.

### 3. Auto-drive handles the rest

- Stages advance automatically when conditions are met
- Checkpoints are saved at milestones
- Claude only stops to ask you at **critical decision points** (unclear goal, major trade-offs, unexpected complexity, verification failure)
- Everything else proceeds automatically

### 4. Switch tasks mid-stream

```
/justenough:init 修复登录页 CSS bug
```

Auto-drive stashes the current task and starts the new one. When the new task is done, you'll be reminded about the stashed task.

```
/justenough:switch ts-20260420030015
```

### 5. Resume after interruption

New session → hook injects context + AUTO-DRIVE directive → Claude continues automatically.

Need full context rebuild? `/justenough:resume`

## Complexity Modes

Mode is auto-detected at init time based on task signals (file count, constraints, verification needs, etc.):

| Mode | Stage Flow | Plan Review | Auto Checkpoint | Best For |
|------|-----------|-------------|-----------------|----------|
| `light` | clarify→execute→done | None | Stage transitions only | Simple fixes, single-file changes |
| `standard` | All 5 stages | User confirms once | Stage transitions + key steps | Most development tasks |
| `deep` | All 5 stages | Step-by-step review | Every step | Architecture refactors, migrations |

## Auto-Drive Decision Matrix

Auto-drive only asks for your input when it matters:

| Situation | Ask you? | Why |
|-----------|----------|-----|
| Goal is unclear | Yes | Wrong direction = total loss |
| Multiple approaches with major trade-offs | Yes | Architecture decisions belong to you |
| Unexpected complexity discovered | Yes | Scope change needs approval |
| Verification failure | Yes | You decide fix vs. accept |
| Everything else | No | Auto-drive maintains momentum |

## Runtime Directory

After `/justenough:init`, a `.just-enough/` directory is created:

```
.just-enough/
├── state.json          # Unified task state (the single source of truth)
├── checkpoints/        # Saved checkpoints (append-only)
├── knowledge/
│   └── rules.md        # Constraints & verification (human-readable)
└── stash/              # Stashed tasks for multi-task switching
    └── ts-20260420030/
        ├── state.json
        ├── checkpoints/
        └── knowledge/
```

## Skills

JustEnough includes 3 focused skills:

| Skill | When | What |
|-------|------|------|
| `auto-drive` | Task is active | Drive stage progression, auto-checkpoint, handle decisions, multi-task switching |
| `lifecycle` | Task ends | Handle pause/done/cancel transitions with verification checks |
| `verification-memory` | Verify stage, checkpoints | Sync verification requirements between state.json and rules.md, ensure nothing is forgotten |

## Verification Requirements

Verification requirements live in two synced locations:

1. `state.json` → `verification` array: `[{requirement, status: "pending|passed|failed"}]`
2. `knowledge/rules.md` → Markdown checklist: `- [ ] requirement`

Auto-drive enters verify stage → checks each item → all must pass before marking done.

## Migration from v0.1

If your project has a v0.1 `.just-enough/` directory (with `task_state.json` but no `state.json`):

- Run `/justenough:resume` — it auto-migrates
- Mode mapping: complex→standard, verification→deep, environment→standard
- Old files are preserved; new operations use `state.json`

## Workflow Example

```
1. You: /justenough:init 重构认证模块，支持OAuth2，现有测试都得过
2. Claude: JustEnough initialized! Mode: standard | Stage: clarify
   [Auto-drive starts clarifying requirements...]
3. [Claude auto-advances to plan stage]
4. Claude: "Two approaches: [A] vs [B]. Major trade-off — which?"  ← asks only at critical point
5. You: "Go with A"
6. [Auto-drive continues through execute stage, auto-checkpointing at milestones]
7. [Auto-drive enters verify stage, checks all verification items]
8. Claude: "All 6 verification items passed. Task completed!"
9. Claude: "Stashed task available: ts-xxx — 重构数据层. Resume?"
```

## Architecture

```
Claude Code Host
    ↓
Auto-Drive Engine (complexity detection, stage progression, decision matrix)
    ↓
JustEnough Runtime Layer (state.json, checkpoints, stash, knowledge)
    ↓
Shell Scripts (directory ops, timestamps, file moves) + Claude JSON ops (Read/Write/Edit)
```

Design principle: **Scripts do shell operations, Claude does JSON operations.** This eliminates the grep/sed parsing bugs from v0.1.

## Known Limitations

- State is local only (no cloud sync)
- No vector search (plain JSON/Markdown)
- Shell scripts require Unix-like environment

## License

MIT
