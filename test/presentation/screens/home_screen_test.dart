import 'package:cinemapedia_app/config/language/app_language.dart';
import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/screens/screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  setUp(() => globalLanguage.locale = AppLanguage.defaultLocale);

  testWidgets('each list shows its error, and retries only that list',
      (tester) async {
    var fail = true;
    // no movies: the posters would request network images
    final repository = FakeMovieRepository(
        onList: (_) async => fail
            ? DataResponse(success: false)
            : DataResponse(success: true, data: []));

    await tester.pumpWidget(ProviderScope(
      overrides: [movieRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: Scaffold(body: HomeScreen())),
    ));
    await tester.pumpAndSettle();

    // the four lists fit in the test screen up to the third one
    expect(find.text('retry'), findsWidgets);
    expect(repository.calls.map((c) => c.method).toSet(),
        {'nowPlaying', 'popular', 'upcoming', 'topRated'});

    fail = false;
    final before = repository.calls.length;
    await tester.tap(find.text('retry').first);
    await tester.pumpAndSettle();

    expect(repository.calls.skip(before).map((c) => c.method), ['nowPlaying']);
    expect(find.text('inMovieTheaters'), findsOneWidget);
  });
}
