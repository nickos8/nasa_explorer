# nasa_explorer — Project Memory

> Permanent technical handoff and resume point.
>
> Future assistant: read `AGENTS.md` and every document it references before changing the project. Inspect the working tree and tests because GitHub cannot contain uncommitted local work. Never document secrets.

**Last updated:** 2026-12-21
**Repository:** `nickos8/nasa_explorer` (public)
**Default branch:** `main`
**Source of truth:** the Windows copy `C:\Users\BCE-IT\repos\nasa_explorer` (WSL path `/mnt/c/Users/BCE-IT/repos/nasa_explorer`). Run Flutter and Git there; the separate WSL clone was removed 2026-12-09.
**Latest verified state:** 2026-12-21, Windows copy, Stage 4 complete: `dart format .` (3 files reformatted: `lib/apod_loader.dart`, `lib/main.dart`, `test/widget_test.dart`), `flutter analyze` (No issues found), `flutter test` (+29: All tests passed). Last manual run: 2026-12-21 on the Android emulator (Medium Phone API 37): spinner, then today's APOD; offline start shows the error and Retry, and Retry recovers. Commit hash: see `git log`.
**Current stage:** Stage 5 — State management with Bloc (not started). Stages 0 to 4 complete. Portable AI Instructions 3.0.2 (proposed), installed at `~/.claude/skills/portable-ai-instructions/` from the unmerged `feat/skill-first-v3.0.2` branch, loaded and version-matched 2026-12-14
**Next exact task:** Write the Stage 5 plan (FeedBloc with sealed events and states, modelled on pokemon_v2)

**Weekend schedule (agreed 2026-12-11):** two sessions a day, 2 to 3 hours apart. Each starts with a 5-minute recall of the previous session and ends with commit and push. If energy is low, swap the session for light review or skip it.

| Day | Session | Time | Goal |
|---|---|---|---|
| Sat 2026-12-12 | 1 | 9:00-10:30 am | Teach-back on the picture/video branch and `errorBuilder`; Stage 2 Task 3 (app opens on `ApodScreen`, run in Chrome) |
| Sat 2026-12-12 | 2 | 2:00-3:00 pm | Stage 2 Task 4 (Read more / Show less, `StatefulWidget`, `setState`); close Stage 2 |
| Sun 2026-12-13 | 3 | 9:00-10:00 am or after church | Stage 3 start: HTTP and JSON basics, save a real feed response as `test/fixtures/apod_feed_sample.json`, write the Stage 3 plan |
| Sun 2026-12-13 | 4 | 2:00-3:00 pm | Owner writes `fromJson` with tests on the saved fixture |
**Working tree at checkpoint:** `main` clean after the Stage 4 completion commit; push state: check `git status -sb`

## 1. Purpose

A Flutter app built on NASA Open APIs, used as the vehicle for the owner to master Dart and Flutter. Success means the owner can build, explain, debug and maintain each part independently. First feature candidate: Astronomy Picture of the Day (APOD), pending a confirmed feature spec.

## 2. Technology and environment

| Layer | Technology | Responsibility |
|---|---|---|
| App | Flutter 3.50.0 stable, Dart 3.14.0 (SDK `^3.14.0`) | UI and app logic |
| HTTP | Dio | Calls to NASA APIs |
| State (Stage 5+) | flutter_bloc (Bloc with events, as in pokemon_v2) | App state |
| Local storage (Stage 7+) | sqflite, only when justified | Favorites |
| External APIs | NASA APOD feed (`https://science.nasa.gov/wp-json/wp/v2/apod-basic`, no key) | Astronomy content |
| Version control | Git and GitHub | History, backup, handoff |

Environment notes: Windows; Android toolchain and Chrome OK; Visual Studio missing (desktop builds not needed). Android emulator Medium Phone API 37 works (2026-12-14). AI framework setup on 2026-12-07 ran in a Claude cloud container. Claude Code runs in WSL: the Windows Flutter cannot run on WSL paths (CRLF scripts, UNC paths), but runs from WSL via `cmd.exe /c "cd /d C:\Users\BCE-IT\repos\nasa_explorer && flutter test"`. From WSL, run Git on the Windows copy with `-c core.autocrlf=true`, or every file shows as modified.

## 3. Roadmap

Mark a stage `[x]` only after it is verified. Add the commit hash in section 4. Detailed plans live in `docs/superpowers/plans/`, not here.

- [x] **Stage 0 — Initialization.** Framework active locally, Flutter installed, project created, kit committed. Verified by `flutter doctor`, `flutter test` on the default app, and skill/plugin checks.
- [x] **Stage 1 — Core Dart.** Knowledge check first; practise only gaps (null safety, Future/async likely). Verified by small Dart exercises in `test/` and teach-backs.
- [x] **Stage 2 — Core Flutter with static data.** One APOD-style screen from a hard-coded sample. Verified by a widget test and running the app.
- [x] **Stage 3 — API integration.** Fetch the APOD feed with Dio, manual `fromJson`. Verified by a model unit test on a saved sample JSON and a manual run.
- [x] **Stage 4 — Loading, success, error, empty, retry.** With setState first. Verified by widget tests per state.
- [ ] **Stage 5 — State management.** Refactor the working feature to Bloc with sealed events and states, modelled on pokemon_v2's `CollectionBloc`. Verified by bloc tests and unchanged behavior.
- [ ] **Stage 6 — Architecture.** Move to the pokemon_v2 layout (target in `docs/DECISIONS.md`, 2026-12-10): data/domain/presentation, repository interfaces returning `Either`, fake repositories in tests.
- [ ] **Stage 7 — Persistence.** Favorites with sqflite: save an APOD, list saved entries, edit a personal note, delete.
- [ ] **Stage 8 — Production readiness.** Tests, error handling, security review, performance, final architecture review.

## 4. Verified checkpoints

### Stage 4 — Task 5: app starts at once (Stage 4 complete)
- Commit: "Start the app at once with loading, error, empty and retry; complete Stage 4" (2026-12-21), changes `lib/main.dart` (`void main`, no `await`; `Dio` with `connectTimeout` 10 s and `receiveTimeout` 20 s; `MyApp(service: ApodService(dio))`; `home: ApodLoader(service: service)`), `test/widget_test.dart` (pumps `MyApp(service: FakeApodService([[sampleImageApod]]))`, then `pump`) and `lib/apod_loader.dart` (reformatted only), plus the Stage 4 doc close-out
- Verified by: `dart format .` (3 files reformatted), `flutter analyze` (No issues found), `flutter test` (+29: All tests passed); manual run on the Android emulator (Medium Phone API 37): spinner, then today's APOD
- Offline check (fixed): Airplane mode on + restart showed the spinner, then "Couldn't reach NASA. Check your internet connection." and Retry; Airplane mode off + Retry showed today's APOD. This fixes the Stage 3 offline-start problem (found 2026-12-17: `main` awaited the feed, the request failed, and `runApp` was never reached).

### Stage 4 — Task 4: empty state
- Commits: `1007155` Add empty state to ApodLoader; `cce4660` Tidy ApodLoader comments
- Verified by: the empty-state test passes; included in the +29 passing on 2026-12-21

### Stage 4 — Task 3: error state and Retry
- Commits: `df8ecee` WIP: Task 3 error and Retry (tests failing); `a4ca63d` Fix Retry test and complete Task 3 (error and Retry). Changes `lib/apod_loader.dart` (`try` / `on DioException catch` / `catch`, `_retry()`, `_messageFor()`, error view with a Retry `FilledButton`) and `test/apod_loader_test.dart` (`noInternet` `DioException`, error and Retry tests)
- Verified by: the error and Retry tests pass; included in the +29 passing on 2026-12-21
- Notes: the Retry test first expected a spinner right after tapping Retry. The fake answers instantly, so no spinner frame appears; the test was fixed to check the result instead. Step 5 experiment done: removing `if (!mounted) return;` from the error branch kept every test green, showing that tests prove only what they check; the line was restored.

### Stage 4 — Task 2: `ApodLoader` loading and success
- Commit: `3a283d2` Add Apploader with loading and success states (2026-12-18; "Apploader" is a typo for ApodLoader in the message), adds `lib/apod_loader.dart` and `test/apod_loader_test.dart`, plus a `docs/LEARNING_LOG.md` update
- Verified by: the loading and success tests pass; included in the +29 passing on 2026-12-21
- Notes: `initState` starts `_load()` (no `setState` inside `initState`); `if (!mounted) return;` after `await`

### Stage 4 — Task 1: Stage 4 plan and `FakeApodService`
- Commit: `1f8f66c` Add Stage 4 plan and FakeApodService (2026-12-17), adds `docs/superpowers/plans/2026-12-17-stage-4-loading-states.md` and `test/fakes/fake_apod_service.dart`
- Verified by: `flutter analyze` (No issues found), per plan Step 2; no test uses the fake until Task 2
- Notes: the fake returns a list or throws, in order, and counts `calls`


### Stage 3 — Task 2: `htmlToText`
- Commit: `11b609f` (2026-12-15), adds `lib/html_to_text.dart` and `test/html_to_text_test.dart`
- Verified by: `dart format` clean, `flutter analyze` (No issues found), `flutter test` (+19: All tests passed)
- Notes: owner typed the tests and wrote the function in three parts (tags, entities, spaces), watching tests pass one at a time

### Stage 3 — Task 5: app opens on today's APOD (Stage 3 complete)
- Commit: "Open the app on today's APOD and complete Stage 3" (2026-12-17), changes `lib/main.dart` (`main` is `async`, awaits `ApodService(Dio()).fetchRecent()`, runs `MyApp(apod: apods.first)`; `MyApp` takes a required `Apod`), `test/widget_test.dart` (pumps `MyApp(apod: sampleImageApod)`, so it never needs the network) and `lib/apod.dart` (`// NEW` comments removed only), plus the Stage 3 doc close-out
- Verified by: `dart format .` (3 files reformatted), `flutter analyze` (No issues found), `flutter test` (+24: All tests passed); manual run on the Android emulator (Medium Phone API 37): today's real APOD showed ("Geminids Between Winter Walnut Trees", 2026-12-17, credit Eder Galway), clean text, Read more works
- Offline check (Step 6): with Airplane mode on, the app could not start (see Known issues). Not fixed on purpose: Stage 4 fixes it.

### Stage 3 — Task 4: `ApodService` with Dio
- Commit: `924f3e6` Add ApodService with Dio (2026-12-16), adds `lib/apod_service.dart` and `test/apod_service_test.dart`, adds `dio` to `pubspec.yaml` and `pubspec.lock`
- Notes: the test fakes the network with a Dio interceptor; the service receives its `Dio` through the constructor

### Stage 3 — Task 3: `Apod.fromJson`
- Commit: `319a6d1` Add Apod.fromJson with ficture tests (2026-12-16; "ficture" is a typo in the message), adds `Apod.fromJson` to `lib/apod.dart` and finishes the fixture tests in `test/apod_test.dart`
- Notes: the four failing tests were written 2026-12-15 by Claude at the owner's request and reviewed by the owner; `fromJson` reads `Map<String, dynamic>` with `as String` guards and decides picture vs video by `media_type`

### Stage 3 — Task 1: feed fixture and picture URL rule
- Commit: "Save APOD feed fixture and Stage 3 plan" (2026-12-15), adds `test/fixtures/apod_feed_sample.json` and the Stage 3 plan (`docs/superpowers/plans/2026-12-14-stage-3-apod-feed.md`, Task 1 Steps 1 to 3 ticked), plus the picture URL rule in `docs/DECISIONS.md`
- Saved: 3 entries from the live feed (fetched 2026-12-15): 2026-12-14 "Wings of the Seagull Nebula" (image), 2026-12-13 "Geminid Meteors over MAGIC Telescopes" (image), 2026-12-09 "Gaia Discovers Thousands of Potential Exoplanets" (video); `basic_html` removed, every other field as NASA sent it
- Verified by: the file parses as JSON, top level is a list of 3, UTF-8 without a BOM (first byte `[`); `flutter analyze` and `flutter test` rerun with no code changes (results below in "Latest verified state")
- Notes: picture rule checked on `Seagull_Wan_4718.jpg`: only the `dynamicimage/assets/` form + `?w=1200&fit=clip` resizes (1200×788). The video entry's `hdurl` holds a still-picture URL, so `fromJson` must decide by `media_type`. Fixture written by Claude at the owner's request.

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

### Stage 2 — Task 4: Read more / Show less (Stage 2 complete)
- Commit: "Add Read more toggle and complete Stage 2" (2026-12-14), changes `lib/apod_screen.dart` and `test/apod_screen_test.dart`, plus the Stage 2 doc close-out
- Verified by: `dart format .` (4 files reformatted, then clean), `flutter analyze` (No issues found), `flutter test` (+16: All tests passed); manual run on the Android emulator (Medium Phone API 37), Read more / Show less work
- Notes: `ApodScreen` converted to a `StatefulWidget` with the VS Code quick fix; `_expanded`, `setState` and the `TextButton` written by the owner with guidance. Plan Step 5 done: the owner removed `setState`, saw both new tests fail, then restored it. Concepts in `docs/LEARNING_LOG.md`.

### Stage 2 — Task 3: app opens on `ApodScreen`
- Commit: `3cf0e26` Open app on ApodScreen (Stage 2 Task 3), rewrites `lib/main.dart` (title `NASA Explorer`, `home: ApodScreen(apod: sampleImageApod)`) and replaces the counter test in `test/widget_test.dart`
- Verified by: no results recorded at the time; the Task 4 checks above (+16 passed) include its test
- Notes: the plan's Chrome manual run was not recorded; the app was run on the Android emulator during Task 4

### Stage 2 — Task 2: `ApodScreen` shows one entry
- Commit: Task 2 (2026-12-10), adds `lib/apod_screen.dart` and `test/apod_screen_test.dart`, plus the pokemon_v2 architecture decision
- Verified by: `dart format` (0 changed), `flutter analyze` (No issues found), `flutter test` (+14: All tests passed), run by Claude
- Notes: tests typed by the owner; title, date, credit, explanation, `SingleChildScrollView` and `Padding` written by the owner (closing brackets fixed by Claude); picture/video branch and `errorBuilder` written by Claude at the owner's request (low energy, end of day) and explained afterwards. Plan Step 5 (owner breaks a test on purpose) skipped.

### Stage 2 — Task 1: `Apod` class and samples
- Commit: Task 1 (2026-12-10), adds `lib/apod.dart`, `lib/sample_apods.dart`, `test/apod_test.dart`, the Stage 2 plan and the APOD decision
- Verified by: `dart format` (0 changed), `flutter analyze` (No issues found), `flutter test` (+9: All tests passed), run by the owner and by Claude
- Notes: tests and samples typed by the owner; `lib/apod.dart` syntax fixed by Claude at the owner's request

### Stage 1 — Complete (map to object, null safety refresher)
- Commit: Stage 1 completion (2026-12-10), finishes the test `Planet from a map without a nickname` in `test/planet_test.dart`
- Verified by: `dart format` clean, `flutter analyze` (No issues found), `flutter test` (+6: All tests passed), run by the owner and by Claude
- Notes: Earth test edited by the owner; null-safety teach-backs recorded in `docs/LEARNING_LOG.md`; `var`/`final`/`const` explained but the owner chose to move on before the teach-back

## 5. Current working-tree state

Windows copy, 2026-12-21: `main` after the Stage 4 completion commit, pushed to `origin/main`. WSL Git shows false changes on every file (CRLF vs LF); use Windows Git (`git.exe`). Only `env/example.json` exists in `env/`.

## 6. Known issues and open questions

- APOD backend changed: the old `api.nasa.gov/planetary/apod` endpoint timed out on 2026-12-10; the app uses the WordPress feed instead (field facts in `docs/DECISIONS.md`). Original note (2026-12-07): the `nasa/apod-api` README says the service now forwards to a WordPress endpoint and documents new fields (`post_id`, `permalink`, `basic_html`). Fetch a live response before designing the model.
- Rate limits of the APOD feed not documented or verified.
- Feature confirmed 2026-12-10: APOD feed plus favorites with a personal note (see `docs/DECISIONS.md`). Planets were considered and dropped.
- Repository is public: `LEARNING_LOG.md` holds concepts and status only.
