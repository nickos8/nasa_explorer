# Stage 5: FeedBloc (State Management with Bloc) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Project override (`AGENTS.md`):** the owner is learning Flutter. The owner writes the code; the assistant explains one concept per step (Feynman method for new concepts, short for familiar ones), reviews, and runs checks. ADHD-friendly answers: next action first, where we are, numbered steps, concrete times. Do not write to the owner's files unless asked. Commit only after the owner approves.

**Goal:** Move `ApodLoader`'s thinking (fetch, catch errors, choose the state, retry) out of the screen into a `FeedBloc`. The screen only sends events and draws the current state. The app looks and behaves exactly the same.

**Architecture:** Event → Bloc → State → UI. `FeedEvent` (sealed: `FeedRequested`, `FeedRetried`) goes into `FeedBloc`, which calls `ApodService` and emits a `FeedState` (sealed: `FeedLoading`, `FeedSuccess(apods)`, `FeedEmpty`, `FeedError(message)`). `ApodLoader` becomes a `StatelessWidget` that creates the Bloc with `BlocProvider` and draws with `BlocBuilder` and a `switch` on the state. Files stay flat in `lib/` (Stage 6 moves them into layers). `Read more` stays local `setState` inside `ApodScreen`: it belongs to one screen only.

**Tech Stack:** Flutter 3.50, Dart SDK `^3.14.0`, `material_ui`, `dio`, `flutter_bloc` (new), `bloc_test` (new, dev only), `flutter_test`.

**Spec:** the Stage 5 line of the roadmap and the target architecture entry in `docs/DECISIONS.md` (Bloc with sealed events and states, modelled on pokemon_v2), and the "Bloc flow" table in `docs/LEARNING_LOG.md`.

## Global Constraints

- New dependencies: `flutter_bloc` (`flutter pub add flutter_bloc`) and `bloc_test` as a dev dependency (`flutter pub add dev:bloc_test`). Nothing else.
- `ApodService`, `Apod`, `fromJson`, `htmlToText`, `ApodScreen`, `FakeApodService` do not change.
- States and events are compared by type in tests (`isA<FeedSuccess>()`), not by `==`, so no `Equatable` is needed.
- The 5 existing `apod_loader_test.dart` tests and `widget_test.dart` must stay green after the refactor: they prove the behavior did not change.
- Every checkpoint: `dart format .` (no changes), `flutter analyze` (No issues found), `flutter test` (all pass).
- Run commands from PowerShell in `C:\Users\BCE-IT\repos\nasa_explorer`; use Windows Git (`git.exe`), not WSL Git.
- Manual run target: Android emulator (`flutter run -d emulator-5554`).
- One new concept per step; the owner writes each body.

## Review Focus

- The initial state is `FeedLoading`, so the first frame still shows the spinner.
- Bloc does not emit a state equal to the current one. `const FeedLoading()` is the same object every time, so the first load emits only the result (no second `FeedLoading`); a retry from `FeedError` emits `FeedLoading` then the result.
- The UI `switch` covers all 4 states; removing one must be a compile error (sealed class exhaustiveness).
- No `setState`, `try`/`catch` or `mounted` left in `ApodLoader`.
- The Bloc is created and closed by `BlocProvider`, not by hand.

---

### Task 1: Packages, `FeedEvent` and `FeedState`

Concepts: adding a package and a dev package, `sealed class` (a closed family of types), `final class`, a state that carries data (`FeedSuccess(apods)`, `FeedError(message)`), `const` states.

**Files:**
- Modify: `pubspec.yaml` (via `flutter pub add`)
- Create: `lib/feed_event.dart`
- Create: `lib/feed_state.dart`

**Interfaces:**
- `sealed class FeedEvent { const FeedEvent(); }` with `final class FeedRequested extends FeedEvent` and `final class FeedRetried extends FeedEvent`, both with `const` constructors.
- `sealed class FeedState { const FeedState(); }` with `final class FeedLoading`, `final class FeedEmpty` (both `const`), `final class FeedSuccess` (field `final List<Apod> apods`), `final class FeedError` (field `final String message`).

- [ ] **Step 1:** `flutter pub add flutter_bloc`, then `flutter pub add dev:bloc_test`. Check `pubspec.yaml`.
- [ ] **Step 2:** Write `lib/feed_event.dart` and `lib/feed_state.dart` per the Interfaces block.
- [ ] **Step 3:** Run all checks. Expected: all pass (no test uses them yet).
- [ ] **Step 4: Commit (after owner approval):** `git commit -m "Add flutter_bloc, FeedEvent and FeedState"`

### Task 2: `FeedBloc` and its tests

Concepts: `Bloc<Event, State>`, `super(initialState)`, `on<Event>(handler)`, `Emitter` and `emit`, one handler for two events, testing a Bloc without a screen (`blocTest`: build, seed, act, expect), `isA<T>().having(...)`.

**Files:**
- Create: `lib/feed_bloc.dart`
- Create: `test/feed_bloc_test.dart`

**Interfaces:**
- `class FeedBloc extends Bloc<FeedEvent, FeedState>`, constructor `FeedBloc(ApodService service)` with initial state `const FeedLoading()`. It registers `on<FeedRequested>` and `on<FeedRetried>` with the same handler `_onLoad`.
- `_onLoad`: `emit(const FeedLoading())`; then `try` `fetchRecent()` and emit `const FeedEmpty()` for an empty list or `FeedSuccess(apods)`; `on DioException catch (e)` emit `FeedError(_messageFor(e))`; `catch (_)` emit `FeedError("Something went wrong while loading today's picture.")`. `_messageFor` moves here unchanged from `ApodLoader`.

- [ ] **Step 1: Write the failing tests** in `test/feed_bloc_test.dart`

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/feed_bloc.dart';
import 'package:nasa_explorer/feed_event.dart';
import 'package:nasa_explorer/feed_state.dart';
import 'package:nasa_explorer/sample_apods.dart';

import 'fakes/fake_apod_service.dart';

final noInternet = DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.connectionError,
);

void main() {
  test('starts in FeedLoading', () {
    final bloc = FeedBloc(FakeApodService([[sampleImageApod]]));
    expect(bloc.state, isA<FeedLoading>());
    bloc.close();
  });

  blocTest<FeedBloc, FeedState>(
    'FeedRequested with items emits FeedSuccess',
    build: () => FeedBloc(FakeApodService([[sampleImageApod]])),
    act: (bloc) => bloc.add(const FeedRequested()),
    expect: () => [
      isA<FeedSuccess>().having((s) => s.apods.length, 'apods.length', 1),
    ],
  );

  blocTest<FeedBloc, FeedState>(
    'FeedRequested with an empty list emits FeedEmpty',
    build: () => FeedBloc(FakeApodService([<Apod>[]])),
    act: (bloc) => bloc.add(const FeedRequested()),
    expect: () => [isA<FeedEmpty>()],
  );

  blocTest<FeedBloc, FeedState>(
    'FeedRequested without internet emits FeedError',
    build: () => FeedBloc(FakeApodService([noInternet])),
    act: (bloc) => bloc.add(const FeedRequested()),
    expect: () => [
      isA<FeedError>().having(
        (s) => s.message,
        'message',
        contains("Couldn't reach NASA"),
      ),
    ],
  );

  blocTest<FeedBloc, FeedState>(
    'FeedRetried after an error emits FeedLoading then FeedSuccess',
    build: () => FeedBloc(FakeApodService([[sampleImageApod]])),
    seed: () => const FeedError('No internet'),
    act: (bloc) => bloc.add(const FeedRetried()),
    expect: () => [isA<FeedLoading>(), isA<FeedSuccess>()],
  );
}
```

- [ ] **Step 2: Run them and see them fail.** `flutter test test/feed_bloc_test.dart`. Expected: FAIL; `feed_bloc.dart` does not exist.
- [ ] **Step 3: Write `FeedBloc`** per the Interfaces block.
- [ ] **Step 4: Run all checks.** Expected: all pass.
- [ ] **Step 5: Owner experiment:** in the first-load test, add `isA<FeedLoading>()` before `isA<FeedSuccess>()` in `expect`, run it, read why it fails (Bloc skips a state equal to the current one), then restore it.
- [ ] **Step 6: Commit (after owner approval):** `git commit -m "Add FeedBloc with tests"`

### Task 3: `ApodLoader` uses the Bloc

Concepts: `BlocProvider` (creates the Bloc, gives it to the widgets below, closes it when the screen goes away), `..add(...)` (cascade: create, then send the first event), `BlocBuilder` (redraws on each new state), `switch` with patterns on a sealed class (`FeedSuccess(:final apods)`), `context.read<FeedBloc>()` for the Retry button, a refactor checked by the existing tests.

**Files:**
- Modify: `lib/apod_loader.dart`
- No test changes: `test/apod_loader_test.dart` (5 tests) and `test/widget_test.dart` must pass unchanged.

**Interfaces:**
- `ApodLoader` keeps the same constructor (`required ApodService service`) and becomes a `StatelessWidget`. `build` returns `BlocProvider(create: (_) => FeedBloc(service)..add(const FeedRequested()), child: BlocBuilder<FeedBloc, FeedState>(builder: ...))`.
- The builder is a `switch (state)` with 4 cases: `FeedLoading()` → the spinner `Scaffold`; `FeedError(:final message)` → the error `Scaffold` with the message and a `FilledButton` whose `onPressed` is `() => context.read<FeedBloc>().add(const FeedRetried())`; `FeedEmpty()` → the empty `Scaffold`; `FeedSuccess(:final apods)` → `ApodScreen(apod: apods.first)`. The texts stay exactly the same.
- `_loading`, `_error`, `_apods`, `initState`, `_load`, `_retry`, `_messageFor`, `setState`, `try`/`catch` and `mounted` are removed from this file.

- [ ] **Step 1: Rewrite `lib/apod_loader.dart`** per the Interfaces block.
- [ ] **Step 2: Run all checks.** Expected: all pass, with no test changed. If an `apod_loader_test.dart` test fails, the behavior changed: compare with the Stage 4 version before changing any test.
- [ ] **Step 3: Owner experiment:** delete the `FeedEmpty()` case from the `switch`, run `flutter analyze`, read the "not exhaustive" error (sealed classes force every state to be handled), then restore it.
- [ ] **Step 4: Commit (after owner approval):** `git commit -m "Use FeedBloc in ApodLoader"`

### Task 4: Manual check and close Stage 5

Concepts: a refactor is done when behavior is unchanged, local state (`setState` for Read more) vs app state (Bloc for the feed).

**Files:**
- Modify: `docs/PROJECT_MEMORY.md`, `docs/LEARNING_LOG.md`, this plan

- [ ] **Step 1: Manual run:** `flutter run -d emulator-5554`. Expected: spinner, then today's APOD; Read more still works.
- [ ] **Step 2: Offline check:** Airplane mode on, press `R`. Expected: spinner, then "Couldn't reach NASA..." and Retry. Airplane mode off, tap Retry. Expected: spinner, then today's APOD.
- [ ] **Step 3: Close Stage 5 in the docs.** `docs/PROJECT_MEMORY.md`: tick Stage 5, add checkpoints, set the next task to the Stage 6 plan (clean architecture). `docs/LEARNING_LOG.md`: record the concepts from Tasks 1 to 4, and mark the Bloc flow table as now real code.
- [ ] **Step 4: Commit (after owner approval)**

```
git add lib test docs pubspec.yaml pubspec.lock
git commit -m "Move feed logic into FeedBloc; complete Stage 5"
```
