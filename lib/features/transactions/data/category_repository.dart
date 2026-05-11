import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../domain/category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(DatabaseHelper.instance);
});

class CategoryRepository {
  final DatabaseHelper _dbHelper;

  CategoryRepository(this._dbHelper);

  Future<Database> get _db async => await _dbHelper.database;

  Future<void> insertCategory(Category category) async {
    final db = await _db;
    final json = category.toJson();
    json['type'] = category.type.name; // ensure enum saves as string
    await db.insert(
      'categories',
      json,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Category>> getCategories() async {
    final db = await _db;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      orderBy: 'type ASC, name COLLATE NOCASE ASC',
    );
    return List.generate(maps.length, (i) {
      final map = Map<String, dynamic>.from(maps[i]);
      map['type'] = map['type'] == 'income' ? 'income' : 'expense';
      return Category.fromJson(map);
    });
  }

  Future<void> updateCategory(Category category) async {
    final db = await _db;
    final json = category.toJson();
    json['type'] = category.type.name;
    await db.update(
      'categories',
      json,
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await _db;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
