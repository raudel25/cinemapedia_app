import 'package:cinemapedia_app/domain/entities/actor.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final actorsByMovieProvider =
    FutureProvider.family<List<Actor>, String>((ref, movieId) async {
  final language = ref.watch(localeProvider).toString();
  final response = await ref
      .watch(actorRepositoryProvider)
      .getActorsByMovie(movieId, language: language);
  return response.requireData();
});
