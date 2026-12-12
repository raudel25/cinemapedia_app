import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final isFavoriteMovieProvider = FutureProvider.family((ref, int movieId) {
  return ref.watch(localRepositoryProvider).isMovieFavorite(movieId);
});

final favoriteMoviesProvider =
    AsyncNotifierProvider<FavoriteMoviesNotifier, Map<int, Movie>>(
        FavoriteMoviesNotifier.new);

/// The favorites saved on the device, by id, loaded in pages of [pageSize].
class FavoriteMoviesNotifier extends AsyncNotifier<Map<int, Movie>> {
  static const pageSize = 20;

  int _page = 1;
  bool _isLastPage = false;

  @override
  Future<Map<int, Movie>> build() async {
    _page = 1;
    return _load(1);
  }

  Future<Map<int, Movie>> _load(int page) async {
    final movies = await ref
        .read(localRepositoryProvider)
        .loadMovies(page: page, size: pageSize);
    _isLastPage = movies.length < pageSize;
    return {for (final movie in movies) movie.id: movie};
  }

  Future<void> loadNextPage() async {
    final previous = state;
    if (_isLastPage || previous.isLoading || !previous.hasValue) return;

    state = const AsyncLoading<Map<int, Movie>>().copyWithPrevious(previous);
    final next = await AsyncValue.guard(() => _load(_page + 1));
    if (next.hasError) {
      state = AsyncError<Map<int, Movie>>(next.error!, next.stackTrace!)
          .copyWithPrevious(previous);
      return;
    }

    _page++;
    state = AsyncData({...previous.requireValue, ...next.requireValue});
  }

  /// Saves or removes [movie], then reloads the favorites from the device.
  Future<void> toggleFavorite(Movie movie) async {
    await ref.read(localRepositoryProvider).toggleFavorite(movie);
    ref.invalidate(isFavoriteMovieProvider(movie.id));
    ref.invalidateSelf();
  }
}
