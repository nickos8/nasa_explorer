# Technical Decisions

> Records important choices and why they were made. Update an entry when a decision changes instead of silently replacing its history.

## Entry format

```text
### <Decision title>

**Decision:** <what was chosen>

**Reason:** <why>

**Tradeoff / known concern:** <optional>

**Revisit when:** <optional trigger>
```

## Decisions

### Three-layer AI framework (2026-12-07)

**Decision:** Portable AI Instructions v3.0.2 for behavior, this kit for project continuity, Superpowers for engineering procedure. Conflicts resolved in `AGENTS.md` "Framework integration".

**Reason:** One owner per responsibility avoids competing rules.

**Tradeoff / known concern:** Superpowers is upstream and changes; its defaults (frequent commits, delete code written before tests) are overridden locally rather than forked.

**Revisit when:** a Superpowers or Portable AI Instructions update changes the overlapping rules.

### Proposed stack (2026-12-07, proposed, not yet approved)

**Decision:** Flutter + Dart, Dio for HTTP, flutter_test; flutter_bloc and sqflite only in their roadmap stages.

**Reason:** Matches the owner's learning goals; each later package is introduced to fix a problem the owner has already felt.

**Tradeoff / known concern:** Dio is more than the `http` package needs for one GET request; chosen because the owner wants to learn it. Revisit if it adds no value by Stage 4.

**Revisit when:** the feature spec is confirmed.

### API key handling (2026-12-07, proposed)

**Decision:** Use `DEMO_KEY` until Stage 3, then a personal key passed with `--dart-define-from-file`, file ignored by Git.

**Reason:** Keeps the key out of Git history.

**Tradeoff / known concern:** The key is still extractable from the built app. Acceptable for a free, rate-limited NASA key; not acceptable for a sensitive key, which would need a backend proxy.

**Revisit when:** the app is published or uses a paid or sensitive key.

**Update 2026-12-10:** the APOD feed chosen below needs no key, so no key is used for now. The `NASA_API_KEY` setup in `AGENTS.md` and `env/example.json` stays until a feature needs a key or the owner decides to remove it.

### App feature: APOD with saved favorites (2026-12-10)

**Decision:** The app shows Astronomy Picture of the Day entries from `https://science.nasa.gov/wp-json/wp/v2/apod-basic`. The user saves an entry to favorites (SQLite), views saved entries, edits a personal note on each, and deletes them. NASA's own text is never edited. Stage 2 shows one hard-coded APOD sample.

**Reason:** Chosen by the owner. One flat JSON object per day, no API key, and real data worth saving gives Stage 7 a natural create/read/update/delete flow. Planets were considered (facts hard-coded, photos from the NASA Image Library) but saving hard-coded facts to SQLite has no purpose.

**Tradeoff / known concern:** Checked live 2026-12-10: the feed returns the 25 most recent days, newest first; `explanation` and `credit` contain HTML; `media_type` can be `video` (3 of 25); `url` is the article page, the picture is `hdurl` (very large; `?w=1200` returns a 273 KB JPEG); the image host sends `access-control-allow-origin: *`. The old `api.nasa.gov/planetary/apod` endpoint timed out. The feed is undocumented, so its shape may change.

**Revisit when:** the feed changes shape or stops responding.

**Picture URL rule (checked 2026-12-15):** take `hdurl`, replace `content/dam/` with `dynamicimage/assets/`, then add `?w=1200&fit=clip`. Checked on `Seagull_Wan_4718.jpg`: the plain `hdurl` + `?w=1200&fit=clip` returned the full 4718×3100 picture (resize ignored); the `dynamicimage/assets/` form returned 1200×788. The video entry in the fixture (2026-12-09) also has a full `hdurl` URL (a still picture, `aurora_variable_planetary_transits_offset_4K.jpg`), so a non-empty `hdurl` does not mean an image entry: decide with `media_type`.

### Target architecture: follow pokemon_v2, Bloc instead of Cubit (2026-12-10)

**Decision:** The finished app follows the architecture of the owner's `nickos8/pokemon_v2` (`main` checked 2026-12-10): one feature folder `lib/features/apod/` with `domain/` (entities, repository interfaces, use cases), `data/` (datasources, models, repository implementations) and `presentation/` (`bloc/` with separate event, state and bloc files, `pages/`, `widgets/`), plus `lib/core/` (`di/`, `theme/`, `utils/`) and `test/fakes/` with fake repositories. State management uses Bloc with sealed event classes, not Cubit. Planned blocs: `FeedBloc` (like `SearchBloc`) and `FavoritesBloc` (like `CollectionBloc`). Repository interfaces return `Either<Failure, T>`.

Target layout:

```text
lib/core/di/            injection.dart, network_module.dart, storage_module.dart
lib/core/theme/         app_theme.dart
lib/core/utils/         html_to_text.dart
lib/features/apod/domain/entities/       apod.dart
lib/features/apod/domain/repositories/   apod_repository.dart, favorites_repository.dart
lib/features/apod/domain/usecases/       get_recent_apods.dart, favorites_usecases.dart
lib/features/apod/data/datasources/      apod_remote_data_source.dart, favorites_database.dart, favorites_local_data_source.dart
lib/features/apod/data/models/           apod_model.dart, favorite_row.dart
lib/features/apod/data/repositories/     apod_repository_impl.dart, favorites_repository_impl.dart
lib/features/apod/presentation/bloc/     feed_bloc/event/state, favorites_bloc/event/state
lib/features/apod/presentation/pages/    home_page.dart (Feed | Favorites)
lib/features/apod/presentation/widgets/  feed_widget, apod_list_tile, apod_detail_widget, favorites_widget, favorite_tile, edit_note_dialog
test/fixtures/apod_feed_sample.json, test/fakes/, test/features/apod/{data,domain,presentation}/, flow tests
```

**Reason:** Chosen by the owner. pokemon_v2 is the same kind of app (remote search plus a local SQLite collection with update and delete), so its structure maps one to one.

**Tradeoff / known concern:** pokemon_v2 also uses code generation (`freezed`, `json_serializable`, `injectable`/`get_it`) and `dartz`. Here each is written by hand first (manual `fromJson`, manual dependency wiring) and a library is added only after the owner has felt the problem it solves. Full use cases may add files without logic in an app this size; Stage 6 may drop them.

**Revisit when:** Stage 6 starts, or a stage shows a layer adds no value.
