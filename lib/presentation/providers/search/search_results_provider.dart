import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef SearchState = ({String query, List<Movie> movies});

/// The last search, so the search opens again with its query and results.
final searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);

class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() => (query: '', movies: const []);

  /// Searches in the language of the app; throws a [DataException] when the
  /// search fails, and keeps the last results.
  Future<List<Movie>> search(String query) async {
    final response = await ref
        .read(movieRepositoryProvider)
        .searchMovie(query, language: ref.read(localeProvider).toString());
    final movies = response.requireData();
    state = (query: query, movies: movies);
    return movies;
  }
}
