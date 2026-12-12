import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/fixtures.dart';

void main() {
  late FakeLocalRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeLocalRepository();
    container = ProviderContainer(
        overrides: [localRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
  });

  test('loads the favorites in pages of 20, and stops at the last one',
      () async {
    for (final m in movies(1, 25)) {
      repository.favorites[m.id] = m;
    }
    container.listen(favoriteMoviesProvider, (_, __) {});
    final notifier = container.read(favoriteMoviesProvider.notifier);

    expect(await container.read(favoriteMoviesProvider.future), hasLength(20));

    await notifier.loadNextPage();
    expect(container.read(favoriteMoviesProvider).requireValue.keys,
        List.generate(25, (i) => i + 1));

    // the second page was the last one: no more pages are requested
    repository.favorites[99] = movie(99);
    await notifier.loadNextPage();
    expect(container.read(favoriteMoviesProvider).requireValue, hasLength(25));
  });

  test('adds a movie and removes it the second time', () async {
    final dune = movie(1, title: 'Dune');
    container.listen(favoriteMoviesProvider, (_, __) {});
    final notifier = container.read(favoriteMoviesProvider.notifier);
    await container.read(favoriteMoviesProvider.future);

    await notifier.toggleFavorite(dune);
    expect(await container.read(favoriteMoviesProvider.future), {1: dune});
    expect(await container.read(isFavoriteMovieProvider(1).future), isTrue);

    await notifier.toggleFavorite(dune);
    expect(await container.read(favoriteMoviesProvider.future), isEmpty);
    expect(await container.read(isFavoriteMovieProvider(1).future), isFalse);
    expect(repository.favorites, isEmpty);
  });
}
