import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../data/models/wallet_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/debt_model.dart';
import '../../data/models/savings_goal_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('mahfazty.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Wallets Table
    await db.execute('''
      CREATE TABLE wallets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        balance REAL NOT NULL,
        initialBalance REAL NOT NULL,
        icon TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        isDefault INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // 2. Categories Table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        isDefault INTEGER NOT NULL
      )
    ''');

    // 3. Transactions Table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        walletId TEXT NOT NULL,
        toWalletId TEXT,
        categoryId TEXT,
        date TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // 4. Budgets Table
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        categoryId TEXT NOT NULL,
        amount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL
      )
    ''');

    // 5. Debts Table
    await db.execute('''
      CREATE TABLE debts (
        id TEXT PRIMARY KEY,
        personName TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        paidAmount REAL NOT NULL,
        dueDate TEXT,
        notes TEXT,
        isSettled INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // 6. Savings Goals Table
    await db.execute('''
      CREATE TABLE savings_goals (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        savedAmount REAL NOT NULL,
        targetDate TEXT,
        icon TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        isCompleted INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Seed Initial Default Data
    await _seedDefaults(db);
  }

  Future<void> _seedDefaults(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Default Wallets
    final defaultWallets = [
      {
        'id': 'w_cash',
        'name': 'النقود كاش',
        'balance': 0.0,
        'initialBalance': 0.0,
        'icon': 'cash',
        'colorValue': 0xFF10B981,
        'isDefault': 1,
        'createdAt': now,
      },
      {
        'id': 'w_bank',
        'name': 'الحساب البنكي',
        'balance': 0.0,
        'initialBalance': 0.0,
        'icon': 'bank',
        'colorValue': 0xFF3B82F6,
        'isDefault': 0,
        'createdAt': now,
      },
      {
        'id': 'w_card',
        'name': 'بطاقة الائتمان',
        'balance': 0.0,
        'initialBalance': 0.0,
        'icon': 'card',
        'colorValue': 0xFFF59E0B,
        'isDefault': 0,
        'createdAt': now,
      },
      {
        'id': 'w_digital',
        'name': 'المحفظة الإلكترونية',
        'balance': 0.0,
        'initialBalance': 0.0,
        'icon': 'digital_wallet',
        'colorValue': 0xFF8B5CF6,
        'isDefault': 0,
        'createdAt': now,
      },
    ];

    for (final wallet in defaultWallets) {
      await db.insert('wallets', wallet);
    }

    // Default Expense Categories
    final defaultExpenseCategories = [
      {'id': 'c_food', 'name': 'طعام ومشروبات', 'type': 'expense', 'icon': 'food', 'colorValue': 0xFFF97316, 'isDefault': 1},
      {'id': 'c_shopping', 'name': 'تسوق ومشتريات', 'type': 'expense', 'icon': 'shopping', 'colorValue': 0xFFEC4899, 'isDefault': 1},
      {'id': 'c_transport', 'name': 'مواصلات ووقود', 'type': 'expense', 'icon': 'transport', 'colorValue': 0xFF06B6D4, 'isDefault': 1},
      {'id': 'c_bills', 'name': 'فواتير والتزامات', 'type': 'expense', 'icon': 'bills', 'colorValue': 0xFFEF4444, 'isDefault': 1},
      {'id': 'c_home', 'name': 'المنزل ومستلزماته', 'type': 'expense', 'icon': 'home', 'colorValue': 0xFF84CC16, 'isDefault': 1},
      {'id': 'c_health', 'name': 'صحة وأدوية', 'type': 'expense', 'icon': 'health', 'colorValue': 0xFF14B8A6, 'isDefault': 1},
      {'id': 'c_education', 'name': 'تعليم ودورات', 'type': 'expense', 'icon': 'education', 'colorValue': 0xFF6366F1, 'isDefault': 1},
      {'id': 'c_entertainment', 'name': 'ترفيه ونزهات', 'type': 'expense', 'icon': 'entertainment', 'colorValue': 0xFFA855F7, 'isDefault': 1},
    ];

    // Default Income Categories
    final defaultIncomeCategories = [
      {'id': 'c_salary', 'name': 'الراتب الشهري', 'type': 'income', 'icon': 'salary', 'colorValue': 0xFF10B981, 'isDefault': 1},
      {'id': 'c_freelance', 'name': 'عمل حر ومشاريع', 'type': 'income', 'icon': 'freelance', 'colorValue': 0xFF3B82F6, 'isDefault': 1},
      {'id': 'c_investment', 'name': 'أرباح واستثمار', 'type': 'income', 'icon': 'investment', 'colorValue': 0xFFF59E0B, 'isDefault': 1},
      {'id': 'c_rental', 'name': 'عائد إيجار', 'type': 'income', 'icon': 'rental', 'colorValue': 0xFF0D9488, 'isDefault': 1},
      {'id': 'c_award', 'name': 'مكافآت وهدايا', 'type': 'income', 'icon': 'award', 'colorValue': 0xFFEAB308, 'isDefault': 1},
      {'id': 'c_other_income', 'name': 'دخل آخر', 'type': 'income', 'icon': 'other_income', 'colorValue': 0xFF64748B, 'isDefault': 1},
    ];

    for (final cat in [...defaultExpenseCategories, ...defaultIncomeCategories]) {
      await db.insert('categories', cat);
    }
  }

  // --- Wallets CRUD ---
  Future<List<WalletModel>> getWallets() async {
    final db = await database;
    final res = await db.query('wallets', orderBy: 'isDefault DESC, createdAt ASC');
    return res.map((m) => WalletModel.fromMap(m)).toList();
  }

  Future<int> insertWallet(WalletModel wallet) async {
    final db = await database;
    return await db.insert('wallets', wallet.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateWallet(WalletModel wallet) async {
    final db = await database;
    return await db.update('wallets', wallet.toMap(), where: 'id = ?', whereArgs: [wallet.id]);
  }

  Future<int> deleteWallet(String id) async {
    final db = await database;
    return await db.delete('wallets', where: 'id = ?', whereArgs: [id]);
  }

  // --- Categories CRUD ---
  Future<List<CategoryModel>> getCategories({String? type}) async {
    final db = await database;
    final res = type != null
        ? await db.query('categories', where: 'type = ?', whereArgs: [type], orderBy: 'name ASC')
        : await db.query('categories', orderBy: 'name ASC');
    return res.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<int> insertCategory(CategoryModel category) async {
    final db = await database;
    return await db.insert('categories', category.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;
    return await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }

  Future<int> deleteCategory(String id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // --- Transactions CRUD ---
  Future<List<TransactionModel>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? walletId,
    String? categoryId,
    String? type,
  }) async {
    final db = await database;
    List<String> conditions = [];
    List<dynamic> args = [];

    if (startDate != null) {
      conditions.add('date >= ?');
      args.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      conditions.add('date <= ?');
      args.add(endDate.toIso8601String());
    }
    if (walletId != null) {
      conditions.add('(walletId = ? OR toWalletId = ?)');
      args.addAll([walletId, walletId]);
    }
    if (categoryId != null) {
      conditions.add('categoryId = ?');
      args.add(categoryId);
    }
    if (type != null) {
      conditions.add('type = ?');
      args.add(type);
    }

    final whereClause = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final res = await db.query(
      'transactions',
      where: whereClause,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'date DESC, createdAt DESC',
    );
    return res.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<int> insertTransaction(TransactionModel tx) async {
    final db = await database;
    return await db.transaction((txn) async {
      final id = await txn.insert('transactions', tx.toMap());

      // Update wallet balance
      if (tx.type == 'income') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'expense') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'transfer' && tx.toWalletId != null) {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.toWalletId],
        );
      }

      return id;
    });
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions', where: 'id = ?', whereArgs: [tx.id]);

      // Revert wallet balance
      if (tx.type == 'income') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'expense') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'transfer' && tx.toWalletId != null) {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.toWalletId],
        );
      }
    });
  }

  // --- Budgets CRUD ---
  Future<List<BudgetModel>> getBudgets(int month, int year) async {
    final db = await database;
    final res = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    return res.map((m) => BudgetModel.fromMap(m)).toList();
  }

  Future<int> insertOrUpdateBudget(BudgetModel budget) async {
    final db = await database;
    return await db.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteBudget(String id) async {
    final db = await database;
    return await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // --- Debts CRUD ---
  Future<List<DebtModel>> getDebts() async {
    final db = await database;
    final res = await db.query('debts', orderBy: 'isSettled ASC, createdAt DESC');
    return res.map((m) => DebtModel.fromMap(m)).toList();
  }

  Future<int> insertDebt(DebtModel debt) async {
    final db = await database;
    return await db.insert('debts', debt.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateDebt(DebtModel debt) async {
    final db = await database;
    return await db.update('debts', debt.toMap(), where: 'id = ?', whereArgs: [debt.id]);
  }

  Future<int> deleteDebt(String id) async {
    final db = await database;
    return await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }

  // --- Savings Goals CRUD ---
  Future<List<SavingsGoalModel>> getSavingsGoals() async {
    final db = await database;
    final res = await db.query('savings_goals', orderBy: 'isCompleted ASC, createdAt DESC');
    return res.map((m) => SavingsGoalModel.fromMap(m)).toList();
  }

  Future<int> insertSavingsGoal(SavingsGoalModel goal) async {
    final db = await database;
    return await db.insert('savings_goals', goal.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateSavingsGoal(SavingsGoalModel goal) async {
    final db = await database;
    return await db.update('savings_goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<int> deleteSavingsGoal(String id) async {
    final db = await database;
    return await db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }

  // --- Backup & Restore (JSON / Export) ---
  Future<String> exportBackupJson() async {
    final db = await database;
    final wallets = await db.query('wallets');
    final categories = await db.query('categories');
    final transactions = await db.query('transactions');
    final budgets = await db.query('budgets');
    final debts = await db.query('debts');
    final goals = await db.query('savings_goals');

    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'wallets': wallets,
      'categories': categories,
      'transactions': transactions,
      'budgets': budgets,
      'debts': debts,
      'savings_goals': goals,
    };

    return jsonEncode(data);
  }

  Future<bool> restoreBackupJson(String jsonString) async {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      final db = await database;

      await db.transaction((txn) async {
        await txn.delete('wallets');
        await txn.delete('categories');
        await txn.delete('transactions');
        await txn.delete('budgets');
        await txn.delete('debts');
        await txn.delete('savings_goals');

        if (data['wallets'] != null) {
          for (final w in data['wallets']) {
            await txn.insert('wallets', w);
          }
        }
        if (data['categories'] != null) {
          for (final c in data['categories']) {
            await txn.insert('categories', c);
          }
        }
        if (data['transactions'] != null) {
          for (final t in data['transactions']) {
            await txn.insert('transactions', t);
          }
        }
        if (data['budgets'] != null) {
          for (final b in data['budgets']) {
            await txn.insert('budgets', b);
          }
        }
        if (data['debts'] != null) {
          for (final d in data['debts']) {
            await txn.insert('debts', d);
          }
        }
        if (data['savings_goals'] != null) {
          for (final g in data['savings_goals']) {
            await txn.insert('savings_goals', g);
          }
        }
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  // Reset All Data
  Future<void> resetAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('budgets');
      await txn.delete('debts');
      await txn.delete('savings_goals');
      await txn.delete('wallets');
      await txn.delete('categories');
    });
    await _seedDefaults(db);
  }
}

