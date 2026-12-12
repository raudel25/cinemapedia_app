import 'dart:async';

import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/domain/entities/category.dart';
import 'package:cinemapedia_app/domain/repositories/category_repository.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/screens/screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

/// Answers [getCategories] when [response] completes.
class PendingCategoryRepository extends CategoryRepository {
  final response = Completer<DataResponse<List<Category>>>();

  @override
  Future<DataResponse<List<Category>>> getCategories({String? language}) =>
      response.future;
}

void main() {
  testWidgets('hides the loader when it is left while loading', (tester) async {
    final categories = PendingCategoryRepository();
    final loading = <bool>[];
    final showCategories = ValueNotifier(true);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        categoryRepositoryProvider.overrideWithValue(categories),
        movieRepositoryProvider.overrideWithValue(FakeMovieRepository(
            onList: (_) async => DataResponse(success: true, data: []))),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: showCategories,
            builder: (_, show, __) => show
                ? CategoriesScreen(categoryName: null, setLoading: loading.add)
                : const SizedBox(),
          ),
        ),
      ),
    ));
    await tester.pump();
    expect(loading, [true]);

    // another tab replaces the screen before the categories arrive
    showCategories.value = false;
    await tester.pump();
    categories.response.complete(
        DataResponse(success: true, data: [Category(id: 28, name: 'Action')]));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(loading, [true, false]);
  });
}
