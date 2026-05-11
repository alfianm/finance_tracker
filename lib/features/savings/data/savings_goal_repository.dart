import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/savings_goal.dart';

final savingsGoalRepositoryProvider = Provider<SavingsGoalRepository>((ref) {
  return SavingsGoalRepository(DatabaseHelper.instance);
});

class SavingsGoalRepository {
  final DatabaseHelper _dbHelper;

  SavingsGoalRepository(this._dbHelper);

  Future<Database> get _db async => await _dbHelper.database;

  Future<void> insertGoal(SavingsGoal goal) async {
    final db = await _db;
    await db.insert(
      'savings_goals',
      goal.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SavingsGoal>> getGoals() async {
    final db = await _db;
    final maps = await db.query(
      'savings_goals',
      orderBy:
          'targetDate IS NULL ASC, targetDate ASC, name COLLATE NOCASE ASC',
    );
    return maps.map((map) => SavingsGoal.fromJson(map)).toList();
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    final db = await _db;
    await db.update(
      'savings_goals',
      goal.toJson(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<void> deleteGoal(String id) async {
    final db = await _db;
    await db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }
}
