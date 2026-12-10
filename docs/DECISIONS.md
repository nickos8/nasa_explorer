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

**Update 2026-12-10:** the APOD feed chosen below needs no key, so no key is used for now. The `NASA_API_KEY` setup in `AGENTS.md` and `env/example.json` stays until a feature needs a key or the owner decides to remove it.

### App feature: APOD with saved favorites (2026-12-10)

**Decision:** The app shows Astronomy Picture of the Day entries from `https://science.nasa.gov/wp-json/wp/v2/apod-basic`. The user saves an entry to favorites (SQLite), views saved entries, edits a personal note on each, and deletes them. NASA's own text is never edited. Stage 2 shows one hard-coded APOD sample.

**Reason:** Chosen by the owner. One flat JSON object per day, no API key, and real data worth saving gives Stage 7 a natural create/read/update/delete flow. Planets were considered (facts hard-coded, photos from the NASA Image Library) but saving hard-coded facts to SQLite has no purpose.

**Tradeoff / known concern:** Checked live 2026-12-10: the feed returns the 25 most recent days, newest first; `explanation` and `credit` contain HTML; `media_type` can be `video` (3 of 25); `url` is the article page, the picture is `hdurl` (very large; `?w=1200` returns a 273 KB JPEG); the image host sends `access-control-allow-origin: *`. The old `api.nasa.gov/planetary/apod` endpoint timed out. The feed is undocumented, so its shape may change.

**Revisit when:** the feed changes shape or stops responding.
