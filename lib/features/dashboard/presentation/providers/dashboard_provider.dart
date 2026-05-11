import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../wallets/presentation/providers/wallet_provider.dart';
import '../../../transactions/presentation/providers/category_provider.dart';
import '../../../transactions/presentation/providers/transaction_provider.dart';
import '../../../transactions/domain/category.dart';
import '../../../transactions/domain/transaction.dart';
import '../../../wallets/domain/wallet.dart';

class DashboardState {
  final double totalBalance;
  final double totalIncome;
  final double totalExpense;
  final List<Transaction> recentTransactions;
  final List<Transaction> allTransactions;
  final List<Wallet> wallets;
  final List<Category> categories;

  DashboardState({
    required this.totalBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.recentTransactions,
    required this.allTransactions,
    required this.wallets,
    required this.categories,
  });
}

final dashboardProvider = Provider<AsyncValue<DashboardState>>((ref) {
  final walletsState = ref.watch(walletsProvider);
  final transactionsState = ref.watch(transactionsProvider);
  final categoriesState = ref.watch(categoriesProvider);

  if (walletsState is AsyncLoading ||
      transactionsState is AsyncLoading ||
      categoriesState is AsyncLoading) {
    return const AsyncValue.loading();
  }

  if (walletsState is AsyncError) {
    return AsyncValue.error(walletsState.error!, walletsState.stackTrace!);
  }

  if (transactionsState is AsyncError) {
    return AsyncValue.error(
      transactionsState.error!,
      transactionsState.stackTrace!,
    );
  }

  if (categoriesState is AsyncError) {
    return AsyncValue.error(
      categoriesState.error!,
      categoriesState.stackTrace!,
    );
  }

  final wallets = walletsState.value ?? [];
  final transactions = transactionsState.value ?? [];
  final categories = categoriesState.value ?? [];

  double totalBalance = 0;
  for (var wallet in wallets) {
    totalBalance += wallet.balance;
  }

  double totalIncome = 0;
  double totalExpense = 0;
  final now = DateTime.now();

  for (var t in transactions) {
    // Only calculate for current month
    if (t.date.month == now.month && t.date.year == now.year) {
      if (t.type == TransactionType.income) totalIncome += t.amount;
      if (t.type == TransactionType.expense) totalExpense += t.amount;
    }
  }

  return AsyncValue.data(
    DashboardState(
      totalBalance: totalBalance,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      recentTransactions: transactions.take(5).toList(),
      allTransactions: transactions,
      wallets: wallets,
      categories: categories,
    ),
  );
});
