import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/infrastructure/mappers/actor_mapper.dart';
import 'package:cinemapedia_app/infrastructure/mappers/movie_mapper.dart';
import 'package:cinemapedia_app/infrastructure/mappers/video_mapper.dart';
import 'package:cinemapedia_app/infrastructure/models/credits_response.dart';
import 'package:cinemapedia_app/infrastructure/models/movie_moviedb.dart';
import 'package:cinemapedia_app/infrastructure/models/movie_moviedb_details.dart';
import 'package:cinemapedia_app/infrastructure/models/video_moviedb.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

Cast cast({String? profilePath}) => Cast.fromJson({
      'adult': false,
      'gender': 2,
      'id': 7,
      'known_for_department': 'Acting',
      'name': 'Keanu Reeves',
      'original_name': 'Keanu Reeves',
      'popularity': 50.0,
      'profile_path': profilePath,
      'character': 'Neo',
      'credit_id': 'abc',
    });

void main() {
  group('MovieMapper.movieDbToEntity', () {
    test('maps the fields and builds the image urls', () {
      final movie = MovieMapper.movieDbToEntity(
          MovieMovieDb.fromJson(movieJson(id: 42, title: 'Dune')));

      expect(movie.id, 42);
      expect(movie.title, 'Dune');
      expect(movie.posterPath, endsWith('/t/p/w500/poster.jpg'));
      expect(movie.backdropPath, endsWith('/t/p/w500/backdrop.jpg'));
      expect(movie.releaseDate, DateTime(2024, 12, 1));
      expect(movie.voteAverage, 7.5);
      expect(movie.popularity, 100.0);
    });

    test('keeps the genre ids, as strings', () {
      final movie = MovieMapper.movieDbToEntity(
          MovieMovieDb.fromJson(movieJson(genreIds: [28, 12])));

      expect(movie.genreIds, ['28', '12']);
    });

    test('marks a movie without poster with "-"', () {
      final movie = MovieMapper.movieDbToEntity(
          MovieMovieDb.fromJson(movieJson(posterPath: null)));

      expect(movie.posterPath, '-');
    });

    test('uses a placeholder for a movie without backdrop', () {
      final movie = MovieMapper.movieDbToEntity(
          MovieMovieDb.fromJson(movieJson(backdropPath: null)));

      expect(movie.backdropPath, startsWith('https://'));
      expect(movie.backdropPath, isNot(contains('/t/p/w500')));
    });
  });

  group('MovieMapper.movieDetailsToEntity', () {
    test('uses the genre names', () {
      final movie = MovieMapper.movieDetailsToEntity(
          MovieMovieDbDetails.fromJson(movieDetailsJson(id: 5)));

      expect(movie.id, 5);
      expect(movie.genreIds, ['Action', 'Adventure']);
      expect(movie.posterPath, endsWith('/t/p/w500/poster.jpg'));
    });
  });

  group('ActorMapper', () {
    test('builds the profile url', () {
      final actor = ActorMapper.castToEntity(cast(profilePath: '/keanu.jpg'));

      expect(actor.id, 7);
      expect(actor.name, 'Keanu Reeves');
      expect(actor.character, 'Neo');
      expect(actor.profilePath, 'https://image.tmdb.org/t/p/w500/keanu.jpg');
    });

    test('uses a placeholder for an actor without photo', () {
      final actor = ActorMapper.castToEntity(cast());

      expect(actor.profilePath, startsWith('https://'));
      expect(actor.profilePath, isNot(contains('image.tmdb.org')));
    });
  });

  test('VideoMapper keeps the YouTube key', () {
    final video =
        VideoMapper.movieDbVideoToEntity(Result.fromJson(videoJson(key: 'k1')));

    expect(video.id, 'video-k1');
    expect(video.youTubeKey, 'k1');
    expect(video.name, 'Trailer k1');
    expect(video.publishedAt, DateTime.utc(2024, 11, 1, 10));
  });

  test('MovieMapper keeps every field through Isar', () {
    final saved = movie(5, title: 'Dune');

    final loaded = MovieMapper.isarToEntity(MovieMapper.entityToIsar(saved));

    List<Object> fields(Movie m) => [
          m.adult,
          m.backdropPath,
          m.genreIds,
          m.id,
          m.originalLanguage,
          m.originalTitle,
          m.overview,
          m.popularity,
          m.posterPath,
          m.releaseDate,
          m.title,
          m.video,
          m.voteAverage,
          m.voteCount,
        ];
    expect(fields(loaded), fields(saved));
  });
}
