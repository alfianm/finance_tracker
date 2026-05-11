import 'package:intl/intl.dart';

import '../../transactions/domain/category.dart';
import '../../transactions/domain/transaction.dart';
import '../../wallets/domain/wallet.dart';
import 'csv_file_saver.dart';

class ReportExportService {
  static Future<String> exportTransactionsCsv({
    required List<Transaction> transactions,
    required List<Category> categories,
    required List<Wallet> wallets,
  }) async {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'finance_report_$timestamp.csv';
    final csv = _buildCsv(transactions, categories, wallets);

    return saveCsvFile(fileName: fileName, contents: csv);
  }

  static String _buildCsv(
    List<Transaction> transactions,
    List<Category> categories,
    List<Wallet> wallets,
  ) {
    final categoryById = {
      for (final category in categories) category.id: category,
    };
    final walletById = {for (final wallet in wallets) wallet.id: wallet};
    final sortedTransactions = [...transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    final buffer = StringBuffer();

    buffer.writeln(
      _csvRow([
        'Date',
        'Time',
        'Type',
        'Amount',
        'Wallet',
        'Category',
        'Target Wallet',
        'Notes',
      ]),
    );

    for (final transaction in sortedTransactions) {
      final wallet = walletById[transaction.walletId];
      final targetWallet = walletById[transaction.targetWalletId];
      final category = categoryById[transaction.categoryId];

      buffer.writeln(
        _csvRow([
          DateFormat('yyyy-MM-dd').format(transaction.date),
          DateFormat('HH:mm:ss').format(transaction.date),
          transaction.type.name,
          transaction.amount.toStringAsFixed(0),
          wallet?.name ?? 'Unknown',
          category?.name ?? '',
          targetWallet?.name ?? '',
          transaction.notes ?? '',
        ]),
      );
    }

    return buffer.toString();
  }

  static String _csvRow(List<String> values) {
    return values.map(_csvValue).join(',');
  }

  static String _csvValue(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
