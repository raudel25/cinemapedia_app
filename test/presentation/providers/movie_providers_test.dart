import 'dart:async';

import 'package:cinemapedia_app/config/language/app_language.dart';
import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';
import '../../helpers/fixtures.dart';

const spanish = Locale('es', 'ES');

/// Page n of every list has the movies n*100, n*100+1 and n*100+2.
Future<DataResponse<List<Movie>>> threePerPage(MovieCall call) async =>
    DataResponse(success: true, data: movies(call.page * 100, 3));

void main() {
  // The global snack bar, which shows the errors, needs the binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeMovieRepository repository;

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
        overrides: [movieRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    globalLanguage.locale = AppLanguage.defaultLocale;
    repository = FakeMovieRepository(onList: threePerPage);
  });

  group('MoviesNotifier', () {
    test('loads the pages in order, in the language of the app', () async {
      final container = makeContainer();
      final notifier = container.read(popularMoviesProvider.notifier);

      await notifier.loadNextPage();
      await notifier.loadNextPage();

      expect(repository.calls, [
        (method: 'popular', page: 1, language: 'en_US'),
        (method: 'popular', page: 2, language: 'en_US'),
      ]);
      expect(container.read(popularMoviesProvider).map((m) => m.id),
          [100, 101, 102, 200, 201, 202]);
    });

    test('retries the same page after an error', () async {
      var fail = true;
      repository.onList = (call) async =>
          fail ? DataResponse(success: false) : await threePerPage(call);
      final container = makeContainer();
      final notifier = container.read(upcomingMoviesProvider.notifier);

      await notifier.loadNextPage();
      expect(container.read(upcomingMoviesProvider), isEmpty);

      fail = false;
      await notifier.loadNextPage();

      expect(repository.calls.map((c) => c.page), [1, 1]);
      expect(container.read(upcomingMoviesProvider), hasLength(3));
    });

    test('ignores a page requested while another one loads', () async {
      final pending = Completer<DataResponse<List<Movie>>>();
      repository.onList = (_) => pending.future;
      final container = makeContainer();
      final notifier = container.read(topRatedMoviesProvider.notifier);

      final first = notifier.loadNextPage();
      await notifier.loadNextPage();
      pending.complete(DataResponse(success: true, data: movies(1, 3)));
      await first;

      expect(repository.calls, hasLength(1));
      expect(container.read(topRatedMoviesProvider), hasLength(3));
    });

    test('reloads from the first page when the language changes', () async {
      final container = makeContainer();
      container.listen(nowPlayingMoviesProvider, (_, __) {});
      final notifier = container.read(nowPlayingMoviesProvider.notifier);
      await notifier.loadNextPage();
      await notifier.loadNextPage();

      container.read(localeProvider.notifier).updateLocale(spanish);
      await pumpEventQueue();

      expect(repository.calls.last,
          (method: 'nowPlaying', page: 1, language: 'es_ES'));
      expect(container.read(nowPlayingMoviesProvider).map((m) => m.id),
          [100, 101, 102]);
    });

    test('loads the movies of a category', () async {
      final container = makeContainer();

      await container
          .read(moviesByCategoryProvider(28).notifier)
          .loadNextPage();

      expect(repository.calls.single.method, 'category:28');
      expect(container.read(moviesByCategoryProvider(28)), hasLength(3));
      expect(container.read(moviesByCategoryProvider(35)), isEmpty);
    });
  });

  group('moviesSlideshowProvider', () {
    test('shows the first 6 movies now playing', () async {
      repository.onList =
          (_) async => DataResponse(success: true, data: movies(1, 10));
      final container = makeContainer();

      await container.read(nowPlayingMoviesProvider.notifier).loadNextPage();

      expect(container.read(moviesSlideshowProvider).map((m) => m.id),
          [1, 2, 3, 4, 5, 6]);
    });

    test('shows all of them when there are fewer than 6', () async {
      final container = makeContainer();

      expect(container.read(moviesSlideshowProvider), isEmpty);
      await container.read(nowPlayingMoviesProvider.notifier).loadNextPage();

      expect(container.read(moviesSlideshowProvider), hasLength(3));
    });
  });

  test('searchResultMoviesProvider searches in the language of the app',
      () async {
    final container = makeContainer();

    final results = await container
        .read(searchResultMoviesProvider.notifier)
        .loadMovies('dune');

    expect(repository.calls.single,
        (method: 'search:dune', page: 1, language: 'en_US'));
    expect(results, hasLength(3));
    expect(container.read(searchResultMoviesProvider), results);
    expect(container.read(searchQueryProvider), 'dune');
  });

  group('movieInfoProvider', () {
    setUp(() => repository.onMovie = (id, language) async => DataResponse(
        success: true, data: movie(int.parse(id), title: 'Movie $language')));

    test('caches a movie by language', () async {
      final container = makeContainer();
      final notifier = container.read(movieInfoProvider.notifier);

      await notifier.loadMovie('7');
      await notifier.loadMovie('7');
      expect(repository.calls, hasLength(1));
      expect(container.read(movieInfoProvider)['7']!.title, 'Movie en_US');

      container.read(localeProvider.notifier).updateLocale(spanish);
      await notifier.loadMovie('7');
      expect(repository.calls, hasLength(2));
      expect(container.read(movieInfoProvider)['7']!.title, 'Movie es_ES');
    });

    test('keeps nothing when the movie fails to load', () async {
      repository.onMovie = (_, __) async => DataResponse(success: false);
      final container = makeContainer();

      await container.read(movieInfoProvider.notifier).loadMovie('7');

      expect(container.read(movieInfoProvider), isEmpty);
    });
  });
}
