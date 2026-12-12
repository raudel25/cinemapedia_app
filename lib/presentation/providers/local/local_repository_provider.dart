import 'package:cinemapedia_app/domain/repositories/local_repository.dart';
import 'package:cinemapedia_app/infrastructure/data/isar_data.dart';
import 'package:cinemapedia_app/infrastructure/repositories/local_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localRepositoryProvider =
    Provider<LocalRepository>((ref) => LocalRepositoryImpl(data: IsarData()));
