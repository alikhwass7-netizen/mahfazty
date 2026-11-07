import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/repositories/financial_repository.dart';
import '../../data/models/wallet_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/debt_model.dart';
import '../../data/models/savings_goal_model.dart';

class FinanceProvider with ChangeNotifier {
  final FinancialRepository _repository;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<WalletModel> _wallets = [];
  List<WalletModel> get wallets => _wallets;

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  List<BudgetModel> _budgets = [];
  List<BudgetModel> get budgets => _budgets;

  List<DebtModel> _debts = [];
  List<DebtModel> get debts => _debts;

  List<SavingsGoalModel> _savingsGoals = [];
  List<SavingsGoalModel> get savingsGoals => _savingsGoals;

  // Selected filters
  DateTime _selectedMonth = DateTime.now();
  DateTime get selectedMonth => _selectedMonth;

  String? _filterWalletId;
  String? get filterWalletId => _filterWalletId;

  String? _filterCategoryId;
  String? get filterCategoryId => _filterCategoryId;

  String? _filterType;
  String? get filterType => _filterType;

  FinanceProvider(this._repository) {
    loadAllData();
  }

  // Initial Data Load
  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _wallets = await _repository.getWallets();
      _categories = await _repository.getCategories();
      _transactions = await _repository.getTransactions();
      _budgets = await _repository.getBudgets(_selectedMonth.month, _selectedMonth.year);
      _debts = await _repository.getDebts();
      _savingsGoals = await _repository.getSavingsGoals();
    } catch (_) {
      // In case of error keep existing state
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Financial Computations ---
  double get totalBalance {
    return _wallets.fold(0.0, (sum, w) => sum + w.balance);
  }

  List<TransactionModel> get currentMonthTransactions {
    return _transactions.where((t) {
      return t.date.year == _selectedMonth.year && t.date.month == _selectedMonth.month;
    }).toList();
  }

  double get currentMonthIncome {
    return currentMonthTransactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentMonthExpense {
    return currentMonthTransactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentMonthSavingsRate {
    if (currentMonthIncome <= 0) return 0.0;
    final savings = currentMonthIncome - currentMonthExpense;
    if (savings <= 0) return 0.0;
    return (savings / currentMonthIncome).clamp(0.0, 1.0);
  }

  // Category Expense breakdown for current month
  Map<String, double> get categoryExpenseMap {
    final Map<String, double> map = {};
    for (final tx in currentMonthTransactions.where((t) => t.type == 'expense')) {
      final catId = tx.categoryId ?? 'other';
      map[catId] = (map[catId] ?? 0.0) + tx.amount;
    }
    return map;
  }

  CategoryModel? getCategoryById(String? id) {
    if (id == null) return null;
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  WalletModel? getWalletById(String? id) {
    if (id == null) return null;
    try {
      return _wallets.firstWhere((w) => w.id == id);
    } catch (_) {
      return null;
    }
  }

  // --- Filters ---
  void setSelectedMonth(DateTime month) {
    _selectedMonth = month;
    _repository.getBudgets(month.month, month.year).then((b) {
      _budgets = b;
      notifyListeners();
    });
    notifyListeners();
  }

  void setFilterWallet(String? walletId) {
    _filterWalletId = walletId;
    notifyListeners();
  }

  void setFilterCategory(String? categoryId) {
    _filterCategoryId = categoryId;
    notifyListeners();
  }

  void setFilterType(String? type) {
    _filterType = type;
    notifyListeners();
  }

  void resetFilters() {
    _filterWalletId = null;
    _filterCategoryId = null;
    _filterType = null;
    notifyListeners();
  }

  List<TransactionModel> get filteredTransactions {
    return _transactions.where((tx) {
      if (_filterWalletId != null && tx.walletId != _filterWalletId && tx.toWalletId != _filterWalletId) {
        return false;
      }
      if (_filterCategoryId != null && tx.categoryId != _filterCategoryId) {
        return false;
      }
      if (_filterType != null && tx.type != _filterType) {
        return false;
      }
      return true;
    }).toList();
  }

  // --- Wallets Operations ---
  Future<void> addWallet(WalletModel wallet) async {
    await _repository.addWallet(wallet);
    _wallets = await _repository.getWallets();
    notifyListeners();
  }

  Future<void> updateWallet(WalletModel wallet) async {
    await _repository.updateWallet(wallet);
    _wallets = await _repository.getWallets();
    notifyListeners();
  }

  Future<void> deleteWallet(String id) async {
    await _repository.deleteWallet(id);
    _wallets = await _repository.getWallets();
    notifyListeners();
  }

  // --- Transactions Operations ---
  Future<void> addTransaction(TransactionModel tx) async {
    await _repository.addTransaction(tx);
    _transactions = await _repository.getTransactions();
    _wallets = await _repository.getWallets();
    notifyListeners();
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    await _repository.deleteTransaction(tx);
    _transactions = await _repository.getTransactions();
    _wallets = await _repository.getWallets();
    notifyListeners();
  }

  // --- Categories Operations ---
  Future<void> addCategory(CategoryModel cat) async {
    await _repository.addCategory(cat);
    _categories = await _repository.getCategories();
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel cat) async {
    await _repository.updateCategory(cat);
    _categories = await _repository.getCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    _categories = await _repository.getCategories();
    notifyListeners();
  }

  // --- Budgets Operations ---
  Future<void> setBudget(BudgetModel budget) async {
    await _repository.setBudget(budget);
    _budgets = await _repository.getBudgets(_selectedMonth.month, _selectedMonth.year);
    notifyListeners();
  }

  Future<void> deleteBudget(String id) async {
    await _repository.deleteBudget(id);
    _budgets = await _repository.getBudgets(_selectedMonth.month, _selectedMonth.year);
    notifyListeners();
  }

  double getSpentForCategory(String categoryId, int month, int year) {
    return _transactions
        .where((t) =>
            t.type == 'expense' &&
            t.categoryId == categoryId &&
            t.date.month == month &&
            t.date.year == year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // --- Debts Operations ---
  Future<void> addDebt(DebtModel debt) async {
    await _repository.addDebt(debt);
    _debts = await _repository.getDebts();
    notifyListeners();
  }

  Future<void> updateDebt(DebtModel debt) async {
    await _repository.updateDebt(debt);
    _debts = await _repository.getDebts();
    notifyListeners();
  }

  Future<void> payDebt(DebtModel debt, double payAmount) async {
    final newPaid = (debt.paidAmount + payAmount).clamp(0.0, debt.amount);
    final isSettled = newPaid >= debt.amount;
    final updated = debt.copyWith(paidAmount: newPaid, isSettled: isSettled);
    await updateDebt(updated);
  }

  Future<void> deleteDebt(String id) async {
    await _repository.deleteDebt(id);
    _debts = await _repository.getDebts();
    notifyListeners();
  }

  double get totalMoneyLent {
    return _debts
        .where((d) => d.type == 'lent' && !d.isSettled)
        .fold(0.0, (sum, d) => sum + d.remainingAmount);
  }

  double get totalMoneyBorrowed {
    return _debts
        .where((d) => d.type == 'borrowed' && !d.isSettled)
        .fold(0.0, (sum, d) => sum + d.remainingAmount);
  }

  // --- Savings Goals Operations ---
  Future<void> addSavingsGoal(SavingsGoalModel goal) async {
    await _repository.addSavingsGoal(goal);
    _savingsGoals = await _repository.getSavingsGoals();
    notifyListeners();
  }

  Future<void> updateSavingsGoal(SavingsGoalModel goal) async {
    await _repository.updateSavingsGoal(goal);
    _savingsGoals = await _repository.getSavingsGoals();
    notifyListeners();
  }

  Future<void> depositToGoal(SavingsGoalModel goal, double amount) async {
    final newSaved = (goal.savedAmount + amount).clamp(0.0, double.infinity);
    final isCompleted = newSaved >= goal.targetAmount;
    final updated = goal.copyWith(savedAmount: newSaved, isCompleted: isCompleted);
    await updateSavingsGoal(updated);
  }

  Future<void> deleteSavingsGoal(String id) async {
    await _repository.deleteSavingsGoal(id);
    _savingsGoals = await _repository.getSavingsGoals();
    notifyListeners();
  }

  // --- Export & Backup ---
  Future<void> exportAndShareJson() async {
    final jsonStr = await _repository.exportBackupJson();
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/mahfazty_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonStr);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'نسخة احتياطية لتطبيق محفظتي',
      subject: 'نسخة احتياطية محفظتي',
    );
  }

  Future<void> exportAndShareCsv() async {
    final buffer = StringBuffer();
    // CSV Header
    buffer.writeln('المعرف,العنوان,المبلغ,النوع,المحفظة,التصنيف,التاريخ,ملاحظات');

    for (final tx in _transactions) {
      final wallet = getWalletById(tx.walletId)?.name ?? tx.walletId;
      final category = getCategoryById(tx.categoryId)?.name ?? (tx.type == 'transfer' ? 'تحويل' : '-');
      buffer.writeln(
        '${tx.id},"${tx.title}",${tx.amount},${tx.type},"$wallet","$category","${tx.date.toIso8601String()}","${tx.notes ?? ''}"',
      );
    }

    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/mahfazty_transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(buffer.toString());

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'تقرير المعاملات المالية - محفظتي',
      subject: 'تقرير المعاملات - محفظتي',
    );
  }

  Future<bool> restoreFromJson(String jsonString) async {
    final success = await _repository.restoreBackupJson(jsonString);
    if (success) {
      await loadAllData();
    }
    return success;
  }

  Future<void> resetAll() async {
    await _repository.resetAllData();
    await loadAllData();
  }
}

