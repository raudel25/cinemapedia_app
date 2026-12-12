import 'package:cinemapedia_app/domain/entities/video.dart';
import 'package:cinemapedia_app/presentation/providers/locale/locale_provider.dart';
import 'package:cinemapedia_app/presentation/providers/movies/movie_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final videosFromMovieProvider =
    FutureProvider.family<List<Video>, int>((ref, movieId) async {
  final language = ref.watch(localeProvider).toString();
  final response = await ref
      .watch(movieRepositoryProvider)
      .getYouTubeVideosById(movieId, language: language);
  return response.requireData();
});
