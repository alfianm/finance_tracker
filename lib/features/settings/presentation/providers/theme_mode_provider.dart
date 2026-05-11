import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_settings_repository.dart';

final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
  () {
    return ThemeModeNotifier();
  },
);

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final repository = ref.read(appSettingsRepositoryProvider);
    return repository.getThemeMode();
  }

  Future<void> setMode(ThemeMode mode) async {
    final repository = ref.read(appSettingsRepositoryProvider);
    await repository.setThemeMode(mode);
    state = AsyncData(mode);
  }

  Future<void> toggleLightDark() async {
    final currentMode = state.value ?? ThemeMode.system;
    final nextMode = currentMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setMode(nextMode);
  }
}
