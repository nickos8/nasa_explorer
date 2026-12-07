# nasa_explorer — Project Memory

> Permanent technical handoff and resume point.
>
> Future assistant: read `AGENTS.md` and every document it references before changing the project. Inspect the working tree and tests because GitHub cannot contain uncommitted local work. Never document secrets.

**Last updated:** 2026-12-07
**Repository:** `nickos8/nasa_explorer` (public)
**Default branch:** `main` (no commits yet)
**Latest verified commit:** none yet
**Current stage:** Stage 0 — Project initialization (in progress)
**Next exact task:** Owner runs `flutter --version` and `flutter doctor` on their machine and shares the output.
**Working tree at checkpoint:** `main` holds only the AI kit (AGENTS.md, CLAUDE.md, docs/, .gitignore, env/example.json); no Flutter app yet

## 1. Purpose

A Flutter app built on NASA Open APIs, used as the vehicle for the owner to master Dart and Flutter. Success means the owner can build, explain, debug and maintain each part independently. First feature candidate: Astronomy Picture of the Day (APOD), pending a confirmed feature spec.

## 2. Technology and environment

| Layer | Technology | Responsibility |
|---|---|---|
| App | Flutter, Dart (versions TODO) | UI and app logic |
| HTTP | Dio | Calls to NASA APIs |
| State (Stage 5+) | flutter_bloc, only when justified | App state |
| Local storage (Stage 7+) | sqflite, only when justified | Favorites |
| External APIs | NASA APOD (`https://api.nasa.gov/planetary/apod`) | Astronomy content |
| Version control | Git and GitHub | History, backup, handoff |

Environment notes: TODO (OS, shell, emulator or device). Setup on 2026-12-07 ran in a Claude cloud container, not on the owner's machine.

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

_None yet._

## 5. Current working-tree state

First commit on `main` adds the AI kit only (2026-12-07). Next: owner clones and runs `flutter create --project-name nasa_explorer .` in the clone. Local state on the owner's machine unknown.

## 6. Known issues and open questions

- APOD backend changed: the `nasa/apod-api` README (read 2026-12-07) says the service now forwards to a WordPress endpoint and documents new fields (`post_id`, `permalink`, `basic_html`). Fetch a live response before designing the model.
- NASA API rate limits not verified from a primary source yet.
- Feature spec for the first screen not confirmed.
- Repository is public: `LEARNING_LOG.md` holds concepts and status only.
