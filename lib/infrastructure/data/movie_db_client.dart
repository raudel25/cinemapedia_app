import 'package:cinemapedia_app/config/constants/environment.dart';
import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:dio/dio.dart';

/// The Dio of TMDB and the request shared by its data sources.
mixin MovieDbClient {
  final dio = Dio(BaseOptions(
      baseUrl: Environment.theMovieDbBaseUrl,
      queryParameters: {'api_key': Environment.theMovieDbKey}));

  /// GETs [path] in [language] and parses the body with [parse]. A failed
  /// request returns a failed [DataResponse] instead of throwing; when TMDB
  /// answers 404, with [notFound] as its message.
  Future<DataResponse<T>> get<T>(
      String path, T Function(Map<String, dynamic> json) parse,
      {Map<String, dynamic> query = const {},
      String? language,
      String? notFound}) async {
    try {
      final response = await dio.get(path, queryParameters: {
        ...query,
        if (language != null) 'language': language.replaceAll('_', '-'),
      });
      return DataResponse(success: true, data: parse(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 && notFound != null) {
        return DataResponse(success: false, message: notFound);
      }
      return DataResponse(success: false);
    } catch (_) {
      return DataResponse(success: false);
    }
  }
}
