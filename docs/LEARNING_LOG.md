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
| Nullable types (`String?`) | Practicing | Explained `?` allows null; corrected below |
| Future, async/await, `.then` | Practicing | Predicted `A, B, Mars` and explained that `.then` does not wait; filled in `async`/`await` correctly in an async test (guided) |
| Reading test failures (Expected vs Actual, line number) | Can Apply | Broke both planet tests on purpose, read the output, fixed them |
| `List` and index from 0 | Can Explain | Answered `planets[2]` is `'Earth'` because the index starts at 0 |
| `Map` lookup by key (`map['key']`) | Practicing | Wrote `mars['nickname']` in a test after three attempts; explained a missing key gives `null` |
| `!` (non-null assertion) | Practicing | Explained `earth['nickname']!` crashes; needed the correction that `!` causes the crash, not the missing key |
| Reading compiler errors (`file:line:column`) | Practicing | Fixed a missing `)` and a test placed outside `main()` from the error messages (guided) |

## Corrected misconceptions

- "`?` means null cannot cause an error" → `?` allows null and moves the error to compile time: Dart forces null to be handled before use.
- Wrote types and `=` when calling a constructor (`string name='mars'`), then two calls for one object → a call uses `name: value` only, all arguments inside one `Planet(...)`.
- Used `mars.nickname` on a `Map` → `.` reads a field of an object; `[' ']` reads a key of a map (unlike JavaScript, Dart does not mix them).
- Put a practice map inside the `Planet` class → anything in a class belongs to every object; practice values go in a test.
- "A missing key causes an error" → a lookup just returns `null` (its type is already `String?`); the error comes only when that value goes where a non-null `String` is required, or from `!`.
- Ran `flutter test` expecting it to format, and `flutter run` on a test file → `dart format` formats, `flutter test` runs tests, `flutter run` launches the app.

## Needs reinforcement

- Future, async/await: applied once with fill-in-the-blank guidance; next, write an async function and test without a template.
- Formatting vs analysis vs tests: just introduced (2026-12-09).
- Building an object from a map (`Planet(name: json['name']!, ...)`): attempted once, owner did not know yet; reteach before Stage 3.
- Teaching note: a lesson that combined three new ideas did not land; one concept per step, with a plain-language analogy (the labelled-drawers cabinet), worked.

## Concepts to learn by stage

- Stage 1: variables and types, functions and named parameters, classes and constructors, List and Map, null safety, Future/async/await (skip parts the knowledge check shows are solid)
- Stage 2: main() and runApp(), StatelessWidget, StatefulWidget, widget tree, BuildContext, setState(), lifecycle, layout basics
- Stage 3: HTTP, Dio, JSON, Map<String, dynamic>, manual fromJson, models
- Stage 4: loading/success/error/empty states, retry, async UI updates
- Stage 5: local vs app state, Cubit, BLoC, BlocProvider, BlocBuilder, BlocListener
- Stage 6: layers, entity vs model, repository interface and implementation, use cases, dependency injection
- Stage 7: local storage, SQLite, CRUD, local data sources
- Stage 8: unit, widget and integration tests, error handling, security, performance
