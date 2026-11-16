import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart' as p;
import '../models/loan.dart';
import '../models/transaction.dart';
import '../models/wishlist_goal.dart';
import '../models/quick_preset.dart';
import '../../core/utils/date_utils.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  AppDatabase._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'untiyal_v5.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA journal_mode = WAL;');
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (db, version) async {
        await _createTables(db);
        await _seedInitialData(db);
      },
      onOpen: (db) async {
        // Ensure tables exist
        await _createTables(db);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS loans (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        person TEXT NOT NULL,
        totalAmount REAL NOT NULL,
        paidAmount REAL NOT NULL DEFAULT 0,
        frequency TEXT NOT NULL,
        customIntervalDays INTEGER,
        nextPayDate TEXT NOT NULL,
        startDate TEXT NOT NULL,
        installmentAmount REAL,
        reminderEnabled INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL DEFAULT 'active',
        notes TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS loan_payments (
        id TEXT PRIMARY KEY,
        loanId TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (loanId) REFERENCES loans (id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        categoryName TEXT NOT NULL,
        categoryIcon TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        notes TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        isDefault INTEGER NOT NULL DEFAULT 0
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS quick_presets (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        icon TEXT NOT NULL,
        categoryId TEXT,
        categoryName TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS wishlist_goals (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        icon TEXT,
        notes TEXT,
        isPurchased INTEGER NOT NULL DEFAULT 0,
        purchasedDate TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');
  }

  Future<void> _seedInitialData(Database db) async {
    final today = AppDateUtils.getTodayDateString();

    // Default categories
    final defaultCategories = [
      {'id': 'cat_wage', 'type': 'income', 'name': 'Wages / Salary', 'icon': 'briefcase', 'isDefault': 1},
      {'id': 'cat_sales', 'type': 'income', 'name': 'Business / Sales', 'icon': 'shopping-bag', 'isDefault': 1},
      {'id': 'cat_food', 'type': 'expense', 'name': 'Food & Dining', 'icon': 'coffee', 'isDefault': 1},
      {'id': 'cat_grocery', 'type': 'expense', 'name': 'Groceries', 'icon': 'shopping-cart', 'isDefault': 1},
      {'id': 'cat_rent', 'type': 'expense', 'name': 'Rent & Housing', 'icon': 'home', 'isDefault': 1},
      {'id': 'cat_transit', 'type': 'expense', 'name': 'Transport', 'icon': 'truck', 'isDefault': 1},
      {'id': 'cat_bills', 'type': 'expense', 'name': 'Bills & Utilities', 'icon': 'file-text', 'isDefault': 1},
    ];

    for (final c in defaultCategories) {
      await db.insert('categories', c, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    // Default Quick Presets
    final defaultPresets = [
      {'id': 'qp_tea', 'type': 'expense', 'title': 'Chai / Tea', 'amount': 15.0, 'icon': 'coffee'},
      {'id': 'qp_lunch', 'type': 'expense', 'title': 'Lunch / Meals', 'amount': 120.0, 'icon': 'smile'},
      {'id': 'qp_daily_wage', 'type': 'income', 'title': 'Daily Wages', 'amount': 800.0, 'icon': 'arrow-up-right'},
      {'id': 'qp_fuel', 'type': 'expense', 'title': 'Petrol / Fuel', 'amount': 200.0, 'icon': 'truck'},
    ];

    for (final p in defaultPresets) {
      await db.insert('quick_presets', p, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    // Mark as seeded
    await db.insert('app_settings', {'key': 'has_seeded', 'value': 'true'}, conflictAlgorithm: ConflictAlgorithm.replace);
    await db.insert('app_settings', {'key': 'language', 'value': 'en'}, conflictAlgorithm: ConflictAlgorithm.ignore);
    await db.insert('app_settings', {'key': 'theme_mode', 'value': 'dark'}, conflictAlgorithm: ConflictAlgorithm.ignore);
    await db.insert('app_settings', {'key': 'monthly_fixed_expense_target', 'value': '15000'}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  // --- Transactions ---
  Future<List<Transaction>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'date DESC');
    return maps.map(Transaction.fromMap).toList();
  }

  Future<void> insertTransaction(Transaction tx) async {
    final db = await database;
    await db.insert('transactions', tx.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // --- Loans & Payments ---
  Future<List<Loan>> getAllLoans() async {
    final db = await database;
    final loanMaps = await db.query('loans', orderBy: 'nextPayDate ASC');
    final paymentsMaps = await db.query('loan_payments', orderBy: 'date DESC');

    final paymentsByLoan = <String, List<LoanPaymentRecord>>{};
    for (final pm in paymentsMaps) {
      final p = LoanPaymentRecord.fromMap(pm);
      paymentsByLoan.putIfAbsent(p.loanId, () => []).add(p);
    }

    return loanMaps.map((map) {
      final loanId = map['id'] as String;
      return Loan.fromMap(map, payments: paymentsByLoan[loanId] ?? []);
    }).toList();
  }

  Future<void> insertLoan(Loan loan) async {
    final db = await database;
    await db.insert('loans', loan.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateLoan(Loan loan) async {
    final db = await database;
    await db.update('loans', loan.toMap(), where: 'id = ?', whereArgs: [loan.id]);
  }

  Future<void> deleteLoan(String id) async {
    final db = await database;
    await db.delete('loans', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> recordPayment(String loanId, double amount, String date, String? note) async {
    final db = await database;
    await db.transaction((txn) async {
      // 1. Insert payment record
      final paymentId = 'pay_${DateTime.now().millisecondsSinceEpoch}';
      await txn.insert('loan_payments', {
        'id': paymentId,
        'loanId': loanId,
        'amount': amount,
        'date': date,
        'note': note,
      });

      // 2. Fetch loan to update paidAmount and advance nextPayDate
      final loans = await txn.query('loans', where: 'id = ?', whereArgs: [loanId]);
      if (loans.isNotEmpty) {
        final current = Loan.fromMap(loans.first);
        final newPaid = current.paidAmount + amount;
        final nextDate = AppDateUtils.computeNextPayDate(
          current.nextPayDate,
          current.frequency,
          customIntervalDays: current.customIntervalDays ?? 30,
        );
        final isSettled = newPaid >= current.totalAmount;

        await txn.update(
          'loans',
          {
            'paidAmount': newPaid,
            'nextPayDate': isSettled ? current.nextPayDate : nextDate,
            'status': isSettled ? 'settled' : 'active',
          },
          where: 'id = ?',
          whereArgs: [loanId],
        );
      }
    });
  }

  // --- Wishlist Goals ---
  Future<List<WishlistGoal>> getAllWishlistGoals() async {
    final db = await database;
    final maps = await db.query('wishlist_goals', orderBy: 'isPurchased ASC');
    return maps.map(WishlistGoal.fromMap).toList();
  }

  Future<void> insertWishlistGoal(WishlistGoal goal) async {
    final db = await database;
    await db.insert('wishlist_goals', goal.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateWishlistGoal(WishlistGoal goal) async {
    final db = await database;
    await db.update('wishlist_goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<void> deleteWishlistGoal(String id) async {
    final db = await database;
    await db.delete('wishlist_goals', where: 'id = ?', whereArgs: [id]);
  }

  // --- Quick Presets ---
  Future<List<QuickLogPreset>> getAllQuickPresets() async {
    final db = await database;
    final maps = await db.query('quick_presets');
    return maps.map(QuickLogPreset.fromMap).toList();
  }

  // --- Settings ---
  Future<String?> getSetting(String key) async {
    final db = await database;
    final maps = await db.query('app_settings', where: 'key = ?', whereArgs: [key]);
    if (maps.isNotEmpty) {
      return maps.first['value'] as String?;
    }
    return null;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('app_settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Closes database connection cleanly (crucial before file restore)
  Future<void> closeDatabase() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
