import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      // Use web implementation
      databaseFactory = databaseFactoryFfiWeb;
      return await databaseFactory.openDatabase(
        filePath,
        options: OpenDatabaseOptions(
          version: 7,
          onCreate: _createDB,
          onUpgrade: _upgradeDB,
        ),
      );
    } else {
      // Use ffi for Windows/Linux, standard for iOS/Android/Mac
      if (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }

      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);

      return await openDatabase(
        path,
        version: 7,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE wallets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        balance REAL NOT NULL,
        iconCode TEXT,
        colorValue INTEGER,
        currencySymbol TEXT,
        currencyCode TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        budgetLimit REAL,
        iconCode TEXT,
        colorValue INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        walletId TEXT NOT NULL,
        categoryId TEXT,
        targetWalletId TEXT,
        notes TEXT
      )
    ''');

    await _createSavingsGoalsTable(db);
    await _createSecuritySettingsTable(db);
    await _createAppSettingsTable(db);
    await _createRecurringTransactionsTable(db);
    await _createDebtsTable(db);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSavingsGoalsTable(db);
    }
    if (oldVersion < 3) {
      await _createSecuritySettingsTable(db);
    }
    if (oldVersion < 4) {
      await _createAppSettingsTable(db);
    }
    if (oldVersion < 5) {
      await _createRecurringTransactionsTable(db);
    }
    if (oldVersion < 6) {
      await _createDebtsTable(db);
    }
    if (oldVersion < 7) {
      await db.execute('ALTER TABLE wallets ADD COLUMN currencySymbol TEXT');
      await db.execute('ALTER TABLE wallets ADD COLUMN currencyCode TEXT');
    }
  }

  Future _createSavingsGoalsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS savings_goals (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        savedAmount REAL NOT NULL,
        targetDate TEXT,
        iconCode TEXT,
        colorValue INTEGER
      )
    ''');
  }

  Future _createSecuritySettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS security_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future _createAppSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future _createRecurringTransactionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS recurring_transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        walletId TEXT NOT NULL,
        categoryId TEXT,
        targetWalletId TEXT,
        notes TEXT,
        frequency TEXT NOT NULL,
        startDate TEXT NOT NULL,
        nextExecutionDate TEXT NOT NULL,
        isActive INTEGER NOT NULL
      )
    ''');
  }

  Future _createDebtsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS debts (
        id TEXT PRIMARY KEY,
        personName TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        dueDate TEXT,
        notes TEXT,
        isPaid INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
