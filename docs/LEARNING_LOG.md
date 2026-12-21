# Learning Log

> A durable record of concepts the owner has learned and explained in their own words. Update after understanding is demonstrated, not merely after code is copied. This repository is public: record concepts and status only; keep personal evidence in a private location.

## Learning approach

Feynman method:

1. Learn one concept.
2. Explain it simply.
3. Find and correct gaps.
4. Apply it in the project.
5. Verify it with a command, manual check, or automated test.

Status levels: New, Practicing, Can Explain, Can Apply. Passing tests or compiling code does not raise a status.

## Bridge from what I already know

These are starting comparisons, to be checked during lessons. Each one breaks down somewhere; the lesson should say where.

| New concept | Familiar equivalent (Laravel/web) | Where it breaks down |
|---|---|---|
| Widget tree | Blade view and its components | Widgets rebuild in memory on the device; there is no server render per request |
| `fromJson` model | Eloquent model casting / API Resource | No ORM; you map every field by hand |
| Dio service | Laravel `Http` facade / Guzzle | Runs on the user's device, so any key in it ships with the app |
| `--dart-define` | `.env` + `config()` | Values are compiled into the app, not read on a server |
| Cubit | Controller holding state | Lives across rebuilds and emits states to the UI |
| Repository | Repository / service class | Same idea; add it only when it earns its place |

## Confirmed foundations

| Concept | Status | Evidence (2026-12-09) |
|---|---|---|
| Named parameters (`{}`, `required`, optional named = nullable or default) | Can Explain | Explained why an optional field needs `?`; wrote `Planet(name: 'Neptune')` |
| Nullable types (`String?`) | Can Explain | 2026-12-10: explained that Dart rejects `.length` on `String?` at compile time because of the type, not the value; predicted compile/run results for `a.length` and `a?.length` |
| Future, async/await, `.then` | Practicing | Predicted `A, B, Mars` and explained that `.then` does not wait; filled in `async`/`await` correctly in an async test (guided) |
| A test can fail because the expectation is wrong, not the code | Practicing | Earth test expected `'Rocky planet'`, got `null`; corrected the expectation |
| Reading test failures (Expected vs Actual, line number) | Can Apply | Broke both planet tests on purpose, read the output, fixed them |
| `List` and index from 0 | Can Explain | Answered `planets[2]` is `'Earth'` because the index starts at 0 |
| `Map` lookup by key (`map['key']`) | Practicing | Wrote `mars['nickname']` in a test after three attempts; explained a missing key gives `null` |
| Map lookup type is `String?` even for `Map<String, String>` | Can Explain | "Dart can't know which key will be found, so it uses `String?` in advance, the safest thing" (wording fix: the result is null, not the key) |
| `!` (non-null assertion) | Can Explain | 2026-12-10: "`a!.length` compiles because it turns the type into String, but it crashes when it runs because of the null value" (after two corrections) |
| Missing map key passed to a `String?` parameter gives `null`, no crash | Can Explain | 2026-12-10: "X doesn't crash because the nickname slot is type `String?`, so null fits"; picked `data['nickname']!` as the crashing line |
| Model vs entity | Can Explain | 2026-12-10: "we only change the models ... the datashape from nasa api ... the entity is the datashape inside our own app. apodscreen doesn't need to change because it is connected to entity" (refined: the change sits in `fromJson`) |
| Reading compiler errors (`file:line:column`) | Practicing | Fixed a missing `)` and a test placed outside `main()` from the error messages (guided) |

## Corrected misconceptions

- "`?` means null cannot cause an error" → `?` allows null and moves the error to compile time: Dart forces null to be handled before use.
- Wrote types and `=` when calling a constructor (`string name='mars'`), then two calls for one object → a call uses `name: value` only, all arguments inside one `Planet(...)`.
- Used `mars.nickname` on a `Map` → `.` reads a field of an object; `[' ']` reads a key of a map (unlike JavaScript, Dart does not mix them).
- Put a practice map inside the `Planet` class → anything in a class belongs to every object; practice values go in a test.
- "A missing key causes an error" → a lookup just returns `null` (its type is already `String?`); the error comes only when that value goes where a non-null `String` is required, or from `!`.
- Wrote `String!` as a fix → `?` goes on types, `!` goes on values; there is no `String!` type (2026-12-10).
- "Code with `!` does not compile" → `!` always passes the compiler; the null check moves to run time (2026-12-10).
- Ran `flutter test` expecting it to format, and `flutter run` on a test file → `dart format` formats, `flutter test` runs tests, `flutter run` launches the app.

## Needs reinforcement

- Future, async/await: applied once with fill-in-the-blank guidance; next, write an async function and test without a template.
- Formatting vs analysis vs tests: just introduced (2026-12-09).
- Building an object from a map: Mars test fixed by Claude at the owner's request (owner first typed literal values, so the map was unused; analyzer caught it). Earth test written and finished by the owner (2026-12-10), passing.
- Task 2 (2026-12-10), applied with guidance: `StatelessWidget` and `build`, `Text` wraps a `String` (fixed `title: 'NASA Explorer'` from the error), collection `if`, a local variable to promote `apod.credit` (saw the `String?` error first), `SingleChildScrollView` + `Padding`, matching brackets (needed help). Not yet checked: `if ... else` in a list, `&&`, `Image.network` and `errorBuilder` (written by Claude, explained only).
- Task 4 (2026-12-14), applied with guidance: `StatefulWidget` vs `StatelessWidget`, the `State` class, `setState` runs `build` again (scoreboard analogy), `widget.apod`, `maxLines` + `TextOverflow.ellipsis`, `find.byKey`, `MaterialApp` title vs `AppBar` title. Removed `setState` on purpose, saw both new tests fail, then restored it.
- Stage 3 Tasks 3-5 (2026-12-16 to 2026-12-17), applied with guidance: `factory` `fromJson`, `Map<String, dynamic>`, `as String` guards, reading a stack trace, Dio, interceptors to fake the network in tests, constructor injection, `async` `main`. Not yet checked by teach-back.
- Stage 4 Tasks 1-3 (2026-12-17 to 2026-12-18), applied with guidance: `initState` (no `setState` inside it), `mounted` after `await`, async loading with `setState`, `try` / `on DioException catch` / `catch`, `DioExceptionType`, Retry clearing old state, the Bloc flow Event → Bloc → State → UI (see Mental models), composition vs separation of concerns, the request and response paths of the app. Not yet checked by teach-back.
- Stage 4 Tasks 3-5 (2026-12-18 to 2026-12-21), applied with guidance: `initState` (no `setState` inside), `mounted` after `await`, `try` / `on DioException catch` / `catch`, `DioExceptionType` and friendly messages, Retry clearing old state, the 4 states (loading, error, empty, success) as messages to the user, test doubles (`FakeApodService`), Dio timeouts (`connectTimeout`, `receiveTimeout`), composition vs separation of concerns, Event → Bloc → State → UI. Experiment: removing `if (!mounted) return;` kept every test green, so tests prove only what they check. Not yet checked by teach-back.
- `const` constructor with `final` fields (why both): explained 2026-12-10 with the `Apod` class; not yet checked by teach-back.
- Editor saves: three times on 2026-12-10 a file on disk did not match the editor (unsaved, or an old tab saved over a fix). Suggested Auto Save; check the file on disk when a fix seems to have no effect.
- `var`, `final`, `const`: explained 2026-12-10; teach-back skipped by the owner's choice, so not yet checked. Ask the A/B/C/D prediction (reassign, change type, reassign `final`, `const DateTime.now()`) before Stage 2 uses `const` widgets.
- Teaching note: a lesson that combined three new ideas did not land; one concept per step, with a plain-language analogy (the labelled-drawers cabinet), worked.

## Mental models

### Bloc flow: Event → Bloc → State → UI (2026-12-18)

"Something happens → someone thinks → the situation changes → you see it."

```text
        ┌──────────── EVENT (tap Retry) ◄──────────┐
        ▼                                           │
   BLOC (does the work)                        UI (shows it, has buttons)
        │                                           ▲
        └──────────► STATE (new situation) ─────────┘
```

| Piece | Question it answers | Today in `lib/apod_loader.dart` (Stage 4) | Stage 5 file |
|---|---|---|---|
| Event | What just happened? | `initState` → `_load()` (screen opened); Retry tap → `_retry()` | `feed_event.dart` (`FeedRequested`, `FeedRetried`) |
| Bloc | Given the event, do the work and decide the new state | `_load()`, `_retry()`, `_messageFor()` with `try`/`catch` | `feed_bloc.dart` |
| State | What is the situation now? | `_loading`, `_error`, `_apods` | `feed_state.dart` (`FeedLoading`, `FeedError`, `FeedEmpty`, `FeedSuccess`) |
| UI | Show the state | `build()` choosing spinner / error / empty / `ApodScreen` | stays in the screen (`BlocBuilder`) |

`setState(...)` in Stage 4 becomes `emit(...)` in Stage 5: both mean "the situation changed, redraw". Order matters: the Bloc creates the State, so it is Event → Bloc → State → UI, and the UI fires the next Event.

## Concepts to learn by stage

- Stage 1: variables and types, functions and named parameters, classes and constructors, List and Map, null safety, Future/async/await (skip parts the knowledge check shows are solid)
- Stage 2: main() and runApp(), StatelessWidget, StatefulWidget, widget tree, BuildContext, setState(), lifecycle, layout basics
- Stage 3: HTTP, Dio, JSON, Map<String, dynamic>, manual fromJson, models
- Stage 4: loading/success/error/empty states, retry, async UI updates
- Stage 5: local vs app state, Cubit, BLoC, BlocProvider, BlocBuilder, BlocListener
- Stage 6: layers, entity vs model, repository interface and implementation, use cases, dependency injection
- Stage 7: local storage, SQLite, CRUD, local data sources
- Stage 8: unit, widget and integration tests, error handling, security, performance
