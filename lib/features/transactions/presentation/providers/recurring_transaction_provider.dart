import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/transaction.dart';
import '../../domain/recurring_transaction.dart';
import '../../data/recurring_transaction_repository.dart';
import 'transaction_provider.dart';

final recurringTransactionsProvider =
    AsyncNotifierProvider<RecurringTransactionsNotifier, List<RecurringTransaction>>(() {
  return RecurringTransactionsNotifier();
});

class RecurringTransactionsNotifier extends AsyncNotifier<List<RecurringTransaction>> {
  @override
  Future<List<RecurringTransaction>> build() async {
    final recurringList = await _loadRecurringTransactions();
    // After loading, check if any are due
    await processDueTransactions(recurringList);
    return _loadRecurringTransactions();
  }

  Future<List<RecurringTransaction>> _loadRecurringTransactions() async {
    final repository = ref.read(recurringTransactionRepositoryProvider);
    return await repository.getRecurringTransactions();
  }

  Future<void> addRecurringTransaction({
    required RecurringFrequency frequency,
    required double amount,
    required String walletId,
    required String typeName,
    String? categoryId,
    String? notes,
    required DateTime startDate,
  }) async {
    final repository = ref.read(recurringTransactionRepositoryProvider);
    
    final recurring = RecurringTransaction(
      id: const Uuid().v4(),
      type: _typeFromName(typeName),
      amount: amount,
      walletId: walletId,
      categoryId: categoryId,
      notes: notes,
      frequency: frequency,
      startDate: startDate,
      nextExecutionDate: startDate, // First execution is on startDate
      isActive: true,
    );

    await repository.insertRecurringTransaction(recurring);
    state = await AsyncValue.guard(() => build());
  }

  Future<void> processDueTransactions(List<RecurringTransaction> recurringList) async {
    final now = DateTime.now();
    final repository = ref.read(recurringTransactionRepositoryProvider);
    final transactionsNotifier = ref.read(transactionsProvider.notifier);

    for (var recurring in recurringList) {
      if (!recurring.isActive) continue;

      var currentNextDate = recurring.nextExecutionDate;
      var updatedRecurring = recurring;

      // Process all occurrences between nextExecutionDate and now
      while (currentNextDate.isBefore(now) || isSameDay(currentNextDate, now)) {
        // Execute the transaction
        await transactionsNotifier.addTransaction(
          type: recurring.type,
          amount: recurring.amount,
          walletId: recurring.walletId,
          categoryId: recurring.categoryId,
          targetWalletId: recurring.targetWalletId,
          notes: '[Recurring] ${recurring.notes ?? ""}',
        );

        // Calculate next execution date
        currentNextDate = _calculateNextDate(currentNextDate, recurring.frequency);
        updatedRecurring = updatedRecurring.copyWith(nextExecutionDate: currentNextDate);
      }

      if (updatedRecurring.nextExecutionDate != recurring.nextExecutionDate) {
        await repository.updateRecurringTransaction(updatedRecurring);
      }
    }
  }

  DateTime _calculateNextDate(DateTime current, RecurringFrequency frequency) {
    switch (frequency) {
      case RecurringFrequency.daily:
        return current.add(const Duration(days: 1));
      case RecurringFrequency.weekly:
        return current.add(const Duration(days: 7));
      case RecurringFrequency.monthly:
        // Simple monthly: add 1 month
        return DateTime(current.year, current.month + 1, current.day);
      case RecurringFrequency.yearly:
        return DateTime(current.year + 1, current.month, current.day);
      default:
        return current.add(const Duration(days: 30));
    }
  }

  bool isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  TransactionType _typeFromName(String name) {
    // Helper to match TransactionType
    return TransactionType.values.firstWhere((e) => e.name == name, orElse: () => TransactionType.expense);
  }

  Future<void> deleteRecurring(String id) async {
    final repository = ref.read(recurringTransactionRepositoryProvider);
    await repository.deleteRecurringTransaction(id);
    state = await AsyncValue.guard(() => _loadRecurringTransactions());
  }
}
