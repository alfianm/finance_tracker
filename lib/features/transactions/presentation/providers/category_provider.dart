import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/category_repository.dart';
import '../../domain/category.dart';

final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<Category>>(() {
      return CategoriesNotifier();
    });

class CategoriesNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
    return _loadCategories();
  }

  Future<List<Category>> _loadCategories() async {
    final repository = ref.read(categoryRepositoryProvider);
    final categories = await repository.getCategories();
    if (categories.isNotEmpty) return categories;

    final defaultCategories = _defaultCategories();
    for (final category in defaultCategories) {
      await repository.insertCategory(category);
    }
    return defaultCategories;
  }

  Future<void> addCategory({
    required String name,
    required CategoryType type,
    required String iconCode,
    required int colorValue,
    double? budgetLimit,
  }) async {
    final repository = ref.read(categoryRepositoryProvider);
    final category = Category(
      id: const Uuid().v4(),
      name: name.trim(),
      type: type,
      budgetLimit: type == CategoryType.expense ? budgetLimit : null,
      iconCode: iconCode,
      colorValue: colorValue,
    );
    await repository.insertCategory(category);
    state = await AsyncValue.guard(() => _loadCategories());
  }

  Future<void> updateCategory(Category category) async {
    final repository = ref.read(categoryRepositoryProvider);
    await repository.updateCategory(
      category.copyWith(name: category.name.trim()),
    );
    state = await AsyncValue.guard(() => _loadCategories());
  }

  Future<void> deleteCategory(String id) async {
    final repository = ref.read(categoryRepositoryProvider);
    await repository.deleteCategory(id);
    state = await AsyncValue.guard(() => _loadCategories());
  }

  List<Category> _defaultCategories() {
    return [
      Category(
        id: const Uuid().v4(),
        name: 'Makanan',
        type: CategoryType.expense,
        iconCode: 'food',
        colorValue: 0xFFFF7043,
      ),
      Category(
        id: const Uuid().v4(),
        name: 'Transport',
        type: CategoryType.expense,
        iconCode: 'transport',
        colorValue: 0xFF1E88E5,
      ),
      Category(
        id: const Uuid().v4(),
        name: 'Belanja',
        type: CategoryType.expense,
        iconCode: 'shopping',
        colorValue: 0xFFD81B60,
      ),
      Category(
        id: const Uuid().v4(),
        name: 'Tagihan',
        type: CategoryType.expense,
        iconCode: 'bills',
        colorValue: 0xFF546E7A,
      ),
      Category(
        id: const Uuid().v4(),
        name: 'Hiburan',
        type: CategoryType.expense,
        iconCode: 'entertainment',
        colorValue: 0xFF5E35B1,
      ),
      Category(
        id: const Uuid().v4(),
        name: 'Gaji',
        type: CategoryType.income,
        iconCode: 'salary',
        colorValue: 0xFF43A047,
      ),
      Category(
        id: const Uuid().v4(),
        name: 'Freelance',
        type: CategoryType.income,
        iconCode: 'business',
        colorValue: 0xFF00ACC1,
      ),
      Category(
        id: const Uuid().v4(),
        name: 'Investasi',
        type: CategoryType.income,
        iconCode: 'investment',
        colorValue: 0xFFFFB300,
      ),
    ];
  }
}
