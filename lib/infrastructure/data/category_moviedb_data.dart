import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/domain/data/category_data.dart';
import 'package:cinemapedia_app/domain/entities/category.dart';
import 'package:cinemapedia_app/infrastructure/data/movie_db_client.dart';
import 'package:cinemapedia_app/infrastructure/mappers/category_mapper.dart';
import 'package:cinemapedia_app/infrastructure/models/category_response.dart';

class CategoryMovieDbData extends CategoryData with MovieDbClient {
  @override
  Future<DataResponse<List<Category>>> getCategories({String? language}) => get(
      '/genre/movie/list',
      (json) => GenresResponse.fromJson(json)
          .genres
          .map(CategoryMapper.categoryMovieDbToEntity)
          .toList(),
      language: language);
}
