import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/domain/data/movie_data.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/entities/video.dart';
import 'package:cinemapedia_app/infrastructure/data/movie_db_client.dart';
import 'package:cinemapedia_app/infrastructure/mappers/movie_mapper.dart';
import 'package:cinemapedia_app/infrastructure/mappers/video_mapper.dart';
import 'package:cinemapedia_app/infrastructure/models/movie_moviedb_details.dart';
import 'package:cinemapedia_app/infrastructure/models/movie_moviedb_response.dart';
import 'package:cinemapedia_app/infrastructure/models/video_moviedb.dart';
import 'package:easy_localization/easy_localization.dart';

class MovieMovieDbData extends MovieData with MovieDbClient {
  /// A page of movies, without the ones that have no poster.
  Future<DataResponse<List<Movie>>> _movies(String path,
          {Map<String, dynamic> query = const {}, String? language}) =>
      get(
          path,
          (json) => MovieMovieDbResponse.fromJson(json)
              .results
              .map(MovieMapper.movieDbToEntity)
              .where((e) => e.posterPath != '-')
              .toList(),
          query: query,
          language: language);

  @override
  Future<DataResponse<List<Movie>>> getNowPlaying(
          {int page = 1, String? language}) =>
      _movies('/movie/now_playing', query: {'page': page}, language: language);

  @override
  Future<DataResponse<List<Movie>>> getUpcoming(
          {int page = 1, String? language}) =>
      _movies('/movie/upcoming', query: {'page': page}, language: language);

  @override
  Future<DataResponse<List<Movie>>> getPopular(
          {int page = 1, String? language}) =>
      _movies('/movie/popular', query: {'page': page}, language: language);

  @override
  Future<DataResponse<List<Movie>>> getTopRated(
          {int page = 1, String? language}) =>
      _movies('/movie/top_rated', query: {'page': page}, language: language);

  @override
  Future<DataResponse<List<Movie>>> getMoviesByCategory(int categoryId,
          {int page = 1, String? language}) =>
      _movies('/discover/movie',
          query: {'page': page, 'with_genres': categoryId}, language: language);

  @override
  Future<DataResponse<List<Movie>>> getSimilarMovies(int movieId,
          {String? language}) =>
      _movies('/movie/$movieId/similar', language: language);

  @override
  Future<DataResponse<List<Movie>>> searchMovie(String query,
          {String? language}) =>
      _movies('/search/movie', query: {'query': query}, language: language);

  @override
  Future<DataResponse<Movie>> getMovieById(String id, {String? language}) =>
      get(
          '/movie/$id',
          (json) => MovieMapper.movieDetailsToEntity(
              MovieMovieDbDetails.fromJson(json)),
          language: language,
          notFound: 'notFoundMovie'.tr());

  @override
  Future<DataResponse<List<Video>>> getYouTubeVideosById(int movieId,
          {String? language}) =>
      get(
          '/movie/$movieId/videos',
          (json) => MovieDbVideosResponse.fromJson(json)
              .results
              .where((e) => e.site == 'YouTube')
              .map(VideoMapper.movieDbVideoToEntity)
              .toList(),
          language: language);
}
