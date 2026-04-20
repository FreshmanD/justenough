# JustEnough — Release Notes v0.1.0

## What's New

JustEnough v0.1.0 is the first public release — a minimal viable plugin that proves the concept of a "lightweight runtime delivered as a Claude Code plugin."

### Core Commands

| Command | Description |
|---------|-------------|
| `/just-enough:init` | Initialize a task runtime with persistent state |
| `/just-enough:status` | Display current task overview and progress |
| `/just-enough:checkpoint` | Save a recoverable checkpoint |
| `/just-enough:resume` | Resume from the latest checkpoint with context rebuild |

### Auxiliary Skills

| Skill | When It Activates |
|-------|-------------------|
| `using-just-enough` | Session start or user mentions JustEnough |
| `task-triage` | User starts a new complex task |
| `rebuild-context` | During resume operations |
| `verification-memory` | During verification stages and resume |

### Hooks

- **SessionStart**: Detects existing `.just-enough/` runtime and reminds the user they can resume

### Runtime Directory

After `/just-enough:init`, a `.just-enough/` directory is created with:
- `task_state.json` — Global task state
- `stage_state.json` — Current stage execution state
- `checkpoints/` — Saved checkpoints (append-only)
- `knowledge/` — Rules and constraints for re-injection
- `history/` — Action history log
- `artifacts/` — Task artifact manifest

## What This Release Proves

> **In the Claude Code plugin system, it is possible to build a lightweight runtime layer that is "more like a runtime than a regular skill."**

Specifically, v0.1.0 demonstrates:
1. Persistent task state survives across sessions
2. Checkpoints capture progress at stage transitions
3. Resume rebuilds enough context to continue without re-explaining
4. Verification requirements are preserved and re-injected
5. All of this is delivered as a simple plugin — no platform deployment needed

## Known Limitations

- **Local only**: No cloud sync; state lives in the project's `.just-enough/` directory
- **Single task**: One task per project; no multi-task support yet
- **Simple JSON parsing**: Shell scripts use grep-based parsing (no jq dependency), which works for simple values but may break with complex content containing special characters
- **Unix-focused**: Shell scripts use POSIX-compatible syntax but have not been tested on Windows
- **Manual stage transitions**: Claude must manually update stage_state.json when transitioning between stages; no automatic stage detection

## What's Next (v0.2.0 Candidates)

- `/just-enough:close` command for formally completing a task
- `/just-enough:rebuild-context` as a standalone command
- Automatic stage transition detection
- Improved JSON parsing (optional jq support)
- Multi-task support (multiple `.just-enough/` instances)
- Artifact tracking integration

## Installation

```bash
claude plugin add /path/to/just-enough
```

Then use `/just-enough:init` in any project to get started.
