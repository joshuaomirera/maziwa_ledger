import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import 'package:maziwa_ledger/models/app_settings.dart';
import 'package:maziwa_ledger/models/transaction.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'maziwa_ledger.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  static Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        method TEXT,
        reference TEXT,
        quantity REAL,
        notes TEXT,
        balanceAfter REAL NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings(
        id INTEGER PRIMARY KEY,
        milkPricePerLitre REAL NOT NULL,
        creditLimit REAL NOT NULL,
        lowBalanceThreshold REAL NOT NULL,
        creditWarningThreshold REAL NOT NULL,
        lastSync TEXT
      )
    ''');

    // Insert default settings
    await db.insert('app_settings', AppSettings(
      milkPricePerLitre: 70.0,
      creditLimit: 1000.0,
      lowBalanceThreshold: 500.0,
      creditWarningThreshold: 200.0,
    ).toMap());
  }

  // Transaction operations
  static Future<List<Transaction>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'timestamp DESC');
    return maps.map((map) => Transaction.fromMap(map)).toList();
  }

  static Future<void> addTransaction(Transaction transaction) async {
    final db = await database;
    await db.insert('transactions', transaction.toMap());
  }

  static Future<void> updateTransaction(Transaction transaction) async {
    final db = await database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  static Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> recalculateBalances() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'timestamp ASC, id ASC');

    double runningBalance = 0.0;
    for (final map in maps) {
      runningBalance += map['amount'] as double;
      await db.update(
        'transactions',
        {'balanceAfter': runningBalance},
        where: 'id = ?',
        whereArgs: [map['id']],
      );
    }
  }

  // Settings operations
  static Future<AppSettings?> getSettings() async {
    final db = await database;
    final maps = await db.query('app_settings', where: 'id = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return AppSettings.fromMap(maps.first);
    }
    return null;
  }

  static Future<void> updateSettings(AppSettings settings) async {
    final db = await database;
    await db.update(
      'app_settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [settings.id],
    );
  }

  // Balance calculation
  static Future<double> calculateCurrentBalance() async {
    final transactions = await getAllTransactions();
    double balance = 0.0;
    for (final transaction in transactions.reversed) {
      balance += transaction.amount;
    }
    return balance;
  }
}