# Stage 2: APOD Screen (Hard-Coded Sample) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Project override (`AGENTS.md`):** the owner is learning Flutter. The owner writes the code; the assistant explains one concept per step, reviews, and runs checks. Commit only after the owner approves.

**Goal:** Replace the counter template with one screen that shows a hard-coded Astronomy Picture of the Day entry: picture (or a video notice), title, date, credit and an explanation that expands with "Read more".

**Architecture:** An `Apod` class in `lib/apod.dart` with a `const` constructor. Two `const` samples in `lib/sample_apods.dart`, copied by hand from the live feed (one image, one video). `ApodScreen` in `lib/apod_screen.dart` starts as a `StatelessWidget`, then becomes a `StatefulWidget` for the Read more toggle. No API calls; the only network use is `Image.network` for the picture.

**Tech Stack:** Flutter 3.50, Dart SDK `^3.14.0`, `material_ui` (already in `pubspec.yaml`), `flutter_test`.

**Spec:** `docs/DECISIONS.md`, entry "App feature: APOD with saved favorites (2026-12-10)", and the Stage 2 line of the roadmap in `docs/PROJECT_MEMORY.md`.

## Global Constraints

- Import widgets from `package:material_ui/material_ui.dart`, as `lib/main.dart` and `test/widget_test.dart` already do.
- No new dependencies in `pubspec.yaml`.
- Sample text is plain text: the HTML cleaning of `explanation` and `credit` belongs to Stage 3.
- Picture URL: the feed's `hdurl` with `?w=1200&fit=clip` (checked 2026-12-10: 273 KB JPEG, CORS allowed). The feed's `url` is an article page, not a picture.
- Every checkpoint: `dart format .` (no changes), `flutter analyze` (No issues found), `flutter test` (all pass).
- Run commands from PowerShell in `C:\Users\BCE-IT\repos\nasa_explorer`; use Windows Git, not WSL Git.
- Manual run target: Chrome (`flutter run -d chrome`).
- One new concept per step; the owner writes each body.

## Review Focus

- Video entry (`mediaType` `'video'`): shows a notice instead of a broken picture. Test in Task 2.
- Picture fails to load (offline, bad URL): shows a fallback message, not a red error box. Test in Task 2 (widget tests return HTTP 400 for every network request, so the fallback is what tests see).
- Long explanation on a small screen: no "RenderFlex overflowed" error; the body scrolls. Test in Task 2.
- Entry without a credit (`credit` null): the screen does not print `null`. Test in Task 2.
- Read more pressed twice: returns to the short view. Test in Task 4.

---

### Task 1: `Apod` class and two samples

Concepts: `import`, `lib/` vs `test/`, `const` constructors, nullable fields for data that is not always there.

**Files:**
- Create: `lib/apod.dart`
- Create: `lib/sample_apods.dart`
- Create: `test/apod_test.dart`

**Interfaces:**
- Produces: `class Apod { const Apod({required String date, required String title, required String explanation, required String mediaType, String? imageUrl, String? credit}); }` with `final` fields of the same names, in `package:nasa_explorer/apod.dart`.
- Produces: in `package:nasa_explorer/sample_apods.dart`:
  - `const Apod sampleImageApod`: date `'2026-12-08'`, title `'Carina Nebula Complex from Roman Space Telescope'`, mediaType `'image'`, imageUrl `'https://assets.science.nasa.gov/dynamicimage/assets/science/cds/apod/apod/2026/december/Carina_Roman_2000.jpg?w=1200&fit=clip'`, credit `'NASA, STScI, Caltech/IPAC'`, explanation `"How do stars form and die? To help answer this question, NASA's new Nancy Grace Roman Space Telescope was deployed to image one of the busiest stellar neighborhoods visible from Earth: the Carina Nebula Complex. The featured image is one of the first taken by the new Roman telescope and reveals previously unseen details in glowing gas and dark dust near young stars."`
  - `const Apod sampleVideoApod`: date `'2026-12-09'`, title `'Gaia Discovers Thousands of Potential Exoplanets'`, mediaType `'video'`, no imageUrl, credit `'ESA/Gaia/DPAC'`, explanation `'Has someone strung up holiday lights across the Milky Way?'`

- [ ] **Step 1: Write the failing tests** in `test/apod_test.dart`

```dart
test('image sample has a picture URL', () {
  expect(sampleImageApod.mediaType, 'image');
  expect(sampleImageApod.imageUrl, contains('w=1200'));
});

test('video sample has no picture URL', () {
  expect(sampleVideoApod.mediaType, 'video');
  expect(sampleVideoApod.imageUrl, isNull);
});

test('credit is null when not given', () {
  const apod = Apod(date: '2026-12-10', title: 'T', explanation: 'E', mediaType: 'image');
  expect(apod.credit, isNull);
});
```

- [ ] **Step 2: Run them and see them fail**

Run: `flutter test test/apod_test.dart`
Expected: compile error, `Apod`, `sampleImageApod` and `sampleVideoApod` are not defined.

- [ ] **Step 3: Write `lib/apod.dart` and `lib/sample_apods.dart`** per the Interfaces block.

- [ ] **Step 4: Run all checks**

Run: `dart format .` then `flutter analyze` then `flutter test`
Expected: no formatting changes, `No issues found!`, `+9: All tests passed!` (6 existing + 3 new).

- [ ] **Step 5: Commit (after owner approval)**, together with this plan and the 2026-12-10 doc updates

```
git add lib/apod.dart lib/sample_apods.dart test/apod_test.dart docs/
git commit -m "Choose APOD with favorites and add the Apod class"
```

### Task 2: `ApodScreen` shows one entry (`StatelessWidget`)

Concepts: `StatelessWidget`, `build` and `BuildContext`, `Scaffold`, `AppBar`, `Column`, `Padding`, `Text`, `Image.network` with `errorBuilder`, `SingleChildScrollView`, `if` inside a widget list.

**Files:**
- Create: `lib/apod_screen.dart`
- Create: `test/apod_screen_test.dart`

**Interfaces:**
- Consumes: `Apod`, `sampleImageApod`, `sampleVideoApod` (Task 1)
- Produces: `class ApodScreen extends StatelessWidget { const ApodScreen({super.key, required this.apod}); final Apod apod; }`. Layout: `Scaffold`, `AppBar` titled `'NASA Explorer'`, body a `SingleChildScrollView` with `Padding` (16) around a `Column`:
  1. if `mediaType == 'image'` and `imageUrl != null`: `Image.network(imageUrl)` whose `errorBuilder` shows `Text('Picture could not be loaded')`; otherwise `Text('This entry is a video. Videos are not supported yet.')`
  2. title, 3. date, 4. credit only when not null, 5. explanation.

- [ ] **Step 1: Write the failing tests** in `test/apod_screen_test.dart`. Each pumps `MaterialApp(home: ApodScreen(apod: ...))`.

```dart
testWidgets('shows title, date, credit and explanation', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: ApodScreen(apod: sampleImageApod)));

  expect(find.text('Carina Nebula Complex from Roman Space Telescope'), findsOneWidget);
  expect(find.text('2026-12-08'), findsOneWidget);
  expect(find.text('NASA, STScI, Caltech/IPAC'), findsOneWidget);
  expect(find.textContaining('How do stars form and die?'), findsOneWidget);
});

testWidgets('picture that fails to load shows a fallback', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: ApodScreen(apod: sampleImageApod)));
  await tester.pumpAndSettle();

  expect(find.text('Picture could not be loaded'), findsOneWidget);
});

testWidgets('video entry shows a notice and no picture', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: ApodScreen(apod: sampleVideoApod)));

  expect(find.text('This entry is a video. Videos are not supported yet.'), findsOneWidget);
  expect(find.byType(Image), findsNothing);
});

testWidgets('entry without credit does not show null', (tester) async {
  const apod = Apod(date: '2026-12-10', title: 'T', explanation: 'E', mediaType: 'video');
  await tester.pumpWidget(const MaterialApp(home: ApodScreen(apod: apod)));

  expect(find.textContaining('null'), findsNothing);
});

testWidgets('long explanation scrolls instead of overflowing', (tester) async {
  final apod = Apod(date: '2026-12-10', title: 'T', explanation: 'Long text. ' * 400, mediaType: 'video');
  await tester.pumpWidget(MaterialApp(home: ApodScreen(apod: apod)));

  expect(tester.takeException(), isNull);
});
```

- [ ] **Step 2: Run them and see them fail**

Run: `flutter test test/apod_screen_test.dart`
Expected: compile error, `ApodScreen` is not defined.

- [ ] **Step 3: Write `ApodScreen`** per the Interfaces block. Use `const` wherever the analyzer suggests it.

- [ ] **Step 4: Run all checks**

Run: `dart format .` then `flutter analyze` then `flutter test`
Expected: no formatting changes, `No issues found!`, all tests pass. (The old counter test still passes; Task 3 replaces it.)

- [ ] **Step 5: Owner breaks one test on purpose** (for example, expect `'2026-12-07'`), reads the failure, restores it.

- [ ] **Step 6: Commit (after owner approval)**

```
git add lib/apod_screen.dart test/apod_screen_test.dart
git commit -m "Add ApodScreen showing one hard-coded entry"
```

### Task 3: Start the app on `ApodScreen`

Concepts: `main()`, `runApp()`, `MaterialApp`, `home:`, hot reload vs hot restart.

**Files:**
- Modify: `lib/main.dart` (replace the counter template)
- Modify: `test/widget_test.dart` (replace the counter test)

**Interfaces:**
- Consumes: `ApodScreen`, `sampleImageApod`
- Produces: `class MyApp extends StatelessWidget` whose `MaterialApp` has `title: 'NASA Explorer'` and `home: ApodScreen(apod: sampleImageApod)`. `MyHomePage` and its state class are deleted.

- [ ] **Step 1: Replace the counter test** in `test/widget_test.dart`

```dart
testWidgets('app starts on the sample APOD', (tester) async {
  await tester.pumpWidget(const MyApp());

  expect(find.text('Carina Nebula Complex from Roman Space Telescope'), findsOneWidget);
});
```

- [ ] **Step 2: Run it and see it fail**

Run: `flutter test test/widget_test.dart`
Expected: FAIL; the output says it found 0 widgets with that text (the counter screen is still showing).

- [ ] **Step 3: Rewrite `lib/main.dart`** per the Interfaces block.

- [ ] **Step 4: Run all checks**

Run: `dart format .` then `flutter analyze` then `flutter test`
Expected: no formatting changes, `No issues found!`, all tests pass.

- [ ] **Step 5: Manual run**

Run: `flutter run -d chrome`
Expected: the Carina Nebula picture loads, with title, date, credit and explanation below. Change `home:` to `sampleVideoApod`, press `r` (hot reload) and compare with `R` (hot restart); then change it back.

- [ ] **Step 6: Commit (after owner approval)**

```
git add lib/main.dart test/widget_test.dart
git commit -m "Start the app on ApodScreen"
```

### Task 4: Read more / Show less (`StatefulWidget` and `setState`)

Concepts: `StatefulWidget` vs `StatelessWidget`, the `State` class, `setState()`, why `_expanded` lives in `State`, `maxLines` and `TextOverflow.ellipsis`, finding a widget by `Key`.

**Files:**
- Modify: `lib/apod_screen.dart`
- Modify: `test/apod_screen_test.dart`

**Interfaces:**
- Produces: `ApodScreen` becomes a `StatefulWidget` with the same constructor. Its `State` holds `bool _expanded = false`. The explanation `Text` has `key: const Key('apod-explanation')`, `maxLines: _expanded ? null : 4` and `overflow: _expanded ? null : TextOverflow.ellipsis`. Below it a `TextButton` labelled `'Read more'` (collapsed) or `'Show less'` (expanded) flips `_expanded` inside `setState`.

- [ ] **Step 1: Write the failing tests** in `test/apod_screen_test.dart`

```dart
testWidgets('explanation starts short, Read more expands it', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: ApodScreen(apod: sampleImageApod)));
  Text explanation() => tester.widget<Text>(find.byKey(const Key('apod-explanation')));

  expect(explanation().maxLines, 4);

  await tester.tap(find.text('Read more'));
  await tester.pump();

  expect(explanation().maxLines, isNull);
  expect(find.text('Show less'), findsOneWidget);
});

testWidgets('Show less returns to the short view', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: ApodScreen(apod: sampleImageApod)));

  await tester.tap(find.text('Read more'));
  await tester.pump();
  await tester.tap(find.text('Show less'));
  await tester.pump();

  expect(find.text('Read more'), findsOneWidget);
});
```

- [ ] **Step 2: Run them and see them fail**

Run: `flutter test test/apod_screen_test.dart`
Expected: FAIL; no widget with key `apod-explanation`.

- [ ] **Step 3: Convert `ApodScreen`** per the Interfaces block; `build` reads `widget.apod`.

- [ ] **Step 4: Run all checks**

Run: `dart format .` then `flutter analyze` then `flutter test`
Expected: no formatting changes, `No issues found!`, all tests pass.

- [ ] **Step 5: Owner experiment:** remove `setState` around the change to `_expanded`, run the tests, explain why "Read more expands it" fails, then restore it.

- [ ] **Step 6: Manual run**

Run: `flutter run -d chrome`
Expected: the explanation shows 4 lines with "...", Read more expands it, Show less shortens it.

- [ ] **Step 7: Close Stage 2 in the docs.** `docs/PROJECT_MEMORY.md`: tick Stage 2, add the checkpoint with verification results, set the next task to the Stage 3 plan (fetch the feed with Dio, save a sample response for the `fromJson` test). `docs/LEARNING_LOG.md`: record the teach-backs from Tasks 1 to 4.

- [ ] **Step 8: Commit (after owner approval)**

```
git add lib/apod_screen.dart test/apod_screen_test.dart docs/PROJECT_MEMORY.md docs/LEARNING_LOG.md
git commit -m "Add Read more toggle and complete Stage 2"
```
