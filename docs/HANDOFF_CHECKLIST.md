# AI and Developer Handoff Checklist

Use this whenever work resumes, pauses, changes assistants, or reaches a Git checkpoint. Stack-specific commands come from the **Project-specific** section of `AGENTS.md`.

## Starting a session

1. Read `AGENTS.md`, `docs/PROJECT_MEMORY.md`, `docs/LEARNING_LOG.md`, `docs/DECISIONS.md`.
2. From the repository root, run:

```cmd
git status --short --untracked-files=all
git log --oneline --decorate -10
git branch --show-current
```

3. If GitHub access is available, compare the local branch with the remote.
4. Do not run `git pull` when local changes exist until the difference is understood.
5. Inspect the source files involved in the next task.
6. State: verified completed work, uncommitted work, failing or missing verification, and the exact next safe action.

## During development

For each focused change:

0. Quality commands for this project: `dart format lib test`, `flutter analyze`, `flutter test`.
1. Explain the concept and intended result.
2. Inspect existing code before editing.
3. Make the smallest coherent change.
4. Format and lint/analyze the changed files.
5. Run the narrow relevant test or manual check.
6. Diagnose failures from the first meaningful error.
7. Run the complete relevant suite.
8. Inspect:

```cmd
git diff --check
git status --short --untracked-files=all
```

## Security check before staging

Confirm none of these are included:

- `.env` or any real secret file
- real passwords, API keys, tokens, or database credentials
- session cookies or CSRF tokens
- `env/*.json` other than `env/example.json` (holds `NASA_API_KEY`)
- dependency and tool folders (`.dart_tool/`, `build/`, `.flutter-plugins*`)
- build output (`build/`, APKs, IPAs) unless deployment requires it
- unrelated archives or temporary files

## Staging and committing

1. Stage exact intended files rather than broad unknown directories.
2. Review:

```cmd
git status --short
git diff --cached --check
git diff --cached --stat
```

3. Commit with a concise outcome-based message.
4. Before pushing:

```cmd
git fetch origin
git status -sb
git log --oneline --decorate -5
```

5. Resolve divergence safely, then push only a verified commit.

## Pausing before a commit

Record in `docs/PROJECT_MEMORY.md` section 5: every modified and untracked path, successful checks, the failing command and first meaningful error, whether the working tree is safe, the exact next command, and a warning not to pull if appropriate.

## Completing a checkpoint

1. `PROJECT_MEMORY.md`: tick the stage, add the checkpoint entry, update the header and next task.
2. `LEARNING_LOG.md`: concepts explained, misconceptions corrected, items needing reinforcement.
3. `DECISIONS.md`: new or changed choices and tradeoffs.
4. Inspect the documentation diff. Commit only with the owner's approval; push only with separate approval.

## Changing AI assistants

Give the new assistant this instruction:

```text
Continue my project.

Read AGENTS.md and every document it lists. Then inspect the current Git branch,
Git status, recent commits, relevant source files, configuration, and tests.
Do not modify, pull, commit, push, or delete anything yet.

Explain the verified project state, anything that exists only as uncommitted local
work, the last verification evidence, and the exact safest next action. Follow the
Feynman teaching method and documentation rules in AGENTS.md.
```

The new assistant must not assume GitHub contains local uncommitted work.

## Emergency rule

When documentation, GitHub, and the working tree disagree:

1. stop changing things
2. preserve every file
3. inspect Git status, diffs, branches, and commits
4. identify which state contains the newest work
5. explain the evidence
6. choose a recoverable fix

Never use destructive commands to make the mismatch disappear.
