import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/entities/video.dart';
import 'package:cinemapedia_app/domain/repositories/local_repository.dart';
import 'package:cinemapedia_app/domain/repositories/movie_repository.dart';
import 'package:dio/dio.dart';

typedef MoviesLoader = Future<DataResponse<List<Movie>>> Function(
    {int page, String? language});

/// A call made to [FakeMovieRepository]: the method, page and language.
typedef MovieCall = ({String method, int page, String? language});

/// Answers every list with [onList], and records the calls it receives.
class FakeMovieRepository extends MovieRepository {
  final List<MovieCall> calls = [];
  Future<DataResponse<List<Movie>>> Function(MovieCall call) onList;
  Future<DataResponse<Movie>> Function(String id, String? language)? onMovie;

  FakeMovieRepository({required this.onList, this.onMovie});

  Future<DataResponse<List<Movie>>> _list(
      String method, int page, String? language) {
    final call = (method: method, page: page, language: language);
    calls.add(call);
    return onList(call);
  }

  @override
  Future<DataResponse<List<Movie>>> getNowPlaying(
          {int page = 1, String? language}) =>
      _list('nowPlaying', page, language);

  @override
  Future<DataResponse<List<Movie>>> getPopular(
          {int page = 1, String? language}) =>
      _list('popular', page, language);

  @override
  Future<DataResponse<List<Movie>>> getUpcoming(
          {int page = 1, String? language}) =>
      _list('upcoming', page, language);

  @override
  Future<DataResponse<List<Movie>>> getTopRated(
          {int page = 1, String? language}) =>
      _list('topRated', page, language);

  @override
  Future<DataResponse<List<Movie>>> getMoviesByCategory(int categoryId,
          {int page = 1, String? language}) =>
      _list('category:$categoryId', page, language);

  @override
  Future<DataResponse<List<Movie>>> getSimilarMovies(int movieId,
          {String? language}) =>
      _list('similar:$movieId', 1, language);

  @override
  Future<DataResponse<List<Movie>>> searchMovie(String query,
          {String? language}) =>
      _list('search:$query', 1, language);

  @override
  Future<DataResponse<Movie>> getMovieById(String id, {String? language}) {
    calls.add((method: 'movie:$id', page: 1, language: language));
    return onMovie!(id, language);
  }

  @override
  Future<DataResponse<List<Video>>> getYouTubeVideosById(int movieId,
          {String? language}) =>
      throw UnimplementedError();
}

/// Keeps the favorites in memory, in insertion order.
class FakeLocalRepository extends LocalRepository {
  final Map<int, Movie> favorites = {};

  @override
  Future<bool> isMovieFavorite(int movieId) async =>
      favorites.containsKey(movieId);

  @override
  Future<List<Movie>> loadMovies({int page = 1, int size = 10}) async =>
      favorites.values.skip((page - 1) * size).take(size).toList();

  @override
  Future<void> toggleFavorite(Movie movie) async {
    if (favorites.remove(movie.id) == null) favorites[movie.id] = movie;
  }
}

/// A Dio adapter that answers with [handler] and records the requests.
class FakeHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final ({int status, Object body}) Function(RequestOptions options) handler;

  FakeHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final response = handler(options);
    return ResponseBody.fromString(jsonEncode(response.body), response.status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        });
  }

  @override
  void close({bool force = false}) {}
}
