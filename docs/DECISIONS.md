# Technical Decisions

> Records important choices and why they were made. Update an entry when a decision changes instead of silently replacing its history.

## Entry format

```text
### <Decision title>

**Decision:** <what was chosen>

**Reason:** <why>

**Tradeoff / known concern:** <optional>

**Revisit when:** <optional trigger>
```

## Decisions

### Three-layer AI framework (2026-12-07)

**Decision:** Portable AI Instructions v3.0.2 for behavior, this kit for project continuity, Superpowers for engineering procedure. Conflicts resolved in `AGENTS.md` "Framework integration".

**Reason:** One owner per responsibility avoids competing rules.

**Tradeoff / known concern:** Superpowers is upstream and changes; its defaults (frequent commits, delete code written before tests) are overridden locally rather than forked.

**Revisit when:** a Superpowers or Portable AI Instructions update changes the overlapping rules.

### Proposed stack (2026-12-07, proposed, not yet approved)

**Decision:** Flutter + Dart, Dio for HTTP, flutter_test; flutter_bloc and sqflite only in their roadmap stages.

**Reason:** Matches the owner's learning goals; each later package is introduced to fix a problem the owner has already felt.

**Tradeoff / known concern:** Dio is more than the `http` package needs for one GET request; chosen because the owner wants to learn it. Revisit if it adds no value by Stage 4.

**Revisit when:** the feature spec is confirmed.

### API key handling (2026-12-07, proposed)

**Decision:** Use `DEMO_KEY` until Stage 3, then a personal key passed with `--dart-define-from-file`, file ignored by Git.

**Reason:** Keeps the key out of Git history.

**Tradeoff / known concern:** The key is still extractable from the built app. Acceptable for a free, rate-limited NASA key; not acceptable for a sensitive key, which would need a backend proxy.

**Revisit when:** the app is published or uses a paid or sensitive key.
