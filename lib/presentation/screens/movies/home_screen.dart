import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/widgets/widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  static const name = 'home-screen';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moviesSlideShow = ref.watch(moviesSlideshowProvider);

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          automaticallyImplyLeading: false,
          floating: true,
          flexibleSpace: FlexibleSpaceBar(
            title: CustomAppBar(),
            titlePadding: EdgeInsets.zero,
          ),
        ),
        SliverList(
            delegate: SliverChildBuilderDelegate(
                childCount: 1,
                (context, index) => Column(
                      children: [
                        if (moviesSlideShow.isNotEmpty)
                          MovieSlideShow(movies: moviesSlideShow),
                        _MoviesSection(
                            title: 'inMovieTheaters'.tr(),
                            list: MovieList.nowPlaying),
                        _MoviesSection(
                            title: 'popular'.tr(), list: MovieList.popular),
                        _MoviesSection(
                            title: 'upcoming'.tr(), list: MovieList.upcoming),
                        _MoviesSection(
                            title: 'topRated'.tr(), list: MovieList.topRated),
                      ],
                    )))
      ],
    );
  }
}

/// A horizontal list of movies that loads its next pages while scrolling.
class _MoviesSection extends ConsumerWidget {
  final String title;
  final MovieList list;

  const _MoviesSection({required this.title, required this.list});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movies = ref.watch(moviesProvider(list));

    // keep showing the movies while the next page loads or after it fails
    if (movies.hasValue) {
      return MovieHorizontalListView(
        title: title,
        movies: movies.requireValue,
        loadNextPage: ref.read(moviesProvider(list).notifier).loadNextPage,
      );
    }

    return SizedBox(
      height: 350,
      child: movies.hasError
          ? ErrorRetry(
              error: movies.error,
              onRetry: () => ref.invalidate(moviesProvider(list)))
          : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}
