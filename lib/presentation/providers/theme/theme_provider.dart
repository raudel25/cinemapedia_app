import 'package:cinemapedia_app/config/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeProvider =
    NotifierProvider<ThemeNotifier, AppTheme>(ThemeNotifier.new);

class ThemeNotifier extends Notifier<AppTheme> {
  @override
  AppTheme build() => globalTheme;

  Future<void> updateIsDarkMode(bool isDarkMode) async {
    state = state.copyWith(isDarkMode: isDarkMode);
    globalTheme.isDarkMode = isDarkMode;
    await globalTheme.save();
  }
}
