import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart' as p;
import '../models/loan.dart';
import '../models/living_need.dart';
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
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA journal_mode = WAL;');
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (db, version) async {
        await _createTables(db);
        await seedInitialData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createTables(db);
        if (oldVersion < 2) {
          try {
            await db.execute('ALTER TABLE loans ADD COLUMN paidBeforeApp REAL NOT NULL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute('ALTER TABLE loans ADD COLUMN isInterestOnly INTEGER NOT NULL DEFAULT 0');
          } catch (_) {}
          try {
            await db.execute("ALTER TABLE loan_payments ADD COLUMN paymentType TEXT NOT NULL DEFAULT 'principal'");
          } catch (_) {}
        }
      },
      onOpen: (db) async {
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
        paidBeforeApp REAL NOT NULL DEFAULT 0,
        isInterestOnly INTEGER NOT NULL DEFAULT 0,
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
        paymentType TEXT NOT NULL DEFAULT 'principal',
        FOREIGN KEY (loanId) REFERENCES loans (id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS living_needs (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        cycleDays INTEGER NOT NULL DEFAULT 30,
        lastPaidDate TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        categoryId TEXT,
        categoryName TEXT,
        categoryIcon TEXT,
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

  Future<void> seedInitialData(Database db) async {
    // 1. Categories
    final defaultCategories = [
      {'id': 'cat-inc-salary', 'type': 'income', 'name': 'Salary / Wages', 'icon': 'briefcase', 'isDefault': 1},
      {'id': 'cat-inc-freelance', 'type': 'income', 'name': 'Side Gigs & Freelance', 'icon': 'trending-up', 'isDefault': 1},
      {'id': 'cat-inc-shop', 'type': 'income', 'name': 'Shop / Daily Income', 'icon': 'shopping-bag', 'isDefault': 1},
      {'id': 'cat-inc-loan', 'type': 'income', 'name': 'Loan Received Back', 'icon': 'credit-card', 'isDefault': 1},
      {'id': 'cat-inc-other', 'type': 'income', 'name': 'Other Income', 'icon': 'plus-circle', 'isDefault': 1},
      {'id': 'cat-exp-food', 'type': 'expense', 'name': 'Food & Groceries', 'icon': 'shopping-cart', 'isDefault': 1},
      {'id': 'cat-exp-rent', 'type': 'expense', 'name': 'Rent & Living Space', 'icon': 'home', 'isDefault': 1},
      {'id': 'cat-exp-family', 'type': 'expense', 'name': 'Family Support', 'icon': 'users', 'isDefault': 1},
      {'id': 'cat-exp-travel', 'type': 'expense', 'name': 'Transport & Commute', 'icon': 'compass', 'isDefault': 1},
      {'id': 'cat-exp-bills', 'type': 'expense', 'name': 'Bills & Utilities', 'icon': 'zap', 'isDefault': 1},
      {'id': 'cat-exp-health', 'type': 'expense', 'name': 'Health & Medical', 'icon': 'activity', 'isDefault': 1},
      {'id': 'cat-exp-loan', 'type': 'expense', 'name': 'Loan Repaid (Debt)', 'icon': 'credit-card', 'isDefault': 1},
      {'id': 'cat-exp-other', 'type': 'expense', 'name': 'Personal Spending', 'icon': 'user', 'isDefault': 1},
    ];

    for (final c in defaultCategories) {
      await db.insert('categories', c, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // 2. Presets
    final defaultPresets = [
      {
        'id': 'preset-chai',
        'type': 'expense',
        'title': 'Tea & Coffee',
        'amount': 20.0,
        'icon': 'coffee',
        'categoryId': 'cat-exp-food',
        'categoryName': 'Food & Groceries',
      },
      {
        'id': 'preset-meal',
        'type': 'expense',
        'title': 'Daily Meal',
        'amount': 120.0,
        'icon': 'shopping-cart',
        'categoryId': 'cat-exp-food',
        'categoryName': 'Food & Groceries',
      },
      {
        'id': 'preset-fuel',
        'type': 'expense',
        'title': 'Travel / Fuel',
        'amount': 200.0,
        'icon': 'compass',
        'categoryId': 'cat-exp-travel',
        'categoryName': 'Transport & Commute',
      },
      {
        'id': 'preset-wages',
        'type': 'income',
        'title': 'Daily Wages',
        'amount': 600.0,
        'icon': 'briefcase',
        'categoryId': 'cat-inc-salary',
        'categoryName': 'Salary / Wages',
      },
    ];

    for (final p in defaultPresets) {
      await db.insert('quick_presets', p, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // 3. Settings (Clean slate — no demo transactions, loans, or wishlist items)
    await db.insert('app_settings', {'key': 'has_seeded', 'value': 'true'}, conflictAlgorithm: ConflictAlgorithm.replace);
    await db.insert('app_settings', {'key': 'language', 'value': 'ta'}, conflictAlgorithm: ConflictAlgorithm.replace);
    await db.insert('app_settings', {'key': 'theme_mode', 'value': 'dark'}, conflictAlgorithm: ConflictAlgorithm.replace);
    await db.insert('app_settings', {'key': 'monthly_fixed_expense_target', 'value': '0'}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- Reset All Data ---
  Future<void> resetAllData() async {
    final db = await database;
    await db.delete('loan_payments');
    await db.delete('loans');
    await db.delete('transactions');
    await db.delete('categories');
    await db.delete('quick_presets');
    await db.delete('wishlist_goals');
    await db.delete('living_needs');
    await db.delete('app_settings');
    await seedInitialData(db);
  }

  // --- Transactions ---
  Future<List<Transaction>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'date DESC, id DESC');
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

  Future<void> recordPayment(
    String loanId,
    double amount,
    String date,
    String? note, {
    bool isPrincipalPayment = true,
  }) async {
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
        'paymentType': isPrincipalPayment ? 'principal' : 'interest',
      });

      // 2. Fetch loan to update paidAmount (only for principal payments) and advance nextPayDate
      final loans = await txn.query('loans', where: 'id = ?', whereArgs: [loanId]);
      if (loans.isNotEmpty) {
        final current = Loan.fromMap(loans.first);
        final newPaid = isPrincipalPayment ? (current.paidAmount + amount) : current.paidAmount;
        final nextDate = AppDateUtils.computeNextPayDate(
          current.nextPayDate,
          current.frequency,
          customIntervalDays: current.customIntervalDays ?? 30,
        );
        final isSettled = isPrincipalPayment && newPaid >= current.totalAmount;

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

  // --- Living Needs (Cyclic Essentials) ---
  Future<List<LivingNeedItem>> getAllLivingNeeds() async {
    final db = await database;
    final maps = await db.query('living_needs', orderBy: 'title ASC');
    return maps.map(LivingNeedItem.fromMap).toList();
  }

  Future<void> insertLivingNeed(LivingNeedItem item) async {
    final db = await database;
    await db.insert('living_needs', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateLivingNeed(LivingNeedItem item) async {
    final db = await database;
    await db.update('living_needs', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> deleteLivingNeed(String id) async {
    final db = await database;
    await db.delete('living_needs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Categories ---
  Future<List<CategoryItem>> getAllCategories() async {
    final db = await database;
    final maps = await db.query('categories');
    return maps.map(CategoryItem.fromMap).toList();
  }

  Future<List<CategoryItem>> getCategories(String type) async {
    final db = await database;
    final maps = await db.query('categories', where: 'type = ?', whereArgs: [type]);
    return maps.map(CategoryItem.fromMap).toList();
  }

  Future<void> insertCategory(CategoryItem cat) async {
    final db = await database;
    await db.insert('categories', cat.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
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

  Future<void> insertQuickPreset(QuickLogPreset preset) async {
    final db = await database;
    await db.insert('quick_presets', preset.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteQuickPreset(String id) async {
    final db = await database;
    await db.delete('quick_presets', where: 'id = ?', whereArgs: [id]);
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
