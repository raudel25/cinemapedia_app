import 'package:cinemapedia_app/domain/entities/category.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoryProvider = FutureProvider<List<Category>>((ref) async {
  final language = ref.watch(localeProvider).toString();
  final response = await ref
      .watch(categoryRepositoryProvider)
      .getCategories(language: language);
  return response.requireData();
});
