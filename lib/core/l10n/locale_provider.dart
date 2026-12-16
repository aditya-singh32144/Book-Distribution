import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kLocalePrefsKey = 'app_locale_code';

/// Supported app locales: Hindi (default) and English.
abstract final class AppLocales {
  static const Locale hindi = Locale('hi');
  static const Locale english = Locale('en');

  static const List<Locale> supported = [hindi, english];
}

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedCode = prefs?.getString(_kLocalePrefsKey);
    if (savedCode == AppLocales.english.languageCode) {
      return AppLocales.english;
    }
    return AppLocales.hindi;
  }

  Future<void> setLocale(Locale locale) async {
    if (state == locale) return;
    state = locale;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_kLocalePrefsKey, locale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

