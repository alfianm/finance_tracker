import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/transaction.dart';
import '../../data/transaction_repository.dart';
import '../../../wallets/presentation/providers/wallet_provider.dart';

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<Transaction>>(() {
      return TransactionsNotifier();
    });

class TransactionsNotifier extends AsyncNotifier<List<Transaction>> {
  @override
  Future<List<Transaction>> build() async {
    return _loadTransactions();
  }

  Future<List<Transaction>> _loadTransactions() async {
    final repository = ref.read(transactionRepositoryProvider);
    return await repository.getTransactions();
  }

  Future<void> addTransaction({
    required TransactionType type,
    required double amount,
    required String walletId,
    String? categoryId,
    String? targetWalletId,
    String? notes,
  }) async {
    final repository = ref.read(transactionRepositoryProvider);
    final transaction = Transaction(
      id: const Uuid().v4(),
      type: type,
      amount: amount,
      date: DateTime.now(),
      walletId: walletId,
      categoryId: categoryId,
      targetWalletId: targetWalletId,
      notes: notes,
    );
    await repository.insertTransaction(transaction);

    // Update Wallet Balances
    if (type == TransactionType.transfer && targetWalletId != null) {
      await ref
          .read(walletsProvider.notifier)
          .updateWalletBalance(walletId, amount, true); // Expense from source
      await ref
          .read(walletsProvider.notifier)
          .updateWalletBalance(
            targetWalletId,
            amount,
            false,
          ); // Income to target
    } else {
      await ref
          .read(walletsProvider.notifier)
          .updateWalletBalance(
            walletId,
            amount,
            type == TransactionType.expense,
          );
    }

    state = await AsyncValue.guard(() => _loadTransactions());
  }

  Future<void> deleteTransaction(String id) async {
    final repository = ref.read(transactionRepositoryProvider);
    final transactions = state.value ?? [];
    final transaction = transactions.firstWhere((t) => t.id == id);

    // Revert Wallet Balance
    if (transaction.type == TransactionType.transfer && transaction.targetWalletId != null) {
      await ref
          .read(walletsProvider.notifier)
          .updateWalletBalance(transaction.walletId, transaction.amount, false); // Add back to source
      await ref
          .read(walletsProvider.notifier)
          .updateWalletBalance(transaction.targetWalletId!, transaction.amount, true); // Subtract from target
    } else {
      await ref
          .read(walletsProvider.notifier)
          .updateWalletBalance(
            transaction.walletId,
            transaction.amount,
            transaction.type == TransactionType.income, // If it was income, subtract it. If expense, add it back.
          );
    }

    await repository.deleteTransaction(id);
    state = await AsyncValue.guard(() => _loadTransactions());
  }
}
