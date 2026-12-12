import 'package:cinemapedia_app/presentation/screens/screens.dart';
import 'package:cinemapedia_app/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';

class LayoutScreen extends StatelessWidget {
  static const name = 'layout-screen';

  final int page;
  final Object? param;

  const LayoutScreen({super.key, required this.page, required this.param});

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      CategoriesScreen(categoryName: param as String?),
      const FavoritesScreen(),
    ];

    return Scaffold(
      body: screens[page],
      bottomNavigationBar: CustomBottomNavigationBar(index: page),
    );
  }
}
