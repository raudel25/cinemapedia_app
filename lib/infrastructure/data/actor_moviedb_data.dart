import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/domain/data/actor_data.dart';
import 'package:cinemapedia_app/domain/entities/actor.dart';
import 'package:cinemapedia_app/infrastructure/data/movie_db_client.dart';
import 'package:cinemapedia_app/infrastructure/mappers/actor_mapper.dart';
import 'package:cinemapedia_app/infrastructure/models/credits_response.dart';

class ActorMovieDbData extends ActorData with MovieDbClient {
  @override
  Future<DataResponse<List<Actor>>> getActorsByMovie(String movieId,
          {String? language}) =>
      get(
          '/movie/$movieId/credits',
          (json) => CreditsResponse.fromJson(json)
              .cast
              .map(ActorMapper.castToEntity)
              .toList(),
          language: language);
}
