import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/debt.dart';
import '../../domain/transaction.dart';
import '../../data/debt_repository.dart';
import 'transaction_provider.dart';

final debtsProvider = AsyncNotifierProvider<DebtsNotifier, List<Debt>>(() {
  return DebtsNotifier();
});

class DebtsNotifier extends AsyncNotifier<List<Debt>> {
  @override
  Future<List<Debt>> build() async {
    return _loadDebts();
  }

  Future<List<Debt>> _loadDebts() async {
    final repository = ref.read(debtRepositoryProvider);
    return await repository.getDebts();
  }

  Future<void> addDebt({
    required String personName,
    required double amount,
    required DebtType type,
    DateTime? dueDate,
    String? notes,
    String? walletId, // If provided, affects balance
  }) async {
    final repository = ref.read(debtRepositoryProvider);
    final debt = Debt(
      id: const Uuid().v4(),
      personName: personName,
      amount: amount,
      type: type,
      dueDate: dueDate,
      notes: notes,
      createdAt: DateTime.now(),
    );

    await repository.insertDebt(debt);

    if (walletId != null) {
      // Affect balance
      // debt (kita hutang): income (uang masuk)
      // loan (orang hutang): expense (uang keluar)
      final isExpense = type == DebtType.loan;
      await ref.read(transactionsProvider.notifier).addTransaction(
            type: isExpense ? TransactionType.expense : TransactionType.income,
            amount: amount,
            walletId: walletId,
            notes: '[${type.name.toUpperCase()}] $personName: ${notes ?? ""}',
          );
    }

    state = await AsyncValue.guard(() => _loadDebts());
  }

  Future<void> markAsPaid(String id, String walletId) async {
    final repository = ref.read(debtRepositoryProvider);
    final debts = state.value ?? [];
    final debt = debts.firstWhere((d) => d.id == id);

    if (debt.isPaid) return;

    final updatedDebt = debt.copyWith(isPaid: true);
    await repository.updateDebt(updatedDebt);

    // Record payment transaction
    // debt (kita bayar): expense
    // loan (kita terima bayaran): income
    final isExpense = debt.type == DebtType.debt;
    await ref.read(transactionsProvider.notifier).addTransaction(
          type: isExpense ? TransactionType.expense : TransactionType.income,
          amount: debt.amount,
          walletId: walletId,
          notes: '[PAID ${debt.type.name.toUpperCase()}] ${debt.personName}: ${debt.notes ?? ""}',
        );

    state = await AsyncValue.guard(() => _loadDebts());
  }

  Future<void> deleteDebt(String id) async {
    final repository = ref.read(debtRepositoryProvider);
    await repository.deleteDebt(id);
    state = await AsyncValue.guard(() => _loadDebts());
  }
}
