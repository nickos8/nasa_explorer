# Stage 3: Real APOD Feed (Dio + Manual `fromJson`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Project override (`AGENTS.md`):** the owner is learning Flutter. The owner writes the code; the assistant explains one concept per step, reviews, and runs checks. Commit only after the owner approves.

**Goal:** Replace the hard-coded sample with real entries from NASA's APOD feed. The app downloads the feed with Dio, turns each JSON entry into an `Apod` with a hand-written `fromJson`, and opens on the newest entry.

**Architecture:** Flat files in `lib/` for now (the pokemon_v2 layout comes in Stage 6). `lib/html_to_text.dart` cleans HTML from the feed text. `Apod.fromJson` in `lib/apod.dart` maps one JSON entry. `ApodService` in `lib/apod_service.dart` fetches the feed with Dio. `main()` waits for the feed, then starts the app on the first (newest) entry. `ApodScreen` does not change.

**Tech Stack:** Flutter 3.50, Dart SDK `^3.14.0`, `material_ui`, `dio` (new), `flutter_test`, `dart:convert` and `dart:io` (tests only).

**Spec:** `docs/DECISIONS.md`, entry "App feature: APOD with saved favorites (2026-12-10)" (feed facts), and the Stage 3 line of the roadmap in `docs/PROJECT_MEMORY.md`.

## Feed facts (checked 2026-12-14)

- URL: `https://science.nasa.gov/wp-json/wp/v2/apod-basic`, no key.
- Top level: a JSON list, newest first (about 25 days).
- Fields of each entry: `date`, `post_id`, `title`, `permalink`, `media_type`, `explanation`, `credit`, `copyright`, `alt`, `url`, `hdurl`, `basic_html`, `basic_html_url`.
- `explanation` starts with `<strong>Explanation:</strong>` and contains HTML links and entities such as `&#8217;`.
- `credit` contains HTML links. `copyright` repeats it.
- `media_type` is `image` or `video`. Video entries have the same fields.
- `url` is the article page, not the picture. `hdurl` is the full-size picture (very large). Stage 2's sample used a resized form: `https://assets.science.nasa.gov/dynamicimage/assets/science/cds/apod/...jpg?w=1200&fit=clip`, while the feed's `hdurl` looks like `https://assets.science.nasa.gov/content/dam/science/cds/apod/...`. Task 1 Step 3 confirms which resize rule works.

## Global Constraints

- One new dependency: `dio` (added in Task 4 with `flutter pub add dio`).
- Automated tests never use the network. They read `test/fixtures/apod_feed_sample.json` or use inline maps.
- Fields the app does not use (`post_id`, `permalink`, `alt`, `basic_html`, ...) are ignored by `fromJson`.
- No loading, error or retry UI. That is Stage 4. In Stage 3 the app shows a blank screen while loading and may crash offline; this is expected and recorded.
- Every checkpoint: `dart format .` (no changes), `flutter analyze` (No issues found), `flutter test` (all pass).
- Run commands from PowerShell in `C:\Users\BCE-IT\repos\nasa_explorer`; use Windows Git (`git.exe`), not WSL Git.
- Manual run target: Android emulator (`flutter run -d emulator-5554`). Chrome is not used in this stage because the feed's browser (CORS) access is unverified.
- One new concept per step; the owner writes each body.

## Review Focus

- Explanation text: no HTML tags, entities decoded, no leading `Explanation:`. Test in Task 3.
- Credit: plain text; missing or empty credit becomes `null`. Test in Task 3.
- Video entry: `imageUrl` is `null`, so the screen shows the video notice. Test in Task 3.
- Picture: a resized URL, not the multi-MB `hdurl`. Rule confirmed in Task 1, tested in Task 3.
- Every entry in the saved feed parses without throwing. Test in Task 3.

---

### Task 1: Save a real feed response as a fixture

Concepts: what a JSON response looks like (list of objects), a test fixture, why tests must not call the real API.

**Files:**
- Create: `test/fixtures/apod_feed_sample.json`

- [x] **Step 1: Look at the live feed.** Open the feed URL in Chrome on Windows. Find one `image` entry and one `video` entry. Note the fields listed in "Feed facts".

- [x] **Step 2: Save a trimmed copy.** Save the response, keep 3 entries (at least one `image` and one `video`), and delete the `basic_html` field from each (it is a whole HTML page the app never uses). Keep every other field as NASA sent it. Save as `test/fixtures/apod_feed_sample.json` and check it is valid JSON (VS Code shows no red marks).

- [x] **Step 3: Confirm the picture resize rule.** For the image entry, open in Chrome: (a) `hdurl` + `?w=1200&fit=clip`, (b) `hdurl` with `content/dam/` replaced by `dynamicimage/assets/`, plus `?w=1200&fit=clip`. Record which one returns a resized picture. Also note what `hdurl` holds for the video entry. Record the rule in `docs/DECISIONS.md` under the APOD feature entry.

- [x] **Step 4: Commit (after owner approval)**

```
git add test/fixtures/apod_feed_sample.json docs/DECISIONS.md docs/superpowers/plans/2026-12-14-stage-3-apod-feed.md docs/PROJECT_MEMORY.md
git commit -m "Save APOD feed fixture and Stage 3 plan"
```

### Task 2: `htmlToText` cleans feed text

Concepts: `RegExp`, `replaceAll` and `replaceAllMapped`, HTML entities, a top-level function (no class needed).

**Files:**
- Create: `lib/html_to_text.dart`
- Create: `test/html_to_text_test.dart`

**Interfaces:**
- Produces: `String htmlToText(String html)` in `package:nasa_explorer/html_to_text.dart`. It removes tags (`<...>`), decodes `&amp;`, `&quot;`, `&lt;`, `&gt;`, `&nbsp;` and numeric entities (`&#8217;` becomes `’`), turns any run of spaces and line breaks into one space, and trims.

- [x] **Step 1: Write the failing tests** in `test/html_to_text_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/html_to_text.dart';

void main() {
  test('removes tags and keeps the text', () {
    expect(htmlToText('<a href="x">Marcin</a> and <em>NASA</em>'),
        'Marcin and NASA');
  });

  test('decodes named and numeric entities', () {
    expect(htmlToText('Stars &amp; dust, what&#8217;s there'),
        'Stars & dust, what’s there');
  });

  test('collapses spaces and line breaks', () {
    expect(htmlToText('  one\n   two  '), 'one two');
  });
}
```

- [x] **Step 2: Run them and see them fail**

Run: `flutter test test/html_to_text_test.dart`
Expected: FAIL; `html_to_text.dart` does not exist.

- [x] **Step 3: Write `htmlToText`** per the Interfaces block.

- [x] **Step 4: Run all checks** (`dart format .`, `flutter analyze`, `flutter test`). Expected: all pass.

- [x] **Step 5: Commit (after owner approval)**: `git commit -m "Add htmlToText for feed text"`

### Task 3: `Apod.fromJson`

Concepts: `Map<String, dynamic>`, `dynamic` vs a real type, casting with `as String` and `as String?`, a `factory` constructor, `jsonDecode`, reading a fixture file in a test.

**Files:**
- Modify: `lib/apod.dart`
- Modify: `test/apod_test.dart`

**Interfaces:**
- Produces: `factory Apod.fromJson(Map<String, dynamic> json)`:
  - `date`, `title`, `mediaType` from `date`, `title`, `media_type`.
  - `explanation`: `htmlToText` of `explanation`, with a leading `Explanation:` removed.
  - `credit`: `htmlToText` of `credit`; `null` when the field is missing or empty.
  - `imageUrl`: the resized URL built from `hdurl` with the rule from Task 1 Step 3, only when `media_type` is `image` and `hdurl` is not empty; otherwise `null`.
- The constructor and the Stage 2 samples do not change.

- [x] **Step 1: Write the failing tests** in `test/apod_test.dart` (add `import 'dart:convert';` and `import 'dart:io';`)

```dart
test('fromJson reads an image entry', () {
  final apod = Apod.fromJson({
    'date': '2026-12-13',
    'title': 'Geminid Meteors over MAGIC Telescopes',
    'media_type': 'image',
    'explanation':
        '<strong>Explanation:</strong> What&#8217;s crashing into <a href="x">Earth</a>?',
    'credit': '<a href="x">Marcin Rosadziński</a>',
    'hdurl': 'https://assets.science.nasa.gov/content/dam/science/cds/apod/pic.jpg',
  });

  expect(apod.date, '2026-12-13');
  expect(apod.title, 'Geminid Meteors over MAGIC Telescopes');
  expect(apod.mediaType, 'image');
  expect(apod.explanation, 'What’s crashing into Earth?');
  expect(apod.credit, 'Marcin Rosadziński');
  expect(apod.imageUrl, 'FILL IN: the resized URL per the Task 1 rule');
});

test('fromJson gives a video no imageUrl', () {
  final apod = Apod.fromJson({
    'date': '2026-12-09',
    'title': 'Gaia Discovers Thousands of Potential Exoplanets',
    'media_type': 'video',
    'explanation': 'Holiday lights?',
    'credit': 'ESA/Gaia/DPAC',
    'hdurl': '',
  });

  expect(apod.imageUrl, isNull);
});

test('fromJson turns a missing or empty credit into null', () {
  final missing = Apod.fromJson({
    'date': '2026-12-01',
    'title': 'No credit',
    'media_type': 'video',
    'explanation': 'Text',
  });
  final empty = Apod.fromJson({
    'date': '2026-12-01',
    'title': 'Empty credit',
    'media_type': 'video',
    'explanation': 'Text',
    'credit': '',
  });

  expect(missing.credit, isNull);
  expect(empty.credit, isNull);
});

test('every entry in the saved feed parses', () {
  final feed =
      jsonDecode(File('test/fixtures/apod_feed_sample.json').readAsStringSync())
          as List<dynamic>;

  final apods = feed
      .map((entry) => Apod.fromJson(entry as Map<String, dynamic>))
      .toList();

  expect(apods, hasLength(feed.length));
  for (final apod in apods) {
    expect(apod.explanation, isNot(contains('<')));
    expect(apod.explanation, isNot(startsWith('Explanation:')));
  }
});
```

- [x] **Step 2: Run them and see them fail**

Run: `flutter test test/apod_test.dart`
Expected: FAIL; `Apod.fromJson` does not exist.

- [x] **Step 3: Write `Apod.fromJson`** per the Interfaces block.

- [x] **Step 4: Run all checks.** Expected: all pass.

- [x] **Step 5: Owner experiment:** in the fixture test, change one entry's `title` to a number (`123`), run the test, read the type error, restore it.

- [x] **Step 6: Commit (after owner approval)**: `git commit -m "Add Apod.fromJson with fixture tests"`

### Task 4: `ApodService` fetches the feed with Dio

Concepts: adding a package (`flutter pub add`), an HTTP GET with Dio, `Future<List<Apod>>`, passing `Dio` in through the constructor (like Laravel dependency injection) so a test can give a fake one, a Dio interceptor that answers without the network.

**Files:**
- Modify: `pubspec.yaml` (via `flutter pub add dio`)
- Create: `lib/apod_service.dart`
- Create: `test/apod_service_test.dart`

**Interfaces:**
- Produces: `class ApodService { ApodService(Dio dio); Future<List<Apod>> fetchRecent(); }` in `package:nasa_explorer/apod_service.dart`. `fetchRecent` sends GET to the feed URL, reads `response.data` as `List<dynamic>`, and maps each entry with `Apod.fromJson`.

- [x] **Step 1: Add Dio:** `flutter pub add dio`. Check that `pubspec.yaml` now lists `dio`.

- [x] **Step 2: Write the failing test** in `test/apod_service_test.dart`

```dart
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/apod_service.dart';

void main() {
  test('fetchRecent turns the feed into Apods', () async {
    final feed =
        jsonDecode(File('test/fixtures/apod_feed_sample.json').readAsStringSync())
            as List<dynamic>;
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(requestOptions: options, data: feed, statusCode: 200),
          );
        },
      ),
    );

    final apods = await ApodService(dio).fetchRecent();

    expect(apods, hasLength(feed.length));
    expect(apods.first.date, (feed.first as Map<String, dynamic>)['date']);
  });
}
```

- [x] **Step 3: Run it and see it fail**

Run: `flutter test test/apod_service_test.dart`
Expected: FAIL; `apod_service.dart` does not exist.

- [x] **Step 4: Write `ApodService`** per the Interfaces block.

- [x] **Step 5: Run all checks.** Expected: all pass.

- [x] **Step 6: Commit (after owner approval)**: `git commit -m "Add ApodService with Dio"`

### Task 5: Start the app on today's entry

Concepts: `async main()`, `await` before `runApp`, why the screen did not need to change, what happens with no internet (Stage 4's problem).

**Files:**
- Modify: `lib/main.dart`
- Modify: `test/widget_test.dart`

**Interfaces:**
- Produces: `MyApp({super.key, required Apod apod})`, `home: ApodScreen(apod: apod)`. `main()` is `async`: it awaits `ApodService(Dio()).fetchRecent()` and calls `runApp(MyApp(apod: apods.first))`.

- [x] **Step 1: Update the test.** In `test/widget_test.dart`, pump `const MyApp(apod: sampleImageApod)` (import `sample_apods.dart`). The test still uses the sample, so it never needs the network.

- [x] **Step 2: Run it and see it fail**

Run: `flutter test test/widget_test.dart`
Expected: FAIL; `MyApp` has no `apod` parameter.

- [x] **Step 3: Rewrite `main.dart`** per the Interfaces block.

- [x] **Step 4: Run all checks.** Expected: all pass.

- [x] **Step 5: Manual run** on the emulator: `flutter run -d emulator-5554`.
Expected: after a short blank screen, the app shows the newest date from the feed (today or yesterday), with a picture or the video notice, clean explanation text and Read more.

- [x] **Step 6: Offline check:** turn on airplane mode in the emulator, press `R`. Record what happens (blank screen or error). Do not fix it: this is the problem Stage 4 solves.

- [x] **Step 7: Close Stage 3 in the docs.** `docs/PROJECT_MEMORY.md`: tick Stage 3, add checkpoints with verification results and the offline result, set the next task to the Stage 4 plan. `docs/LEARNING_LOG.md`: record the concepts covered in Tasks 1 to 5. Update the Technology table if anything changed.

- [x] **Step 8: Commit (after owner approval)**

```
git add lib test docs pubspec.yaml pubspec.lock
git commit -m "Open the app on today's APOD and complete Stage 3"
```
