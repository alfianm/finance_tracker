import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_tracker/features/settings/data/app_settings_repository.dart';
import 'app_translations.dart';

/// Supported locales
const supportedLocales = [
  Locale('en'),
  Locale('id'),
];

const Map<String, String> localeLabels = {
  'en': 'English',
  'id': 'Bahasa Indonesia',
};

const Map<String, String> localeFlags = {
  'en': '🇬🇧',
  'id': '🇮🇩',
};

/// Provider for the current locale
final localeProvider = AsyncNotifierProvider<LocaleNotifier, Locale>(() {
  return LocaleNotifier();
});

class LocaleNotifier extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    final repository = ref.read(appSettingsRepositoryProvider);
    return repository.getLocale();
  }

  Future<void> setLocale(Locale locale) async {
    final repository = ref.read(appSettingsRepositoryProvider);
    await repository.setLocale(locale);
    state = AsyncData(locale);
  }
}

/// Extension on BuildContext for easy translation access
extension AppLocalizations on BuildContext {
  String tr(String key) {
    // We need the ProviderContainer. Since we're in a BuildContext,
    // we use ProviderScope.containerOf.
    try {
      final container = ProviderScope.containerOf(this);
      final locale = container.read(localeProvider).value ?? const Locale('id');
      final langCode = locale.languageCode;
      final map = translations[langCode] ?? translations['id']!;
      return map[key] ?? key;
    } catch (_) {
      // Fallback to Indonesian
      return translations['id']?[key] ?? key;
    }
  }
}
