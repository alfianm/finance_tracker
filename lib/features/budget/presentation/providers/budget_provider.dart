import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_tracker/features/transactions/presentation/providers/category_provider.dart';
import 'package:finance_tracker/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finance_tracker/features/transactions/domain/transaction.dart';
import 'package:finance_tracker/features/transactions/domain/category.dart';
import 'package:finance_tracker/features/budget/domain/budget_status.dart';

final budgetStatusProvider = Provider<List<BudgetStatus>>((ref) {
  final categoriesState = ref.watch(categoriesProvider);
  final transactionsState = ref.watch(transactionsProvider);

  if (categoriesState.isLoading || transactionsState.isLoading) {
    return [];
  }

  final categories = categoriesState.value ?? [];
  final transactions = transactionsState.value ?? [];

  // Get only expense categories that have a budget limit
  final budgetCategories = categories.where((c) => c.type == CategoryType.expense && (c.budgetLimit ?? 0) > 0).toList();

  final now = DateTime.now();
  
  List<BudgetStatus> statusList = [];

  for (var category in budgetCategories) {
    // Calculate spent for current month
    final spent = transactions
        .where((t) => t.type == TransactionType.expense && t.categoryId == category.id && t.date.year == now.year && t.date.month == now.month)
        .fold<double>(0, (sum, t) => sum + t.amount);

    statusList.add(BudgetStatus(category: category, spent: spent));
  }

  // Sort by percentage spent descending
  statusList.sort((a, b) => b.percentage.compareTo(a.percentage));

  return statusList;
});

final totalBudgetStatusProvider = Provider<BudgetStatus?>((ref) {
  final budgetStatuses = ref.watch(budgetStatusProvider);
  if (budgetStatuses.isEmpty) return null;

  final totalLimit = budgetStatuses.fold<double>(0, (sum, bs) => sum + bs.limit);
  final totalSpent = budgetStatuses.fold<double>(0, (sum, bs) => sum + bs.spent);

  return BudgetStatus(
    category: Category(id: 'total', name: 'Total Budget', type: CategoryType.expense, budgetLimit: totalLimit),
    spent: totalSpent,
  );
});
