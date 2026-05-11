import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../transactions/presentation/providers/transaction_provider.dart';
import '../../../transactions/domain/transaction.dart';

import 'package:finance_tracker/features/budget/presentation/providers/budget_provider.dart';

class Insight {
  final String title;
  final String description;
  final String type; // 'warning', 'info', 'positive'

  Insight({required this.title, required this.description, required this.type});
}

final insightsProvider = Provider<List<Insight>>((ref) {
  final transactionsState = ref.watch(transactionsProvider);
  final totalBudget = ref.watch(totalBudgetStatusProvider);

  if (transactionsState.isLoading) {
    return [];
  }

  final transactions = transactionsState.value ?? [];
  
  if (transactions.isEmpty) return [];

  List<Insight> insights = [];
  final now = DateTime.now();

  // 1. Spending Prediction
  // Calculate average daily spending for current month
  final currentMonthExpenses = transactions.where((t) => 
    t.type == TransactionType.expense && 
    t.date.year == now.year && 
    t.date.month == now.month
  ).toList();

  final totalCurrentMonthExpense = currentMonthExpenses.fold<double>(0, (sum, t) => sum + t.amount);
  
  if (totalBudget != null && totalBudget.limit > 0) {
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = now.day;
    final dailyAverage = totalCurrentMonthExpense / daysPassed;
    
    final projectedTotal = totalCurrentMonthExpense + (dailyAverage * (daysInMonth - daysPassed));
    
    if (totalBudget.isExceeded) {
      insights.add(Insight(
        title: 'Budget Exceeded!',
        description: 'You have already exceeded your total budget of ${NumberFormat.compactCurrency(locale: 'id_ID', symbol: 'Rp').format(totalBudget.limit)} this month.',
        type: 'warning',
      ));
    } else if (projectedTotal > totalBudget.limit) {
      final daysLeftBeforeDepleted = ((totalBudget.limit - totalCurrentMonthExpense) / dailyAverage).floor();
      if (daysLeftBeforeDepleted > 0 && daysLeftBeforeDepleted < (daysInMonth - daysPassed)) {
        insights.add(Insight(
          title: 'Budget Warning',
          description: 'Based on your current spending pattern, you will run out of budget in $daysLeftBeforeDepleted days.',
          type: 'warning',
        ));
      }
    } else {
      insights.add(Insight(
        title: 'On Track',
        description: 'Great job! Your spending is well within your budget for this month.',
        type: 'positive',
      ));
    }
  }
  
  // 2. Week's Top Category
  final oneWeekAgo = now.subtract(const Duration(days: 7));
  final lastWeekExpenses = transactions.where((t) => 
    t.type == TransactionType.expense && 
    t.date.isAfter(oneWeekAgo)
  ).toList();

  if (lastWeekExpenses.isNotEmpty) {
    final Map<String, double> categoryTotals = {};
    for (var t in lastWeekExpenses) {
      final catId = t.categoryId ?? 'Uncategorized';
      categoryTotals[catId] = (categoryTotals[catId] ?? 0) + t.amount;
    }
    
    String topCategoryId = '';
    double maxAmount = 0;
    
    categoryTotals.forEach((cat, amount) {
      if (amount > maxAmount) {
        maxAmount = amount;
        topCategoryId = cat;
      }
    });

    if (maxAmount > 0) {
      insights.add(Insight(
        title: 'Weekly Spending Highlight',
        description: 'You spent the most on $topCategoryId over the last 7 days (${NumberFormat.compactCurrency(locale: 'id_ID', symbol: 'Rp').format(maxAmount)}).',
        type: 'info',
      ));
    }
  }

  // 3. Month vs Month Comparison
  final lastMonth = DateTime(now.year, now.month - 1, now.day);
  final lastMonthExpenses = transactions.where((t) => 
    t.type == TransactionType.expense && 
    t.date.year == lastMonth.year && 
    t.date.month == lastMonth.month
  ).toList();

  final totalLastMonthExpense = lastMonthExpenses.fold<double>(0, (sum, t) => sum + t.amount);
  
  if (totalLastMonthExpense > 0 && totalCurrentMonthExpense > 0) {
    // Only compare up to the same day of the month for fairness, or full month?
    // Let's do a simple comparison
    if (totalCurrentMonthExpense > totalLastMonthExpense * 1.2) {
      insights.add(Insight(
        title: 'Spending Increased',
        description: 'Your expenses are significantly higher this month compared to last month.',
        type: 'warning',
      ));
    } else if (totalCurrentMonthExpense < totalLastMonthExpense * 0.8) {
      insights.add(Insight(
        title: 'Savings Alert',
        description: 'You are spending much less this month compared to last month. Keep it up!',
        type: 'positive',
      ));
    }
  }

  return insights;
});
