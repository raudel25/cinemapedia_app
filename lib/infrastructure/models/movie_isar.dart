import 'package:isar_community/isar.dart';

part 'movie_isar.g.dart';

/// A favorite movie saved with Isar. It keeps the name `Movie` of the
/// collection, so the favorites saved before still load.
@Name('Movie')
@Collection(accessor: 'movies')
class MovieIsar {
  Id isarId = Isar.autoIncrement;

  late bool adult;
  late String backdropPath;
  late List<String> genreIds;
  late int id;
  late String originalLanguage;
  late String originalTitle;
  late String overview;
  late double popularity;
  late String posterPath;
  late DateTime releaseDate;
  late String title;
  late bool video;
  late double voteAverage;
  late int voteCount;
}
