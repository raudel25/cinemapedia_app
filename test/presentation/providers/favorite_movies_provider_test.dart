import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/fixtures.dart';

void main() {
  late FakeLocalRepository repository;
  late FavoriteMoviesNotifier notifier;

  setUp(() {
    repository = FakeLocalRepository();
    notifier = FavoriteMoviesNotifier(localRepository: repository);
  });

  test('loads the favorites in pages of 20', () async {
    for (final m in movies(1, 25)) {
      repository.favorites[m.id] = m;
    }

    await notifier.loadNextPage();
    expect(notifier.state, hasLength(20));

    await notifier.loadNextPage();
    expect(notifier.state.keys, List.generate(25, (i) => i + 1));
  });

  test('adds a movie and removes it the second time', () async {
    final dune = movie(1, title: 'Dune');

    await notifier.toggleFavorite(dune);
    expect(notifier.state, {1: dune});
    expect(repository.favorites, {1: dune});

    final before = notifier.state;
    await notifier.toggleFavorite(dune);
    expect(notifier.state, isEmpty);
    expect(repository.favorites, isEmpty);
    expect(before, {1: dune}, reason: 'the previous state is not mutated');
  });

  test('isFavoriteMovieProvider asks the local repository', () async {
    repository.favorites[1] = movie(1);
    final container = ProviderContainer(
        overrides: [localRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);

    expect(await container.read(isFavoriteMovieProvider(1).future), isTrue);
    expect(await container.read(isFavoriteMovieProvider(2).future), isFalse);
  });
}
