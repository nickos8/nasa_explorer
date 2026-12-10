# nasa_explorer — Project Memory

> Permanent technical handoff and resume point.
>
> Future assistant: read `AGENTS.md` and every document it references before changing the project. Inspect the working tree and tests because GitHub cannot contain uncommitted local work. Never document secrets.

**Last updated:** 2026-12-10
**Repository:** `nickos8/nasa_explorer` (public)
**Default branch:** `main`
**Source of truth:** the Windows copy `C:\Users\BCE-IT\repos\nasa_explorer` (WSL path `/mnt/c/Users/BCE-IT/repos/nasa_explorer`). Run Flutter and Git there; the separate WSL clone was removed 2026-12-09.
**Latest verified state:** 2026-12-10, Windows copy: `dart format` clean, `flutter analyze` no issues, `flutter test` 6/6 passed (`widget_test.dart`, five planet tests). Commit hash: see `git log`.
**Current stage:** Stage 2 — Core Flutter with static data (not started). Stages 0 and 1 complete. Portable AI Instructions 3.0.2 (proposed), installed at `~/.claude/skills/portable-ai-instructions/` from the unmerged `feat/skill-first-v3.0.2` branch, loaded and version-matched 2026-12-10
**Next exact task:** Stage 2: confirm the first-screen spec (APOD or planets, see section 6), then write the Stage 2 plan in `docs/superpowers/plans/` (the folder does not exist yet).
**Working tree at checkpoint:** `main` clean after the Stage 1 completion commit; push state: check `git status -sb`

## 1. Purpose

A Flutter app built on NASA Open APIs, used as the vehicle for the owner to master Dart and Flutter. Success means the owner can build, explain, debug and maintain each part independently. First feature candidate: Astronomy Picture of the Day (APOD), pending a confirmed feature spec.

## 2. Technology and environment

| Layer | Technology | Responsibility |
|---|---|---|
| App | Flutter 3.50.0 stable, Dart 3.14.0 (SDK `^3.14.0`) | UI and app logic |
| HTTP | Dio | Calls to NASA APIs |
| State (Stage 5+) | flutter_bloc, only when justified | App state |
| Local storage (Stage 7+) | sqflite, only when justified | Favorites |
| External APIs | NASA APOD (`https://api.nasa.gov/planetary/apod`) | Astronomy content |
| Version control | Git and GitHub | History, backup, handoff |

Environment notes: Windows; Android toolchain and Chrome OK; Visual Studio missing (desktop builds not needed). Emulator/device TODO. AI framework setup on 2026-12-07 ran in a Claude cloud container. Claude Code runs in WSL: the Windows Flutter cannot run on WSL paths (CRLF scripts, UNC paths), but runs from WSL via `cmd.exe /c "cd /d C:\Users\BCE-IT\repos\nasa_explorer && flutter test"`. From WSL, run Git on the Windows copy with `-c core.autocrlf=true`, or every file shows as modified.

## 3. Roadmap

Mark a stage `[x]` only after it is verified. Add the commit hash in section 4. Detailed plans live in `docs/superpowers/plans/`, not here.

- [x] **Stage 0 — Initialization.** Framework active locally, Flutter installed, project created, kit committed. Verified by `flutter doctor`, `flutter test` on the default app, and skill/plugin checks.
- [x] **Stage 1 — Core Dart.** Knowledge check first; practise only gaps (null safety, Future/async likely). Verified by small Dart exercises in `test/` and teach-backs.
- [ ] **Stage 2 — Core Flutter with static data.** One APOD-style screen from a hard-coded sample. Verified by a widget test and running the app.
- [ ] **Stage 3 — API integration.** Fetch today's APOD with Dio, manual `fromJson`. Verified by a model unit test on a saved sample JSON and a manual run.
- [ ] **Stage 4 — Loading, success, error, empty, retry.** With setState first. Verified by widget tests per state.
- [ ] **Stage 5 — State management.** Refactor the working feature to a Cubit, then discuss BLoC. Verified by cubit tests and unchanged behavior.
- [ ] **Stage 6 — Architecture.** Introduce data/domain/presentation layers only where a second feature or test need justifies them.
- [ ] **Stage 7 — Persistence.** Favorites with sqflite (scope TODO).
- [ ] **Stage 8 — Production readiness.** Tests, error handling, security review, performance, final architecture review.

## 4. Verified checkpoints

### Stage 0 — Scaffold (complete)
- Commits: `911a0c6` Add AI handoff kit; `54f51e3` Create Flutter project scaffold
- Verified by: owner ran `flutter analyze` (No issues found) and `flutter test` (+1: All tests passed) in their local clone on Windows, 2026-12-07
- Notes: stock Flutter 3.50 template; Material from the `material_ui` package
- AI tooling check, 2026-12-10: Portable AI Instructions loaded with version 3.0.2 matching the skill metadata; Superpowers plugin skills available

### Stage 1 — Knowledge check and first exercise (in progress)
- Commit: Stage 1 checkpoint (2026-12-09), adds `test/planet_test.dart` (`Planet` class, named and nullable parameters)
- Verified by: `dart format` (0 changed), `flutter analyze` (No issues found), `flutter test test\planet_test.dart` (+1 passed, run by Claude and by the owner); a deliberate-failure demo showed the test catches a non-null nickname
- Notes: the exercise was written by Claude at the owner's request and reviewed by the owner; knowledge-check results are in `docs/LEARNING_LOG.md`

### Stage 1 — Async exercise (owner-written)
- Commit: async-exercise checkpoint (2026-12-09), adds `fetchMars()` and an async test to `test/planet_test.dart`
- Verified by: `dart format` clean, `flutter analyze` (No issues found), `flutter test` (+3: All tests passed); the owner broke each test on purpose and read the failures
- Notes: written by the owner from a fill-in-the-blank template, with review of two compiler errors

### Stage 1 — List and Map (owner-written map test)
- Commit: map-exercise checkpoint (2026-12-09), adds the test `a map finds a value by its key` to `test/planet_test.dart`
- Verified by: `dart format` clean, `flutter analyze` (No issues found), `flutter test` (+4: All tests passed)

### Stage 1 — Complete (map to object, null safety refresher)
- Commit: Stage 1 completion (2026-12-10), finishes the test `Planet from a map without a nickname` in `test/planet_test.dart`
- Verified by: `dart format` clean, `flutter analyze` (No issues found), `flutter test` (+6: All tests passed), run by the owner and by Claude
- Notes: Earth test edited by the owner; null-safety teach-backs recorded in `docs/LEARNING_LOG.md`; `var`/`final`/`const` explained but the owner chose to move on before the teach-back

## 5. Current working-tree state

Windows copy, 2026-12-10: `main` clean after the Stage 1 completion commit; everything up to `2681ad4` is on GitHub, later commits only after the owner pushes. WSL Git shows false changes on every file (CRLF vs LF); use Windows Git (`git.exe`). Only `env/example.json` exists in `env/`.

## 6. Known issues and open questions

- APOD backend changed: the `nasa/apod-api` README (read 2026-12-07) says the service now forwards to a WordPress endpoint and documents new fields (`post_id`, `permalink`, `basic_html`). Fetch a live response before designing the model.
- NASA API rate limits not verified from a primary source yet.
- Feature spec for the first screen not confirmed. The owner prefers planets over APOD for lesson examples (2026-12-09); whether the app's first feature changes to planets is open, and a NASA planets data source has not been checked.
- Repository is public: `LEARNING_LOG.md` holds concepts and status only.
