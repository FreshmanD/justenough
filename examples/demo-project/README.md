# JustEnough Demo Project

This is a sample project to demonstrate JustEnough's workflow.

## Scenario: Setting up a REST API with authentication

### Step 1: Initialize

```
/just-enough:init
```

When prompted:
- **Title**: "Build REST API with user authentication"
- **Mode**: complex
- **Goal**: "Create a REST API with user registration, login, and protected endpoints"
- **Constraints**: [
    "Must use JWT for authentication",
    "All endpoints must have input validation",
    "Must include integration tests",
    "Password must be hashed with bcrypt"
  ]

### Step 2: Work Through Stages

Claude will work through the clarify → plan → execute → verify stages.

At each stage transition, save a checkpoint:

```
/just-enough:checkpoint
```

### Step 3: Check Progress

At any point, check status:

```
/just-enough:status
```

### Step 4: Simulate Interruption

End the session. Start a new one.

The SessionStart hook will detect the `.just-enough/` directory and remind you to resume.

### Step 5: Resume

```
/just-enough:resume
```

Claude will rebuild context from the latest checkpoint, including:
- What task you're working on
- What stage you're at
- What's been completed
- What's pending
- All constraints and verification requirements

### Expected Outcome

After resume, Claude should be able to continue development without the user having to re-explain:
- What the task is
- What constraints apply
- What verification requirements exist
- What was already completed
