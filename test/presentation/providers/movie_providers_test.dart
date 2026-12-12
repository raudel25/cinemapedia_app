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
  late FakeMovieRepository repository;

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
        overrides: [movieRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
    return container;
  }

  List<int> ids(AsyncValue<List<Movie>> movies) =>
      movies.requireValue.map((m) => m.id).toList();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    globalLanguage.locale = AppLanguage.defaultLocale;
    repository = FakeMovieRepository(onList: threePerPage);
  });

  group('MoviesNotifier', () {
    test('loads the first page when watched, in the language of the app',
        () async {
      final container = makeContainer();

      await container.read(popularMoviesProvider.future);

      expect(repository.calls.single,
          (method: 'popular', page: 1, language: 'en_US'));
      expect(ids(container.read(popularMoviesProvider)), [100, 101, 102]);
    });

    test('appends the next pages', () async {
      final container = makeContainer();
      await container.read(popularMoviesProvider.future);

      await container.read(popularMoviesProvider.notifier).loadNextPage();

      expect(repository.calls.map((c) => c.page), [1, 2]);
      expect(ids(container.read(popularMoviesProvider)),
          [100, 101, 102, 200, 201, 202]);
    });

    test('is an error when the first page fails', () async {
      repository.onList =
          (_) async => DataResponse(success: false, message: 'TMDB is down');
      final container = makeContainer();

      await expectLater(container.read(upcomingMoviesProvider.future),
          throwsA(isA<DataException>()));

      final state = container.read(upcomingMoviesProvider);
      expect(state.hasError, isTrue);
      expect((state.error as DataException).message, 'TMDB is down');
    });

    test('keeps the movies when a page fails, and retries that page', () async {
      final container = makeContainer();
      await container.read(upcomingMoviesProvider.future);
      final notifier = container.read(upcomingMoviesProvider.notifier);

      repository.onList = (_) async => DataResponse(success: false);
      await notifier.loadNextPage();
      final failed = container.read(upcomingMoviesProvider);
      expect(failed.hasError, isTrue);
      expect(ids(failed), [100, 101, 102]);

      repository.onList = threePerPage;
      await notifier.loadNextPage();

      expect(repository.calls.map((c) => c.page), [1, 2, 2]);
      expect(ids(container.read(upcomingMoviesProvider)),
          [100, 101, 102, 200, 201, 202]);
    });

    test('ignores a page requested while another one loads', () async {
      final container = makeContainer();
      await container.read(topRatedMoviesProvider.future);
      final pending = Completer<DataResponse<List<Movie>>>();
      repository.onList = (_) => pending.future;
      final notifier = container.read(topRatedMoviesProvider.notifier);

      final first = notifier.loadNextPage();
      await notifier.loadNextPage();
      pending.complete(DataResponse(success: true, data: movies(1, 3)));
      await first;

      expect(repository.calls, hasLength(2));
      expect(container.read(topRatedMoviesProvider).requireValue, hasLength(6));
    });

    test('reloads from the first page when the language changes', () async {
      final container = makeContainer();
      container.listen(nowPlayingMoviesProvider, (_, __) {});
      await container.read(nowPlayingMoviesProvider.future);
      await container.read(nowPlayingMoviesProvider.notifier).loadNextPage();

      await container.read(localeProvider.notifier).updateLocale(spanish);
      await container.read(nowPlayingMoviesProvider.future);

      expect(repository.calls.last,
          (method: 'nowPlaying', page: 1, language: 'es_ES'));
      expect(ids(container.read(nowPlayingMoviesProvider)), [100, 101, 102]);
    });

    test('drops a page that arrives after the language changed', () async {
      final container = makeContainer();
      container.listen(nowPlayingMoviesProvider, (_, __) {});
      await container.read(nowPlayingMoviesProvider.future);
      final pending = Completer<DataResponse<List<Movie>>>();
      repository.onList = (_) => pending.future;

      final page =
          container.read(nowPlayingMoviesProvider.notifier).loadNextPage();
      repository.onList = threePerPage;
      await container.read(localeProvider.notifier).updateLocale(spanish);
      await container.read(nowPlayingMoviesProvider.future);
      pending.complete(DataResponse(success: true, data: movies(900, 3)));
      await page;

      expect(ids(container.read(nowPlayingMoviesProvider)), [100, 101, 102]);
    });

    test('loads the movies of a category', () async {
      final container = makeContainer();

      await container.read(moviesProvider(const MovieList.category(28)).future);

      expect(repository.calls.single.method, 'category:28');
      expect(container.read(moviesProvider(const MovieList.category(28))).value,
          hasLength(3));
    });
  });

  group('moviesSlideshowProvider', () {
    test('shows the first 6 movies now playing', () async {
      repository.onList =
          (_) async => DataResponse(success: true, data: movies(1, 10));
      final container = makeContainer();
      container.listen(moviesSlideshowProvider, (_, __) {});

      await container.read(nowPlayingMoviesProvider.future);

      expect(container.read(moviesSlideshowProvider).map((m) => m.id),
          [1, 2, 3, 4, 5, 6]);
    });

    test('shows all of them when there are fewer than 6', () async {
      final container = makeContainer();
      container.listen(moviesSlideshowProvider, (_, __) {});

      expect(container.read(moviesSlideshowProvider), isEmpty);
      await container.read(nowPlayingMoviesProvider.future);

      expect(container.read(moviesSlideshowProvider), hasLength(3));
    });
  });

  group('searchProvider', () {
    test('searches in the language of the app and keeps the last search',
        () async {
      final container = makeContainer();

      final results =
          await container.read(searchProvider.notifier).search('dune');

      expect(repository.calls.single,
          (method: 'search:dune', page: 1, language: 'en_US'));
      expect(results, hasLength(3));
      expect(container.read(searchProvider), (query: 'dune', movies: results));
    });

    test('throws when the search fails, keeping the last one', () async {
      final container = makeContainer();
      await container.read(searchProvider.notifier).search('dune');

      repository.onList = (_) async => DataResponse(success: false);

      await expectLater(container.read(searchProvider.notifier).search('x'),
          throwsA(isA<DataException>()));
      expect(container.read(searchProvider).query, 'dune');
    });
  });

  group('movieProvider', () {
    setUp(() => repository.onMovie = (id, language) async => DataResponse(
        success: true, data: movie(int.parse(id), title: 'Movie $language')));

    test('loads a movie once, and again when the language changes', () async {
      final container = makeContainer();
      container.listen(movieProvider('7'), (_, __) {});

      expect((await container.read(movieProvider('7').future)).title,
          'Movie en_US');
      await container.read(movieProvider('7').future);
      expect(repository.calls, hasLength(1));

      await container.read(localeProvider.notifier).updateLocale(spanish);
      expect((await container.read(movieProvider('7').future)).title,
          'Movie es_ES');
      expect(repository.calls, hasLength(2));
    });

    test('is an error when the movie fails to load', () async {
      repository.onMovie = (_, __) async => DataResponse(success: false);
      final container = makeContainer();

      await expectLater(container.read(movieProvider('7').future),
          throwsA(isA<DataException>()));
    });
  });

  group('similarMoviesProvider', () {
    test('reloads the suggestions when the language changes', () async {
      final container = makeContainer();
      container.listen(similarMoviesProvider(7), (_, __) {});
      await container.read(similarMoviesProvider(7).future);

      await container.read(localeProvider.notifier).updateLocale(spanish);
      await container.read(similarMoviesProvider(7).future);

      expect(repository.calls.map((c) => (c.method, c.language)),
          [('similar:7', 'en_US'), ('similar:7', 'es_ES')]);
    });
  });
}
