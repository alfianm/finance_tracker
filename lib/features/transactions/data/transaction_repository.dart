import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;
import '../../../core/database/database_helper.dart';
import '../domain/transaction.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(DatabaseHelper.instance);
});

class TransactionRepository {
  final DatabaseHelper _dbHelper;

  TransactionRepository(this._dbHelper);

  Future<Database> get _db async => await _dbHelper.database;

  Future<void> insertTransaction(Transaction transaction) async {
    final db = await _db;
    final json = transaction.toJson();
    json['type'] = transaction.type.name; // enum to string
    json['date'] = transaction.date.toIso8601String(); // datetime to string
    await db.insert(
      'transactions',
      json,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Transaction>> getTransactions() async {
    final db = await _db;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) {
      final map = Map<String, dynamic>.from(maps[i]);
      // The fromJson generated code should handle parsing the string enum if setup correctly,
      // but to be safe we can let json_serializable do it if we use standard format.
      // json_serializable defaults to string for enums in newer versions.
      return Transaction.fromJson(map);
    });
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final db = await _db;
    final json = transaction.toJson();
    json['type'] = transaction.type.name;
    json['date'] = transaction.date.toIso8601String();
    await db.update(
      'transactions',
      json,
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await _db;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
