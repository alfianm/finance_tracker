import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../domain/recurring_transaction.dart';

final recurringTransactionRepositoryProvider = Provider<RecurringTransactionRepository>((ref) {
  return RecurringTransactionRepository(DatabaseHelper.instance);
});

class RecurringTransactionRepository {
  final DatabaseHelper _dbHelper;

  RecurringTransactionRepository(this._dbHelper);

  Future<Database> get _db async => await _dbHelper.database;

  Future<void> insertRecurringTransaction(RecurringTransaction recurring) async {
    final db = await _db;
    await db.insert(
      'recurring_transactions',
      recurring.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    final db = await _db;
    final List<Map<String, dynamic>> maps = await db.query('recurring_transactions');
    return List.generate(maps.length, (i) {
      return RecurringTransaction.fromJson(maps[i]);
    });
  }

  Future<void> updateRecurringTransaction(RecurringTransaction recurring) async {
    final db = await _db;
    await db.update(
      'recurring_transactions',
      recurring.toJson(),
      where: 'id = ?',
      whereArgs: [recurring.id],
    );
  }

  Future<void> deleteRecurringTransaction(String id) async {
    final db = await _db;
    await db.delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }
}
