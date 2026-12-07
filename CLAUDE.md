# Claude Project Instructions

Read and follow `AGENTS.md` at the repository root before changing this project. Its "Framework integration" section decides conflicts between the instruction layers below.

Then read, as the task needs:

1. `docs/PROJECT_MEMORY.md`
2. `docs/LEARNING_LOG.md`
3. `docs/DECISIONS.md`
4. `docs/HANDOFF_CHECKLIST.md`

Inspect the current working tree, Git history, relevant source files, and tests before acting. GitHub does not contain uncommitted local work.

## Claude Code layers

- Behavior: use the `portable-ai-instructions` skill (expected version 3.0.2). At session start, if it is installed, invoke it and confirm the version actually loaded. If it is missing, say so and follow `AGENTS.md` alone.
- Engineering procedures: use the `superpowers` plugin skills where they apply. User instructions in this file and `AGENTS.md` take precedence over Superpowers, as its own `using-superpowers` skill states. Never claim a skill or plugin is active without checking.

The owner is learning Flutter. Default to guiding over writing code, and answer simple questions directly.
