import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';

final appSettingsRepositoryProvider = Provider<AppSettingsRepository>((ref) {
  return AppSettingsRepository(DatabaseHelper.instance);
});

class AppSettingsRepository {
  static const _tableName = 'app_settings';
  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'locale';

  final DatabaseHelper _dbHelper;

  AppSettingsRepository(this._dbHelper);

  Future<Database> get _db async => _dbHelper.database;

  Future<ThemeMode> getThemeMode() async {
    final db = await _db;
    final rows = await db.query(
      _tableName,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_themeModeKey],
      limit: 1,
    );
    if (rows.isEmpty) return ThemeMode.system;

    return themeModeFromStorage(rows.first['value'] as String?);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final db = await _db;
    await db.insert(_tableName, {
      'key': _themeModeKey,
      'value': themeModeToStorage(mode),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Locale> getLocale() async {
    final db = await _db;
    final rows = await db.query(
      _tableName,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_localeKey],
      limit: 1,
    );
    if (rows.isEmpty) return const Locale('id'); // Default Indonesian

    final code = rows.first['value'] as String? ?? 'id';
    return Locale(code);
  }

  Future<void> setLocale(Locale locale) async {
    final db = await _db;
    await db.insert(_tableName, {
      'key': _localeKey,
      'value': locale.languageCode,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

ThemeMode themeModeFromStorage(String? value) {
  return switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

String themeModeToStorage(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };
}
