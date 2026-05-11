import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_tracker/features/settings/data/app_settings_repository.dart';

void main() {
  test('theme mode storage values map to ThemeMode', () {
    expect(themeModeFromStorage('light'), ThemeMode.light);
    expect(themeModeFromStorage('dark'), ThemeMode.dark);
    expect(themeModeFromStorage('system'), ThemeMode.system);
    expect(themeModeFromStorage(null), ThemeMode.system);
  });

  test('theme mode converts to stable storage values', () {
    expect(themeModeToStorage(ThemeMode.light), 'light');
    expect(themeModeToStorage(ThemeMode.dark), 'dark');
    expect(themeModeToStorage(ThemeMode.system), 'system');
  });
}
