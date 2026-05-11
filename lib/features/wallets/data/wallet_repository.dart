import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../domain/wallet.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepository(DatabaseHelper.instance);
});

class WalletRepository {
  final DatabaseHelper _dbHelper;

  WalletRepository(this._dbHelper);

  Future<Database> get _db async => await _dbHelper.database;

  Future<void> insertWallet(Wallet wallet) async {
    final db = await _db;
    await db.insert(
      'wallets',
      wallet.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Wallet>> getWallets() async {
    final db = await _db;
    final List<Map<String, dynamic>> maps = await db.query('wallets');
    return List.generate(maps.length, (i) => Wallet.fromJson(maps[i]));
  }

  Future<void> updateWallet(Wallet wallet) async {
    final db = await _db;
    await db.update(
      'wallets',
      wallet.toJson(),
      where: 'id = ?',
      whereArgs: [wallet.id],
    );
  }

  Future<void> deleteWallet(String id) async {
    final db = await _db;
    await db.delete('wallets', where: 'id = ?', whereArgs: [id]);
  }
}
