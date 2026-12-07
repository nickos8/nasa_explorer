# nasa_explorer — Project Memory

> Permanent technical handoff and resume point.
>
> Future assistant: read `AGENTS.md` and every document it references before changing the project. Inspect the working tree and tests because GitHub cannot contain uncommitted local work. Never document secrets.

**Last updated:** 2026-12-07
**Repository:** `nickos8/nasa_explorer` (public)
**Default branch:** `main` (no commits yet)
**Latest verified commit:** `54f51e3` Create Flutter project scaffold (owner's Windows clone, 2026-12-07: `flutter analyze` no issues; `flutter test` 1/1 passed)
**Current stage:** Stage 0 — Project initialization (in progress)
**Next exact task:** Stage 1 Day 1, cycle 2: Dart diagnostic (plan in `docs/superpowers/plans/`, pending owner approval).
**Working tree at checkpoint:** `main` holds the AI kit plus the default Flutter scaffold

## 1. Purpose

A Flutter app built on NASA Open APIs, used as the vehicle for the owner to master Dart and Flutter. Success means the owner can build, explain, debug and maintain each part independently. First feature candidate: Astronomy Picture of the Day (APOD), pending a confirmed feature spec.

## 2. Technology and environment

| Layer | Technology | Responsibility |
|---|---|---|
| App | Flutter 3.50.0 stable, Dart (SDK `^3.14.0`) | UI and app logic |
| HTTP | Dio | Calls to NASA APIs |
| State (Stage 5+) | flutter_bloc, only when justified | App state |
| Local storage (Stage 7+) | sqflite, only when justified | Favorites |
| External APIs | NASA APOD (`https://api.nasa.gov/planetary/apod`) | Astronomy content |
| Version control | Git and GitHub | History, backup, handoff |

Environment notes: Windows; Android toolchain and Chrome OK; Visual Studio missing (desktop builds not needed). Emulator/device TODO. AI framework setup on 2026-12-07 ran in a Claude cloud container.

## 3. Roadmap

Mark a stage `[x]` only after it is verified. Add the commit hash in section 4. Detailed plans live in `docs/superpowers/plans/`, not here.

- [ ] **Stage 0 — Initialization.** Framework active locally, Flutter installed, project created, kit committed. Verified by `flutter doctor`, `flutter test` on the default app, and skill/plugin checks.
- [ ] **Stage 1 — Core Dart.** Knowledge check first; practise only gaps (null safety, Future/async likely). Verified by small Dart exercises in `test/` and teach-backs.
- [ ] **Stage 2 — Core Flutter with static data.** One APOD-style screen from a hard-coded sample. Verified by a widget test and running the app.
- [ ] **Stage 3 — API integration.** Fetch today's APOD with Dio, manual `fromJson`. Verified by a model unit test on a saved sample JSON and a manual run.
- [ ] **Stage 4 — Loading, success, error, empty, retry.** With setState first. Verified by widget tests per state.
- [ ] **Stage 5 — State management.** Refactor the working feature to a Cubit, then discuss BLoC. Verified by cubit tests and unchanged behavior.
- [ ] **Stage 6 — Architecture.** Introduce data/domain/presentation layers only where a second feature or test need justifies them.
- [ ] **Stage 7 — Persistence.** Favorites with sqflite (scope TODO).
- [ ] **Stage 8 — Production readiness.** Tests, error handling, security review, performance, final architecture review.

## 4. Verified checkpoints

### Stage 0 — Scaffold (partial: AI tooling on owner's machine not yet verified)
- Commits: `911a0c6` Add AI handoff kit; `54f51e3` Create Flutter project scaffold
- Verified by: owner ran `flutter analyze` (No issues found) and `flutter test` (+1: All tests passed) in their local clone on Windows, 2026-12-07
- Notes: stock Flutter 3.50 template; Material from the `material_ui` package

## 5. Current working-tree state

`911a0c6` AI kit, `54f51e3` Flutter scaffold (2026-12-07). Reviewed from GitHub: kit unchanged, scaffold is the stock template, no secrets or foreign code. Local state on the owner's machine not inspected.

## 6. Known issues and open questions

- APOD backend changed: the `nasa/apod-api` README (read 2026-12-07) says the service now forwards to a WordPress endpoint and documents new fields (`post_id`, `permalink`, `basic_html`). Fetch a live response before designing the model.
- NASA API rate limits not verified from a primary source yet.
- Feature spec for the first screen not confirmed.
- Repository is public: `LEARNING_LOG.md` holds concepts and status only.
