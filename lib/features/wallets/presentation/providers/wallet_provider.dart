import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/wallet.dart';
import '../../data/wallet_repository.dart';

final walletsProvider = AsyncNotifierProvider<WalletsNotifier, List<Wallet>>(
  () {
    return WalletsNotifier();
  },
);

class WalletsNotifier extends AsyncNotifier<List<Wallet>> {
  @override
  Future<List<Wallet>> build() async {
    return _loadWallets();
  }

  Future<List<Wallet>> _loadWallets() async {
    final repository = ref.read(walletRepositoryProvider);
    final wallets = await repository.getWallets();
    if (wallets.isEmpty) {
      final defaultWallets = [
        Wallet(id: const Uuid().v4(), name: 'Main Account', balance: 0),
        Wallet(id: const Uuid().v4(), name: 'Cash', balance: 0),
        Wallet(id: const Uuid().v4(), name: 'E-Wallet', balance: 0),
      ];
      for (var wallet in defaultWallets) {
        await repository.insertWallet(wallet);
      }
      return defaultWallets;
    }
    return wallets;
  }

  Future<void> addWallet(
    String name,
    double initialBalance, {
    String? currencySymbol,
    String? currencyCode,
  }) async {
    final repository = ref.read(walletRepositoryProvider);
    final wallet = Wallet(
      id: const Uuid().v4(),
      name: name,
      balance: initialBalance,
      currencySymbol: currencySymbol,
      currencyCode: currencyCode,
    );
    await repository.insertWallet(wallet);
    state = await AsyncValue.guard(() => _loadWallets());
  }

  Future<void> updateWalletBalance(
    String id,
    double amount,
    bool isExpense,
  ) async {
    final currentState = state.value;
    if (currentState != null) {
      final index = currentState.indexWhere((w) => w.id == id);
      if (index != -1) {
        final wallet = currentState[index];
        final newBalance = isExpense
            ? wallet.balance - amount
            : wallet.balance + amount;
        final updatedWallet = wallet.copyWith(balance: newBalance);
        final repository = ref.read(walletRepositoryProvider);
        await repository.updateWallet(updatedWallet);
        state = await AsyncValue.guard(() => _loadWallets());
      }
    }
  }

  Future<void> updateWalletName(String id, String newName) async {
    final currentState = state.value;
    if (currentState != null) {
      final index = currentState.indexWhere((w) => w.id == id);
      if (index != -1) {
        final wallet = currentState[index];
        final updatedWallet = wallet.copyWith(name: newName);
        final repository = ref.read(walletRepositoryProvider);
        await repository.updateWallet(updatedWallet);
        state = await AsyncValue.guard(() => _loadWallets());
      }
    }
  }

  Future<void> deleteWallet(String id) async {
    final repository = ref.read(walletRepositoryProvider);
    await repository.deleteWallet(id);
    state = await AsyncValue.guard(() => _loadWallets());
  }
}
