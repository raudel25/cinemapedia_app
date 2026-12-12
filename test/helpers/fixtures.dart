import 'package:cinemapedia_app/domain/entities/movie.dart';

Map<String, dynamic> movieJson({
  int id = 1,
  String title = 'Movie 1',
  String? posterPath = '/poster.jpg',
  String? backdropPath = '/backdrop.jpg',
  List<int> genreIds = const [28, 12],
}) =>
    {
      'adult': false,
      'backdrop_path': backdropPath,
      'genre_ids': genreIds,
      'id': id,
      'original_language': 'en',
      'original_title': title,
      'overview': 'Overview of $title',
      'popularity': 100,
      'poster_path': posterPath,
      'release_date': '2024-12-01',
      'title': title,
      'video': false,
      'vote_average': 7.5,
      'vote_count': 1200,
    };

Map<String, dynamic> moviesPageJson(List<Map<String, dynamic>> movies,
        {int page = 1}) =>
    {
      'page': page,
      'results': movies,
      'total_pages': 10,
      'total_results': 200,
    };

Map<String, dynamic> movieDetailsJson({int id = 1, String? posterPath}) => {
      'adult': false,
      'backdrop_path': '/backdrop.jpg',
      'belongs_to_collection': null,
      'budget': 1000,
      'genres': [
        {'id': 28, 'name': 'Action'},
        {'id': 12, 'name': 'Adventure'},
      ],
      'homepage': '',
      'id': id,
      'imdb_id': 'tt0000001',
      'original_language': 'en',
      'original_title': 'Movie $id',
      'overview': 'Overview',
      'popularity': 10.5,
      'poster_path': posterPath ?? '/poster.jpg',
      'production_companies': [],
      'production_countries': [],
      'release_date': '2024-12-01',
      'revenue': 5000,
      'runtime': 120,
      'spoken_languages': [],
      'status': 'Released',
      'tagline': '',
      'title': 'Movie $id',
      'video': false,
      'vote_average': 8.1,
      'vote_count': 300,
    };

Map<String, dynamic> videoJson(
        {required String key, String site = 'YouTube'}) =>
    {
      'iso_639_1': 'en',
      'iso_3166_1': 'US',
      'name': 'Trailer $key',
      'key': key,
      'site': site,
      'size': 1080,
      'type': 'Trailer',
      'official': true,
      'published_at': '2024-11-01T10:00:00.000Z',
      'id': 'video-$key',
    };

Movie movie(int id, {String? title}) => Movie(
      adult: false,
      backdropPath: 'backdrop',
      genreIds: const ['Action'],
      id: id,
      originalLanguage: 'en',
      originalTitle: title ?? 'Movie $id',
      overview: 'Overview',
      popularity: 1,
      posterPath: 'poster',
      releaseDate: DateTime(2024),
      title: title ?? 'Movie $id',
      video: false,
      voteAverage: 7,
      voteCount: 10,
    );

List<Movie> movies(int from, int count) =>
    List.generate(count, (i) => movie(from + i));
