import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/database/database_helper.dart';

class BackupService {
  static Future<void> exportBackup() async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      // Get all data from all tables
      final wallets = await db.query('wallets');
      final categories = await db.query('categories');
      final transactions = await db.query('transactions');
      final budgets = await db.query('budgets');
      final savings = await db.query('savings_goals');

      final backupData = {
        'version': 1,
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'wallets': wallets,
          'categories': categories,
          'transactions': transactions,
          'budgets': budgets,
          'savings': savings,
        }
      };

      final jsonString = jsonEncode(backupData);

      if (kIsWeb) {
        // For web, we can use a simpler approach or share_plus if supported
        // But usually we use a download approach
        // For now, let's use share_plus which works for text on web too
        await Share.share(jsonString, subject: 'Finance Tracker Backup');
      } else {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/finance_backup_${DateTime.now().millisecondsSinceEpoch}.json');
        await file.writeAsString(jsonString);
        
        await Share.shareXFiles([XFile(file.path)], text: 'Finance Tracker Backup');
      }
    } catch (e) {
      debugPrint('Export failed: $e');
      rethrow;
    }
  }

  static Future<bool> importBackup() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null) {
        String jsonString;
        if (kIsWeb) {
          jsonString = utf8.decode(result.files.single.bytes!);
        } else {
          final file = File(result.files.single.path!);
          jsonString = await file.readAsString();
        }

        final backupData = jsonDecode(jsonString) as Map<String, dynamic>;
        
        if (backupData['version'] != 1) {
          throw Exception('Invalid backup version');
        }

        final data = backupData['data'] as Map<String, dynamic>;
        final db = await DatabaseHelper.instance.database;

        await db.transaction((txn) async {
          // Warning: This replaces current data
          // Clear current tables
          await txn.delete('transactions');
          await txn.delete('wallets');
          await txn.delete('categories');
          await txn.delete('budgets');
          await txn.delete('savings_goals');

          // Insert wallets
          for (var item in (data['wallets'] as List)) {
            await txn.insert('wallets', item as Map<String, dynamic>);
          }
          // Insert categories
          for (var item in (data['categories'] as List)) {
            await txn.insert('categories', item as Map<String, dynamic>);
          }
          // Insert transactions
          for (var item in (data['transactions'] as List)) {
            await txn.insert('transactions', item as Map<String, dynamic>);
          }
          // Insert budgets
          if (data['budgets'] != null) {
            for (var item in (data['budgets'] as List)) {
              await txn.insert('budgets', item as Map<String, dynamic>);
            }
          }
          // Insert savings
          if (data['savings'] != null) {
            for (var item in (data['savings'] as List)) {
              await txn.insert('savings_goals', item as Map<String, dynamic>);
            }
          }
        });

        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Import failed: $e');
      rethrow;
    }
  }
}
