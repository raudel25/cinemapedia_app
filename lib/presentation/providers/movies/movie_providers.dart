import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/locale/locale_provider.dart';
import 'package:cinemapedia_app/presentation/providers/movies/movie_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum MovieListKind { nowPlaying, popular, upcoming, topRated, category }

/// A paginated list of movies: one of the lists of TMDB, or the movies of a
/// genre.
class MovieList {
  final MovieListKind kind;
  final int? categoryId;

  const MovieList._(this.kind, [this.categoryId]);

  static const nowPlaying = MovieList._(MovieListKind.nowPlaying);
  static const popular = MovieList._(MovieListKind.popular);
  static const upcoming = MovieList._(MovieListKind.upcoming);
  static const topRated = MovieList._(MovieListKind.topRated);

  const MovieList.category(int id) : this._(MovieListKind.category, id);

  @override
  bool operator ==(Object other) =>
      other is MovieList &&
      other.kind == kind &&
      other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(kind, categoryId);
}

final moviesProvider =
    AsyncNotifierProvider.family<MoviesNotifier, List<Movie>, MovieList>(
        MoviesNotifier.new);

final nowPlayingMoviesProvider = moviesProvider(MovieList.nowPlaying);
final popularMoviesProvider = moviesProvider(MovieList.popular);
final upcomingMoviesProvider = moviesProvider(MovieList.upcoming);
final topRatedMoviesProvider = moviesProvider(MovieList.topRated);

final similarMoviesProvider =
    FutureProvider.family<List<Movie>, int>((ref, movieId) async {
  final language = ref.watch(localeProvider).toString();
  final response = await ref
      .watch(movieRepositoryProvider)
      .getSimilarMovies(movieId, language: language);
  return response.requireData();
});

/// Loads the first page when it is first watched, and again from the first
/// page when the language changes; [loadNextPage] appends the next ones.
class MoviesNotifier extends FamilyAsyncNotifier<List<Movie>, MovieList> {
  int _page = 1;

  /// Increases on every build, so a page that arrives after the list was
  /// reloaded is dropped.
  int _generation = 0;

  @override
  Future<List<Movie>> build(MovieList list) {
    ref.watch(localeProvider);
    _page = 1;
    _generation++;
    return _load(1);
  }

  Future<List<Movie>> _load(int page) async {
    final repository = ref.read(movieRepositoryProvider);
    final language = ref.read(localeProvider).toString();
    final response = await switch (arg.kind) {
      MovieListKind.nowPlaying =>
        repository.getNowPlaying(page: page, language: language),
      MovieListKind.popular =>
        repository.getPopular(page: page, language: language),
      MovieListKind.upcoming =>
        repository.getUpcoming(page: page, language: language),
      MovieListKind.topRated =>
        repository.getTopRated(page: page, language: language),
      MovieListKind.category => repository.getMoviesByCategory(arg.categoryId!,
          page: page, language: language),
    };
    return response.requireData();
  }

  /// Appends the next page. If it fails, the movies loaded so far are kept
  /// with the error, and the next call requests the same page again.
  Future<void> loadNextPage() async {
    final previous = state;
    if (previous.isLoading || !previous.hasValue) return;

    final generation = _generation;
    state = const AsyncLoading<List<Movie>>().copyWithPrevious(previous);
    final next = await AsyncValue.guard(() => _load(_page + 1));
    if (generation != _generation) return;

    if (next.hasError) {
      state = AsyncError<List<Movie>>(next.error!, next.stackTrace!)
          .copyWithPrevious(previous);
      return;
    }

    _page++;
    state = AsyncData([...previous.requireValue, ...next.requireValue]);
  }
}
