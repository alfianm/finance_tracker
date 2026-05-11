import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../domain/debt.dart';

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  return DebtRepository(DatabaseHelper.instance);
});

class DebtRepository {
  final DatabaseHelper _dbHelper;

  DebtRepository(this._dbHelper);

  Future<Database> get _db async => await _dbHelper.database;

  Future<void> insertDebt(Debt debt) async {
    final db = await _db;
    await db.insert('debts', debt.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Debt>> getDebts() async {
    final db = await _db;
    final List<Map<String, dynamic>> maps = await db.query('debts', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Debt.fromJson(maps[i]));
  }

  Future<void> updateDebt(Debt debt) async {
    final db = await _db;
    await db.update('debts', debt.toJson(), where: 'id = ?', whereArgs: [debt.id]);
  }

  Future<void> deleteDebt(String id) async {
    final db = await _db;
    await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }
}
