import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/widgets/movies/movie_mazonry.dart';
import 'package:cinemapedia_app/presentation/widgets/shared/error_retry.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FavoritesScreen extends ConsumerWidget {
  static const name = 'favorites-screen';

  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteMoviesProvider);

    if (!favorites.hasValue) {
      return favorites.hasError
          ? ErrorRetry(
              error: favorites.error,
              onRetry: () => ref.invalidate(favoriteMoviesProvider))
          : const Center(child: CircularProgressIndicator());
    }

    final movies = favorites.requireValue.values.toList();

    if (movies.isEmpty) {
      final colors = Theme.of(context).colorScheme;
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.favorite_outline_sharp, size: 60, color: colors.primary),
            Text('Ohhh no!!',
                style: TextStyle(fontSize: 30, color: colors.primary)),
            Text('doNotHaveFavoriteMovies'.tr(),
                style: const TextStyle(
                  fontSize: 20,
                )),
            const SizedBox(height: 20),
            FilledButton.tonal(
                onPressed: () => context.push('/home/0'),
                child: Text('startSearch'.tr()))
          ],
        ),
      );
    }

    return MovieMasonry(
        movies: movies,
        loadNextPage: ref.read(favoriteMoviesProvider.notifier).loadNextPage);
  }
}
