# cinemapedia_app

A Flutter app to browse movies, powered by the TMDB API
(https://developer.themoviedb.org/docs). It needs a `.env` with
`THE_MOVIE_DB_KEY` (copy `.env.template`); `.env` is bundled as an asset, so
the app does not start without it.

## Commands

```sh
flutter pub get                  # install dependencies
flutter run                      # run on a device or emulator
flutter analyze                  # lints (flutter_lints)
flutter test                     # unit and widget tests (need a .env, any key)
dart run build_runner build --delete-conflicting-outputs   # regenerate movie_isar.g.dart (Isar)
dart run flutter_launcher_icons  # regenerate the app icons from assets/icons/main.jpg
```

## Layout

```
lib/
  main.dart                     loads .env, language and theme, then runs the app
  config/
    constants/environment.dart  TMDB key and base URL
    router/app_router.dart      go_router: /home/:page and /home/:page/movie/:id
    theme/, language/           AppTheme and AppLanguage, saved in shared_preferences
    utils/                      DataResponse and number formats
  domain/
    entities/                   Movie, Actor, Category, Video (plain Dart)
    data/                       abstract data sources
    repositories/               abstract repositories
  infrastructure/
    data/                       TMDB data sources (Dio) and Isar (favorites)
    models/                     TMDB responses and MovieIsar (Isar collection)
    mappers/                    TMDB model and MovieIsar <-> entity
    repositories/               repository implementations (delegate to a data source)
  presentation/
    providers/                  Riverpod: lists, details, actors, favorites, locale, theme
    screens/movies/             Layout (bottom bar), Home, Categories, Favorites, Movie
    delegates/                  SearchMovieDelegate (debounced with streams)
    widgets/                    slideshow, horizontal lists, masonry, videos
assets/translations/            en-US.json and es-ES.json (easy_localization)
docs/screenshots/               screenshots of the README (iPhone 17 Pro simulator, 600 px wide)
test/
  helpers/fixtures.dart         TMDB JSON and entities for the tests
  helpers/fakes.dart            fake repositories and a fake Dio adapter
  infrastructure/               mappers and data sources (requests and parsing)
  presentation/                 providers (with ProviderContainer), screens and widgets
```

## Data flow

`Widget -> Provider -> Repository -> Data source (TMDB or Isar)`. Data
sources return a `DataResponse` (`success`, `message`, `data`) instead of
throwing; providers call `requireData()`, which throws a `DataException` when
the request failed, so the error ends up in their `AsyncValue`. A new data
source implements the abstract class of `domain/data` and is wired in the
repository provider of `presentation/providers`; a TMDB one mixes in
`MovieDbClient`, whose `get` sends the key and the language and turns any
failure into a failed `DataResponse`.

- Providers use `Notifier`, `AsyncNotifier` and `FutureProvider`, never the
  legacy `StateNotifier` or `StateProvider`.
- Remote data is an `AsyncValue`: every section shows its own loading
  indicator, and on an error an `ErrorRetry` whose button invalidates the
  provider. There is no global loader.
- Providers of remote data watch `localeProvider`, so they reload in the new
  language (the TMDB language follows the app's).
- The lists of movies are one family, `moviesProvider(MovieList)`
  (`MoviesNotifier`): it loads the first page when watched and appends the
  next ones with `loadNextPage`. When a page fails, the movies loaded so far
  are kept with the error and the next call retries that page.

## Tests

- Providers are tested with a `ProviderContainer` that overrides the
  repository providers with the fakes of `test/helpers/fakes.dart`; that is
  why the repository providers are typed with the abstract repository.
- Data sources are tested with `FakeHttpAdapter` set as the
  `httpClientAdapter` of their `dio`, so no test calls TMDB.
- `globalLanguage` is global: reset it in `setUp` when a test changes the
  locale.
- Every bug fixed gets a test that fails without the fix.

## Branches, CI and releases

- `develop` is the working branch. `main` only receives releases.
- `.github/workflows/ci.yml`: format, `flutter analyze`, `flutter test` and a
  debug APK build, on every push (except `main`) and on every pull request. It
  is also called by the release workflow.
- `.github/workflows/release.yml`: on every push to `main`, if the version in
  `pubspec.yaml` (`X.Y.Z+build`) has no tag `vX.Y.Z` yet, it runs the tests,
  builds the release APK (`cinemapedia-X.Y.Z.apk`) and publishes the GitHub
  release `vX.Y.Z` with the notes of that version from `CHANGELOG.md`. It
  needs the repository secret `THE_MOVIE_DB_KEY`, which is bundled in the
  APK, and signs with `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`
  and `ANDROID_KEY_ALIAS` (without them, with the debug key).
- Release builds are signed with `android/key.properties` and
  `android/release.jks` when they exist (both gitignored); otherwise with the
  debug key, so CI and fresh clones still build.
- To release, use the `/release` skill (`.claude/skills/release/`) or
  `scripts/release.sh <major|minor|patch|X.Y.Z> [--dry-run]` from a clean
  `develop` in sync with origin. The script bumps the version (and the build
  number), dates the changelog, runs the tests, merges `develop` into `main`
  and pushes both. Always confirm with the user before running it without
  `--dry-run`.
- Keep `## [Unreleased]` in `CHANGELOG.md` up to date as changes land: it
  becomes the release notes.
- Android uses Gradle 8.14.3, AGP 8.9.1, Kotlin 2.3.10 and NDK
  29.0.14033849, the versions of BizneAppMonorepo, so they are already in the
  local Gradle and SDK caches; change them together.

## Conventions

- User-facing texts go in both `assets/translations/*.json` and are used with
  `'key'.tr()`; never hardcode them.
- Entities never depend on TMDB models or Isar: map them in
  `infrastructure/mappers`.
- After changing `infrastructure/models/movie_isar.dart`, regenerate
  `movie_isar.g.dart`. Its collection keeps the name `Movie`, so the
  favorites already saved still load: don't rename it.
- Commit messages are short and lowercase, describing the change.
- Commits have no `Co-Authored-By` trailer or any other attribution to Claude.
- Record user-visible changes in `CHANGELOG.md`.
