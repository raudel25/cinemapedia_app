import 'package:cinemapedia_app/config/language/app_language.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => globalLanguage.locale;

  Future<void> updateLocale(Locale locale) async {
    state = locale;
    globalLanguage.locale = locale;
    await globalLanguage.save();
  }
}
