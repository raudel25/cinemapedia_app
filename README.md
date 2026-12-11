# 🎬 Cinemapedia

A cross-platform movie discovery app built with **Flutter**, powered by [The Movie Database (TMDB) API](https://developer.themoviedb.org/docs). Browse now-playing, popular, upcoming and top-rated movies, explore by genre, watch trailers and keep a local list of favorites, in English or Spanish, in light or dark mode.

<!-- Add screenshots or a GIF here: they are the first thing a reviewer looks at -->
<!--
<p align="center">
  <img src="docs/screenshots/home.png" width="230" />
  <img src="docs/screenshots/movie.png" width="230" />
  <img src="docs/screenshots/favorites.png" width="230" />
</p>
-->

## ✨ Features

- **Home feed** with a featured slideshow and four infinite-scroll carousels (now playing, popular, upcoming, top rated).
- **Movie details**: poster, overview, genres, cast, YouTube trailers and similar movies.
- **Genre browsing**: tap a genre chip on any movie to jump to that category.
- **Debounced search** using a custom `SearchDelegate` backed by streams, with a loading indicator and remembered results.
- **Offline favorites** persisted locally with **Isar**, with paginated loading.
- **Internationalization** (🇺🇸 English / 🇪🇸 Spanish) with `easy_localization`. API content is re-fetched in the selected language.
- **Light / dark theme**, persisted across sessions.

## 🧱 Architecture

The project follows a **Clean Architecture** layout that keeps the UI independent of the data source:

```
lib/
├── config/            # Router, theme, language, env, shared utils
├── domain/            # Pure business layer
│   ├── entities/      #   Movie, Actor, Category, Video
│   ├── data/          #   Abstract data sources
│   └── repositories/  #   Abstract repositories
├── infrastructure/    # Concrete implementations
│   ├── data/          #   TMDB (Dio) and Isar data sources
│   ├── models/        #   API response models
│   ├── mappers/       #   API model → domain entity
│   └── repositories/  #   Repository implementations
└── presentation/      # UI layer
    ├── providers/     #   Riverpod state (pagination, caching, locale, theme)
    ├── screens/       #   Home, Categories, Favorites, Movie
    ├── delegates/     #   Search delegate
    └── widgets/       #   Reusable widgets
```

**Data flow:** `Widget → Riverpod Provider → Repository (abstract) → DataSource (TMDB / Isar)`

Swapping TMDB for another provider only requires a new `MovieData` implementation and a mapper. Domain and presentation stay unchanged.

## 🛠️ Tech stack

| Concern            | Package                                   |
| ------------------ | ----------------------------------------- |
| State management   | `flutter_riverpod`                        |
| Navigation         | `go_router` (nested routes, path params)  |
| HTTP               | `dio`                                     |
| Local database     | `isar`                                    |
| Preferences        | `shared_preferences`                      |
| i18n               | `easy_localization`, `intl`               |
| Config             | `flutter_dotenv`                          |
| UI                 | `card_swiper`, `animate_do`, `flutter_staggered_grid_view`, `youtube_player_flutter` |

## 🚀 Getting started

### Prerequisites

- Flutter SDK (Dart `>=3.4.3`)
- A free TMDB API key: [create one here](https://www.themoviedb.org/settings/api)

### Setup

```bash
git clone https://github.com/raudel25/cinemapedia_app.git
cd cinemapedia_app

# 1. Configure environment variables
cp .env.template .env
#    then set THE_MOVIE_DB_KEY in .env

# 2. Install dependencies
flutter pub get

# 3. Generate Isar schemas (only needed if you change entities)
dart run build_runner build --delete-conflicting-outputs

# 4. Run
flutter run
```

### Environment variables

| Variable           | Description        |
| ------------------ | ------------------ |
| `THE_MOVIE_DB_KEY` | Your TMDB API key  |

## 📄 License

This project is for educational and portfolio purposes. Movie data and images are provided by [TMDB](https://www.themoviedb.org/). This product uses the TMDB API but is not endorsed or certified by TMDB.
