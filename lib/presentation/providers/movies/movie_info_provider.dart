import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/locale/locale_provider.dart';
import 'package:cinemapedia_app/presentation/providers/movies/movie_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The details of a movie, in the language of the app.
final movieProvider =
    FutureProvider.family<Movie, String>((ref, movieId) async {
  final language = ref.watch(localeProvider).toString();
  final response = await ref
      .watch(movieRepositoryProvider)
      .getMovieById(movieId, language: language);
  return response.requireData();
});
