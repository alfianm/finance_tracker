import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/pin_credential.dart';

final securityRepositoryProvider = Provider<SecurityRepository>((ref) {
  return SecurityRepository(DatabaseHelper.instance);
});

class SecurityRepository {
  static const _tableName = 'security_settings';
  static const _pinHashKey = 'pin_hash';
  static const _pinSaltKey = 'pin_salt';
  static const _pinUpdatedAtKey = 'pin_updated_at';

  final DatabaseHelper _dbHelper;

  SecurityRepository(this._dbHelper);

  Future<Database> get _db async => _dbHelper.database;

  Future<bool> hasPin() async {
    final hash = await _getValue(_pinHashKey);
    final salt = await _getValue(_pinSaltKey);
    return hash != null && salt != null;
  }

  Future<void> savePin(String pin) async {
    final credential = PinCredential.create(pin);
    final db = await _db;

    await db.transaction((txn) async {
      await _upsert(txn, _pinSaltKey, credential.salt);
      await _upsert(txn, _pinHashKey, credential.hash);
      await _upsert(txn, _pinUpdatedAtKey, DateTime.now().toIso8601String());
    });
  }

  Future<bool> verifyPin(String pin) async {
    if (!PinCredential.isValidPin(pin)) return false;

    final hash = await _getValue(_pinHashKey);
    final salt = await _getValue(_pinSaltKey);
    if (hash == null || salt == null) return false;

    return PinCredential(salt: salt, hash: hash).matches(pin);
  }

  Future<void> clearPin() async {
    final db = await _db;
    await db.delete(
      _tableName,
      where: 'key IN (?, ?, ?)',
      whereArgs: [_pinHashKey, _pinSaltKey, _pinUpdatedAtKey],
    );
  }

  Future<String?> _getValue(String key) async {
    final db = await _db;
    final rows = await db.query(
      _tableName,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> _upsert(Transaction txn, String key, String value) async {
    await txn.insert(_tableName, {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
