import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/database/database_helper.dart';
import 'package:intl/intl.dart';

class ExportService {
  static Future<void> exportToCSV() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final transactions = await db.query('transactions', orderBy: 'date DESC');
      
      if (transactions.isEmpty) throw Exception('No transactions to export');

      String csvData = 'ID,Date,Type,Amount,Wallet,Category,Notes\n';
      
      for (var t in transactions) {
        csvData += '${t['id']},${t['date']},${t['type']},${t['amount']},${t['walletId']},${t['categoryId']},${t['notes']}\n';
      }

      if (kIsWeb) {
        await Share.share(csvData, subject: 'Finance Transactions CSV');
      } else {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
        await file.writeAsString(csvData);
        await Share.shareXFiles([XFile(file.path)], text: 'Finance Transactions CSV');
      }
    } catch (e) {
      debugPrint('CSV Export failed: $e');
      rethrow;
    }
  }

  static Future<void> exportToExcel() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final transactions = await db.query('transactions', orderBy: 'date DESC');
      
      if (transactions.isEmpty) throw Exception('No transactions to export');

      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Transactions'];
      excel.delete('Sheet1');

      // Headers
      List<String> headers = ['Date', 'Type', 'Amount', 'Wallet', 'Category', 'Notes'];
      sheetObject.appendRow(headers.map((e) => TextCellValue(e)).toList());

      for (var t in transactions) {
        sheetObject.appendRow([
          TextCellValue(t['date'].toString()),
          TextCellValue(t['type'].toString()),
          DoubleCellValue(double.tryParse(t['amount'].toString()) ?? 0.0),
          TextCellValue(t['walletId'].toString()),
          TextCellValue(t['categoryId']?.toString() ?? '-'),
          TextCellValue(t['notes']?.toString() ?? '-'),
        ]);
      }

      var fileBytes = excel.save();
      if (fileBytes == null) throw Exception('Failed to generate Excel file');

      if (kIsWeb) {
        // For web, we might need a different approach to download bytes
        // But for now let's try share if supported
        await Share.share('Excel Export is currently optimized for Mobile. Please use mobile app for full file support.', subject: 'Excel Export');
      } else {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/transactions_${DateTime.now().millisecondsSinceEpoch}.xlsx');
        await file.writeAsBytes(fileBytes);
        await Share.shareXFiles([XFile(file.path)], text: 'Finance Transactions Excel');
      }
    } catch (e) {
      debugPrint('Excel Export failed: $e');
      rethrow;
    }
  }
}
