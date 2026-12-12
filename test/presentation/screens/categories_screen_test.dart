import 'package:cinemapedia_app/config/language/app_language.dart';
import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/domain/entities/category.dart';
import 'package:cinemapedia_app/domain/repositories/category_repository.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/screens/screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

/// Answers with [response], and records the language of each request.
class FakeCategoryRepository extends CategoryRepository {
  DataResponse<List<Category>> response;
  final List<String?> languages = [];
  int get requests => languages.length;

  FakeCategoryRepository(this.response);

  @override
  Future<DataResponse<List<Category>>> getCategories({String? language}) async {
    languages.add(language);
    return response;
  }
}

final genres = DataResponse(success: true, data: [
  Category(id: 28, name: 'Action'),
  Category(id: 16, name: 'Animation'),
]);

void main() {
  late FakeCategoryRepository categories;
  late FakeMovieRepository movies;

  Future<void> pumpScreen(WidgetTester tester, {String? categoryName}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        categoryRepositoryProvider.overrideWithValue(categories),
        movieRepositoryProvider.overrideWithValue(movies),
      ],
      child: MaterialApp(
        home: Scaffold(body: CategoriesScreen(categoryName: categoryName)),
      ),
    ));
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    globalLanguage.locale = AppLanguage.defaultLocale;
    categories = FakeCategoryRepository(genres);
    // no movies: the posters would request network images
    movies = FakeMovieRepository(
        onList: (_) async => DataResponse(success: true, data: []));
  });

  testWidgets('shows the movies of the first category', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Action'), findsOneWidget);
    expect(find.text('Animation'), findsOneWidget);
    expect(movies.calls.single.method, 'category:28');
  });

  testWidgets('starts with the category of the genre tapped on a movie',
      (tester) async {
    await pumpScreen(tester, categoryName: 'Animation');

    expect(movies.calls.single.method, 'category:16');
  });

  testWidgets('shows the error with a retry button', (tester) async {
    categories.response = DataResponse(success: false, message: 'TMDB is down');
    await pumpScreen(tester);

    expect(find.text('TMDB is down'), findsOneWidget);
    expect(movies.calls, isEmpty);

    categories.response = genres;
    await tester.tap(find.text('retry'));
    await tester.pumpAndSettle();

    expect(categories.requests, 2);
    expect(find.text('Action'), findsOneWidget);
    expect(movies.calls.single.method, 'category:28');
  });

  testWidgets('reloads the categories when the language changes',
      (tester) async {
    await pumpScreen(tester);

    final container = ProviderScope.containerOf(
        tester.element(find.byType(CategoriesScreen)));
    await container
        .read(localeProvider.notifier)
        .updateLocale(const Locale('es', 'ES'));
    await tester.pumpAndSettle();

    expect(categories.languages, ['en_US', 'es_ES']);
  });
}
