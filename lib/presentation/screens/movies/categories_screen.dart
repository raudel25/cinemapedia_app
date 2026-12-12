import 'package:cinemapedia_app/domain/entities/category.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/widgets/movies/movie_mazonry.dart';
import 'package:cinemapedia_app/presentation/widgets/shared/error_retry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  static const name = 'categories-screen';

  /// The category to show first, e.g. a genre tapped on a movie.
  final String? categoryName;

  const CategoriesScreen({super.key, required this.categoryName});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  int? selectedCategory;

  @override
  void didUpdateWidget(CategoriesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // another genre was tapped while this tab was open
    if (widget.categoryName != oldWidget.categoryName) selectedCategory = null;
  }

  @override
  Widget build(BuildContext context) {
    return ref.watch(categoryProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorRetry(
              error: error, onRetry: () => ref.invalidate(categoryProvider)),
          data: (categories) {
            if (categories.isEmpty) return const SizedBox();

            final selected = selectedCategory ??
                categories
                    .where((e) => e.name == widget.categoryName)
                    .firstOrNull
                    ?.id ??
                categories.first.id;

            return Column(
              children: [
                SizedBox(
                  height: 100,
                  child: _CategoriesSelector(
                    selectedCategory: selected,
                    onChanged: (id) => setState(() => selectedCategory = id),
                    categories: categories,
                  ),
                ),
                Expanded(child: _CategoryMovies(categoryId: selected)),
              ],
            );
          },
        );
  }
}

class _CategoryMovies extends ConsumerWidget {
  final int categoryId;

  const _CategoryMovies({required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = moviesProvider(MovieList.category(categoryId));
    final movies = ref.watch(provider);

    if (movies.hasValue) {
      return MovieMasonry(
          movies: movies.requireValue,
          loadNextPage: ref.read(provider.notifier).loadNextPage);
    }

    return movies.hasError
        ? ErrorRetry(
            error: movies.error, onRetry: () => ref.invalidate(provider))
        : const Center(child: CircularProgressIndicator());
  }
}

class _CategoriesSelector extends StatelessWidget {
  final List<Category> categories;
  final int selectedCategory;
  final Function(int index) onChanged;
  const _CategoriesSelector(
      {required this.categories,
      required this.onChanged,
      required this.selectedCategory});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          itemBuilder: (context, index) => GestureDetector(
                onTap: () => onChanged(categories[index].id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Chip(
                    label: Text(
                      categories[index].name,
                      style: TextStyle(
                        color: categories[index].id == selectedCategory
                            ? isDarkMode
                                ? Colors.black
                                : Colors.white
                            : null,
                        fontWeight: categories[index].id == selectedCategory
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    backgroundColor: categories[index].id == selectedCategory
                        ? colorScheme.primary
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              )),
    );
  }
}
