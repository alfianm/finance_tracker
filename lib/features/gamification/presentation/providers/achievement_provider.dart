import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_tracker/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finance_tracker/features/savings/presentation/providers/savings_goal_provider.dart';
import 'package:finance_tracker/features/budget/presentation/providers/budget_provider.dart';
import 'package:finance_tracker/features/gamification/domain/achievement.dart';

final achievementsProvider = Provider<List<Achievement>>((ref) {
  final transactions = ref.watch(transactionsProvider).value ?? [];
  final savingsGoals = ref.watch(savingsGoalsProvider).value ?? [];
  final budgetStatuses = ref.watch(budgetStatusProvider);

  return [
    // 1. Transaction Pro: Log 50 transactions
    Achievement(
      id: 'transaction_pro',
      nameKey: 'achievement_trans_pro_name',
      descriptionKey: 'achievement_trans_pro_desc',
      icon: Icons.receipt_long,
      color: Colors.blue,
      type: AchievementType.transactionPro,
      isUnlocked: transactions.length >= 50,
      progress: (transactions.length / 50).clamp(0.0, 1.0),
    ),

    // 2. Saver: Reach first savings goal
    Achievement(
      id: 'saver',
      nameKey: 'achievement_saver_name',
      descriptionKey: 'achievement_saver_desc',
      icon: Icons.savings,
      color: Colors.amber,
      type: AchievementType.saver,
      isUnlocked: savingsGoals.any((goal) => goal.isCompleted),
      progress: savingsGoals.isEmpty 
          ? 0.0 
          : (savingsGoals.map((e) => e.progress).reduce((a, b) => a > b ? a : b)).clamp(0.0, 1.0),
    ),

    // 3. Budget Master: All budgets are under control
    Achievement(
      id: 'budget_master',
      nameKey: 'achievement_budget_master_name',
      descriptionKey: 'achievement_budget_master_desc',
      icon: Icons.verified,
      color: Colors.green,
      type: AchievementType.budgetMaster,
      isUnlocked: budgetStatuses.isNotEmpty && budgetStatuses.every((s) => !s.isExceeded),
      progress: budgetStatuses.isEmpty 
          ? 0.0 
          : (budgetStatuses.where((s) => !s.isExceeded).length / budgetStatuses.length),
    ),

    // 4. Early Bird: Log a transaction before 8 AM
    Achievement(
      id: 'early_bird',
      nameKey: 'achievement_early_bird_name',
      descriptionKey: 'achievement_early_bird_desc',
      icon: Icons.wb_sunny,
      color: Colors.orange,
      type: AchievementType.earlyBird,
      isUnlocked: transactions.any((t) => t.date.hour < 8),
      progress: transactions.any((t) => t.date.hour < 8) ? 1.0 : 0.0,
    ),

    // 5. Frugal: Spent less than 50% of total budget
    Achievement(
      id: 'frugal',
      nameKey: 'achievement_frugal_name',
      descriptionKey: 'achievement_frugal_desc',
      icon: Icons.eco,
      color: Colors.teal,
      type: AchievementType.frugal,
      isUnlocked: budgetStatuses.isNotEmpty && 
          budgetStatuses.fold<double>(0, (sum, s) => sum + s.spent) < 
          (budgetStatuses.fold<double>(0, (sum, s) => sum + s.limit) * 0.5),
      progress: budgetStatuses.isEmpty ? 0.0 : 0.5, // Simplified progress
    ),
  ];
});
