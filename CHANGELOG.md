# Changelog

All notable changes to this project are documented here. The format is based
on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.2.0] - 2026-12-11

### Changed

- Every section loads on its own, with its own loading indicator, instead
  of a loader covering the whole app.
- When TMDB fails, each section shows the error with a button to try again,
  instead of staying empty. A page that fails while scrolling is requested
  again by scrolling.

### Fixed

- Changing the language also reloads the suggestions, trailers, cast and
  categories.
- The search shows an error when it fails, instead of no results.
- The categories come in the language of the app, not always in English.
- Opening a movie that TMDB doesn't have says it was not found.

## [1.1.0] - 2026-12-11

### Added

- A signed Android APK in every GitHub release.

### Changed

- The app id is `dev.raudel25.cinemapedia`, so it installs as a new app.
- The app is called Cinemapedia on iOS too.

### Fixed

- The search sent `Instance of 'LocaleNotifier'` as the language to TMDB,
  instead of the language of the app.
- Movies without poster are left out of the lists, as intended, instead of
  showing a broken image.
- The trailers and the cast are loaded in the language of the app.
- The slideshow no longer fails when there are fewer than 6 movies now
  playing.
- Leaving Categories before they load no longer leaves the loading
  indicator covering the app.

## [1.0.0] - 2024-12-15

### Added

- Home with a slideshow and infinite lists of movies now playing, popular,
  upcoming and top rated, from TMDB.
- Movie details: overview, genres, cast, YouTube trailers and similar movies.
- Categories: movies by genre, also opened from the genres of a movie.
- Search with debounce.
- Favorites saved on the device with Isar.
- English and Spanish; the movies are loaded in the language of the app.
- Light and dark theme, saved between sessions.
