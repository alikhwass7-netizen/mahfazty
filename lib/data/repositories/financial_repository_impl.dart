import '../../core/database/database_helper.dart';
import '../../domain/repositories/financial_repository.dart';
import '../models/wallet_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/debt_model.dart';
import '../models/savings_goal_model.dart';

class FinancialRepositoryImpl implements FinancialRepository {
  final DatabaseHelper _dbHelper;

  FinancialRepositoryImpl({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  @override
  Future<List<WalletModel>> getWallets() => _dbHelper.getWallets();

  @override
  Future<void> addWallet(WalletModel wallet) async => await _dbHelper.insertWallet(wallet);

  @override
  Future<void> updateWallet(WalletModel wallet) async => await _dbHelper.updateWallet(wallet);

  @override
  Future<void> deleteWallet(String id) async => await _dbHelper.deleteWallet(id);

  @override
  Future<List<CategoryModel>> getCategories({String? type}) => _dbHelper.getCategories(type: type);

  @override
  Future<void> addCategory(CategoryModel category) async => await _dbHelper.insertCategory(category);

  @override
  Future<void> updateCategory(CategoryModel category) async => await _dbHelper.updateCategory(category);

  @override
  Future<void> deleteCategory(String id) async => await _dbHelper.deleteCategory(id);

  @override
  Future<List<TransactionModel>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? walletId,
    String? categoryId,
    String? type,
  }) {
    return _dbHelper.getTransactions(
      startDate: startDate,
      endDate: endDate,
      walletId: walletId,
      categoryId: categoryId,
      type: type,
    );
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async =>
      await _dbHelper.insertTransaction(transaction);

  @override
  Future<void> deleteTransaction(TransactionModel transaction) async =>
      await _dbHelper.deleteTransaction(transaction);

  @override
  Future<List<BudgetModel>> getBudgets(int month, int year) =>
      _dbHelper.getBudgets(month, year);

  @override
  Future<void> setBudget(BudgetModel budget) async =>
      await _dbHelper.insertOrUpdateBudget(budget);

  @override
  Future<void> deleteBudget(String id) async => await _dbHelper.deleteBudget(id);

  @override
  Future<List<DebtModel>> getDebts() => _dbHelper.getDebts();

  @override
  Future<void> addDebt(DebtModel debt) async => await _dbHelper.insertDebt(debt);

  @override
  Future<void> updateDebt(DebtModel debt) async => await _dbHelper.updateDebt(debt);

  @override
  Future<void> deleteDebt(String id) async => await _dbHelper.deleteDebt(id);

  @override
  Future<List<SavingsGoalModel>> getSavingsGoals() => _dbHelper.getSavingsGoals();

  @override
  Future<void> addSavingsGoal(SavingsGoalModel goal) async =>
      await _dbHelper.insertSavingsGoal(goal);

  @override
  Future<void> updateSavingsGoal(SavingsGoalModel goal) async =>
      await _dbHelper.updateSavingsGoal(goal);

  @override
  Future<void> deleteSavingsGoal(String id) async =>
      await _dbHelper.deleteSavingsGoal(id);

  @override
  Future<String> exportBackupJson() => _dbHelper.exportBackupJson();

  @override
  Future<bool> restoreBackupJson(String jsonString) =>
      _dbHelper.restoreBackupJson(jsonString);

  @override
  Future<void> resetAllData() => _dbHelper.resetAllData();
}

