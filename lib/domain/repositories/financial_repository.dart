import '../../data/models/wallet_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/debt_model.dart';
import '../../data/models/savings_goal_model.dart';

abstract class FinancialRepository {
  // Wallets
  Future<List<WalletModel>> getWallets();
  Future<void> addWallet(WalletModel wallet);
  Future<void> updateWallet(WalletModel wallet);
  Future<void> deleteWallet(String id);

  // Categories
  Future<List<CategoryModel>> getCategories({String? type});
  Future<void> addCategory(CategoryModel category);
  Future<void> updateCategory(CategoryModel category);
  Future<void> deleteCategory(String id);

  // Transactions
  Future<List<TransactionModel>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? walletId,
    String? categoryId,
    String? type,
  });
  Future<void> addTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(TransactionModel transaction);

  // Budgets
  Future<List<BudgetModel>> getBudgets(int month, int year);
  Future<void> setBudget(BudgetModel budget);
  Future<void> deleteBudget(String id);

  // Debts
  Future<List<DebtModel>> getDebts();
  Future<void> addDebt(DebtModel debt);
  Future<void> updateDebt(DebtModel debt);
  Future<void> deleteDebt(String id);

  // Goals
  Future<List<SavingsGoalModel>> getSavingsGoals();
  Future<void> addSavingsGoal(SavingsGoalModel goal);
  Future<void> updateSavingsGoal(SavingsGoalModel goal);
  Future<void> deleteSavingsGoal(String id);

  // Backup & Reset
  Future<String> exportBackupJson();
  Future<bool> restoreBackupJson(String jsonString);
  Future<void> resetAllData();
}

