# Stage 4: Loading, Success, Error, Empty, Retry Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Project override (`AGENTS.md`):** the owner is learning Flutter. The owner writes the code; the assistant explains one concept per step, reviews, and runs checks. Do not write to the owner's files unless asked. Commit only after the owner approves.

**Goal:** The app starts at once and always tells the user what is happening: a spinner while the feed loads, the APOD on success, a message with a Retry button on error, and a message when the feed is empty. This fixes the Stage 3 offline problem (the app could not start without internet).

**Architecture:** `main()` no longer waits. A new `ApodLoader` (`StatefulWidget`, `lib/apod_loader.dart`) receives an `ApodService`, starts loading in `initState`, and switches between 4 states with `setState`. On success it shows the unchanged `ApodScreen`. Tests use a hand-written `FakeApodService` (`test/fakes/fake_apod_service.dart`) that returns a list or throws an error, so no test touches the network. State lives in the widget for now; Stage 5 moves it to a Bloc.

**Tech Stack:** Flutter 3.50, Dart SDK `^3.14.0`, `material_ui`, `dio` (already added), `flutter_test`.

**Spec:** the Stage 4 line of the roadmap in `docs/PROJECT_MEMORY.md`, and the offline result in its Known issues.

## Global Constraints

- No new dependencies.
- `ApodScreen`, `Apod`, `fromJson` and `htmlToText` do not change. `ApodService` does not change.
- Automated tests never use the network: they use `FakeApodService`.
- One state at a time: loading, success, error or empty.
- Every checkpoint: `dart format .` (no changes), `flutter analyze` (No issues found), `flutter test` (all pass).
- Run commands from PowerShell in `C:\Users\BCE-IT\repos\nasa_explorer`; use Windows Git (`git.exe`), not WSL Git.
- Manual run target: Android emulator (`flutter run -d emulator-5554`).
- One new concept per step; the owner writes each body.

## Review Focus

- No `setState` in the synchronous part of `initState` (Flutter forbids `setState` before the first build). The first load relies on the initial field values; Retry is the one that calls `setState` before loading.
- No `setState` after the widget is gone: check `mounted` after every `await`.
- The spinner test must not use `pumpAndSettle` while the spinner is on screen (it animates forever and the call times out). Use `pump`.
- Errors from bad data (a `TypeError` from `as String` in `fromJson`) also end in the error state, not a crash.
- Retry clears the old error and shows the spinner again.

---

### Task 1: `FakeApodService` for tests

Concepts: `extends` (a class built from another class), `@override`, calling the parent constructor with `super(...)`, throwing an error object, a test helper that is not itself a test.

**Files:**
- Create: `test/fakes/fake_apod_service.dart`

**Interfaces:**
- Produces: `class FakeApodService extends ApodService`. Constructor `FakeApodService(List<Object> results)`, which passes `Dio()` to `super` (the Dio is never used). Field `int calls`. `fetchRecent()` takes the result for this call (`results[calls]`, or the last one when calls run past the list), adds 1 to `calls`, then returns it when it is a `List<Apod>` and throws it otherwise.

```dart
import 'package:dio/dio.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/apod_service.dart';

class FakeApodService extends ApodService {
  FakeApodService(this._results) : super(Dio());

  final List<Object> _results;
  int calls = 0;

  @override
  Future<List<Apod>> fetchRecent() async {
    final result =
        _results[calls < _results.length ? calls : _results.length - 1];
    calls++;
    if (result is List<Apod>) return result;
    throw result;
  }
}
```

- [x] **Step 1: Write `test/fakes/fake_apod_service.dart`** as above.
- [x] **Step 2: Run `flutter analyze`.** Expected: No issues found. (There is no test yet; Task 2 uses the fake.)

### Task 2: `ApodLoader`: loading and success

Concepts: `initState` (runs once, when the widget first appears), why `setState` is not allowed there, an async method that updates the screen when data arrives, `mounted`, `CircularProgressIndicator`.

**Files:**
- Create: `lib/apod_loader.dart`
- Create: `test/apod_loader_test.dart`

**Interfaces:**
- Produces: `class ApodLoader extends StatefulWidget` with `const ApodLoader({super.key, required ApodService service})`. Its State holds `bool _loading = true`, `String? _error`, `List<Apod> _apods = const []`. `initState` calls `_load()`. `_load()` awaits `widget.service.fetchRecent()`, returns early if `!mounted`, then `setState` with the list and `_loading = false`. `build`: while loading, a `Scaffold` with a centered `CircularProgressIndicator`; on success, `ApodScreen(apod: _apods.first)`.

- [x] **Step 1: Write the failing tests** in `test/apod_loader_test.dart`

```dart
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod_loader.dart';
import 'package:nasa_explorer/sample_apods.dart';

import 'fakes/fake_apod_service.dart';

Future<void> pumpLoader(WidgetTester tester, FakeApodService service) {
  return tester.pumpWidget(MaterialApp(home: ApodLoader(service: service)));
}

void main() {
  testWidgets('shows a spinner while loading', (tester) async {
    await pumpLoader(tester, FakeApodService([[sampleImageApod]]));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the APOD when loading succeeds', (tester) async {
    await pumpLoader(tester, FakeApodService([[sampleImageApod]]));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(sampleImageApod.title), findsOneWidget);
  });
}
```

- [x] **Step 2: Run them and see them fail.** Run: `flutter test test/apod_loader_test.dart`. Expected: FAIL; `apod_loader.dart` does not exist.
- [x] **Step 3: Write `ApodLoader`** per the Interfaces block (loading and success only).
- [x] **Step 4: Run all checks.** Expected: all pass.
- [x] **Step 5: Commit (after owner approval):** `git commit -m "Add ApodLoader with loading and success states"`

### Task 3: Error state and Retry

Concepts: `try` / `catch`, `on DioException catch (e)` vs a plain `catch (_)`, `DioExceptionType`, a button that loads again, clearing old state on Retry.

**Files:**
- Modify: `lib/apod_loader.dart`
- Modify: `test/apod_loader_test.dart`

**Interfaces:**
- `_load()` wraps the fetch in `try`. `on DioException catch (e)`: if `!mounted` return; `setState` with `_error` = `"Couldn't reach NASA. Check your internet connection."` when `e.type` is `connectionError`, `connectionTimeout`, `sendTimeout` or `receiveTimeout`, otherwise `"Something went wrong while loading today's picture."`, and `_loading = false`. A second `catch (_)` (bad data, for example a `TypeError` from `fromJson`) sets the second message.
- `_retry()`: `setState(() { _loading = true; _error = null; })`, then `_load()`.
- `build`, when `_error` is not null: a `Scaffold` with the same AppBar title as `ApodScreen` (`'Astronomy Picture of the Day'`) and a centered `Column`: `Text(_error!)`, a gap, and a `FilledButton` labelled `'Retry'` that calls `_retry`.

- [ ] **Step 1: Add the failing tests** to `test/apod_loader_test.dart` (inside `main()`), plus this value above `main()`:

```dart
final noInternet = DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.connectionError,
);
```

```dart
  testWidgets('shows an error and Retry when there is no internet', (tester) async {
    await pumpLoader(tester, FakeApodService([noInternet]));
    await tester.pump();

    expect(find.textContaining("Couldn't reach NASA"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Retry loads again and shows the APOD', (tester) async {
    final service = FakeApodService([noInternet, [sampleImageApod]]);
    await pumpLoader(tester, service);
    await tester.pump();

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump();
    expect(find.text(sampleImageApod.title), findsOneWidget);
    expect(service.calls, 2);
  });
```

- [ ] **Step 2: Run them and see them fail.** Expected: FAIL; no Retry text (the error is not caught yet).
- [ ] **Step 3: Add the error state and `_retry`** per the Interfaces block.
- [ ] **Step 4: Run all checks.** Expected: all pass.
- [ ] **Step 5: Owner experiment:** remove `if (!mounted) return;` from the error branch, run the tests (they still pass), and read why the check matters (leaving the screen while NASA is still answering). Restore it.
- [ ] **Step 6: Commit (after owner approval):** `git commit -m "Add error state and Retry to ApodLoader"`

### Task 4: Empty state

Concepts: a list with nothing in it (`isEmpty`), why `apods.first` crashes on an empty list, choosing the order of checks in `build`.

**Files:**
- Modify: `lib/apod_loader.dart`
- Modify: `test/apod_loader_test.dart`

**Interfaces:**
- `build` order: loading → error → empty → success. When `_apods.isEmpty`: a `Scaffold` (same AppBar title) with a centered `Text('No pictures to show right now.')`.

- [ ] **Step 1: Add the failing test**

```dart
  testWidgets('shows a message when the feed is empty', (tester) async {
    await pumpLoader(tester, FakeApodService([<Apod>[]]));
    await tester.pump();

    expect(find.textContaining('No pictures to show'), findsOneWidget);
  });
```

(Add `import 'package:nasa_explorer/apod.dart';` for `<Apod>[]`.)

- [ ] **Step 2: Run it and see it fail.** Expected: FAIL with a `Bad state: No element` from `_apods.first`.
- [ ] **Step 3: Add the empty state.**
- [ ] **Step 4: Run all checks.** Expected: all pass.
- [ ] **Step 5: Commit (after owner approval):** `git commit -m "Add empty state to ApodLoader"`

### Task 5: Start the app at once

Concepts: why `main()` should not wait, `BaseOptions` with timeouts, passing a service (not data) into `MyApp`, testing the whole app with a fake.

**Files:**
- Modify: `lib/main.dart`
- Modify: `test/widget_test.dart`

**Interfaces:**
- `main()` is plain `void main()` again: it builds `Dio(BaseOptions(connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 20)))` and calls `runApp(MyApp(service: ApodService(dio)))`.
- `MyApp({super.key, required ApodService service})`, `home: ApodLoader(service: service)`. `MyApp` no longer takes an `Apod`.
- `test/widget_test.dart`: pumps `MyApp(service: FakeApodService([[sampleImageApod]]))`, then `await tester.pump();`, then expects the sample title.

- [ ] **Step 1: Update `test/widget_test.dart`** per the Interfaces block.
- [ ] **Step 2: Run it and see it fail.** Expected: FAIL; `MyApp` has no `service` parameter.
- [ ] **Step 3: Rewrite `lib/main.dart`** per the Interfaces block.
- [ ] **Step 4: Run all checks.** Expected: all pass.
- [ ] **Step 5: Manual run:** `flutter run -d emulator-5554`. Expected: a spinner briefly, then today's APOD.
- [ ] **Step 6: Offline check again:** Airplane mode on, press `R`. Expected: the spinner, then (within about 10 seconds) "Couldn't reach NASA..." and Retry. Airplane mode off, tap Retry. Expected: the spinner, then today's APOD.
- [ ] **Step 7: Close Stage 4 in the docs.** `docs/PROJECT_MEMORY.md`: tick Stage 4, add checkpoints, move the offline problem from Known issues to the Stage 4 checkpoint as fixed, set the next task to the Stage 5 plan (Bloc). `docs/LEARNING_LOG.md`: record the concepts from Tasks 1 to 5.
- [ ] **Step 8: Commit (after owner approval)**

```
git add lib test docs
git commit -m "Start the app at once with loading, error, empty and retry; complete Stage 4"
```
