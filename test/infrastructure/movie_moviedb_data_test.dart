import 'package:cinemapedia_app/infrastructure/data/actor_moviedb_data.dart';
import 'package:cinemapedia_app/infrastructure/data/category_moviedb_data.dart';
import 'package:cinemapedia_app/infrastructure/data/movie_moviedb_data.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';

void main() {
  setUpAll(() => dotenv.testLoad(fileInput: 'THE_MOVIE_DB_KEY=test-key'));

  MovieMovieDbData dataWith(FakeHttpAdapter adapter) =>
      MovieMovieDbData()..dio.httpClientAdapter = adapter;

  group('MovieMovieDbData', () {
    test('requests a page with the api key and the language', () async {
      final adapter = FakeHttpAdapter(
          (_) => (status: 200, body: moviesPageJson([movieJson()])));

      await dataWith(adapter).getNowPlaying(page: 3, language: 'es_ES');

      final request = adapter.requests.single;
      expect(request.uri.path, '/3/movie/now_playing');
      expect(request.queryParameters, {
        'api_key': 'test-key',
        'page': 3,
        'language': 'es-ES',
      });
    });

    test('each list calls its endpoint', () async {
      final adapter =
          FakeHttpAdapter((_) => (status: 200, body: moviesPageJson([])));
      final data = dataWith(adapter);

      await data.getPopular();
      await data.getUpcoming();
      await data.getTopRated();
      await data.getMoviesByCategory(28);
      await data.getSimilarMovies(9);
      await data.searchMovie('dune');

      expect(adapter.requests.map((r) => r.uri.path), [
        '/3/movie/popular',
        '/3/movie/upcoming',
        '/3/movie/top_rated',
        '/3/discover/movie',
        '/3/movie/9/similar',
        '/3/search/movie',
      ]);
      expect(adapter.requests[3].queryParameters['with_genres'], 28);
      expect(adapter.requests[5].queryParameters['query'], 'dune');
    });

    test('drops the movies without poster', () async {
      final adapter = FakeHttpAdapter((_) => (
            status: 200,
            body: moviesPageJson([
              movieJson(id: 1),
              movieJson(id: 2, posterPath: null),
              movieJson(id: 3),
            ])
          ));

      final response = await dataWith(adapter).getPopular();

      expect(response.success, isTrue);
      expect(response.data!.map((m) => m.id), [1, 3]);
    });

    test('fails without throwing when the api fails', () async {
      final adapter = FakeHttpAdapter(
          (_) => (status: 500, body: {'status_message': 'error'}));

      final response = await dataWith(adapter).getTopRated();

      expect(response.success, isFalse);
      expect(response.data, isNull);
    });

    test('loads the details of a movie', () async {
      final adapter =
          FakeHttpAdapter((_) => (status: 200, body: movieDetailsJson(id: 8)));

      final response =
          await dataWith(adapter).getMovieById('8', language: 'en_US');

      expect(adapter.requests.single.uri.path, '/3/movie/8');
      expect(response.data!.id, 8);
      expect(response.data!.genreIds, ['Action', 'Adventure']);
    });

    test('says the movie was not found when TMDB answers 404', () async {
      final adapter = FakeHttpAdapter(
          (_) => (status: 404, body: {'status_message': 'not found'}));

      final response = await dataWith(adapter).getMovieById('0');

      expect(response.success, isFalse);
      expect(response.message, 'notFoundMovie');
    });

    test('keeps only the YouTube videos, in the language', () async {
      final adapter = FakeHttpAdapter((_) => (
            status: 200,
            body: {
              'id': 1,
              'results': [
                videoJson(key: 'a'),
                videoJson(key: 'b', site: 'Vimeo'),
                videoJson(key: 'c'),
              ],
            }
          ));

      final response =
          await dataWith(adapter).getYouTubeVideosById(1, language: 'es_ES');

      expect(response.data!.map((v) => v.youTubeKey), ['a', 'c']);
      expect(adapter.requests.single.queryParameters['language'], 'es-ES');
    });
  });

  test('ActorMovieDbData requests the cast in the language', () async {
    final adapter = FakeHttpAdapter((_) => (
          status: 200,
          body: {
            'id': 1,
            'cast': [
              {
                'adult': false,
                'gender': 1,
                'id': 3,
                'known_for_department': 'Acting',
                'name': 'Zendaya',
                'original_name': 'Zendaya',
                'popularity': 40.0,
                'profile_path': '/z.jpg',
                'character': 'Chani',
                'credit_id': 'c1',
              }
            ],
            'crew': [],
          }
        ));
    final data = ActorMovieDbData()..dio.httpClientAdapter = adapter;

    final response = await data.getActorsByMovie('1', language: 'es_ES');

    expect(response.data!.single.name, 'Zendaya');
    expect(adapter.requests.single.uri.path, '/3/movie/1/credits');
    expect(adapter.requests.single.queryParameters['language'], 'es-ES');
  });

  test('CategoryMovieDbData requests the genres in the language', () async {
    final adapter = FakeHttpAdapter((_) => (
          status: 200,
          body: {
            'genres': [
              {'id': 28, 'name': 'Acción'},
            ],
          }
        ));
    final data = CategoryMovieDbData()..dio.httpClientAdapter = adapter;

    final response = await data.getCategories(language: 'es_ES');

    expect(response.data!.single.name, 'Acción');
    expect(adapter.requests.single.uri.path, '/3/genre/movie/list');
    expect(adapter.requests.single.queryParameters['language'], 'es-ES');
  });
}
