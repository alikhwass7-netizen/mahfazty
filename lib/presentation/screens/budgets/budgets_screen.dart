import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_helper.dart';
import '../../../data/models/budget_model.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/empty_state.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  void _showSetBudgetDialog(BuildContext context, {BudgetModel? budgetToEdit}) {
    final finance = context.read<FinanceProvider>();
    final expenseCategories = finance.categories.where((c) => c.type == 'expense').toList();

    String selectedCategoryId = budgetToEdit?.categoryId ??
        (expenseCategories.isNotEmpty ? expenseCategories.first.id : '');
    final amountController = TextEditingController(
      text: budgetToEdit != null ? budgetToEdit.amount.toString() : '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        budgetToEdit != null ? 'تعديل الميزانية' : 'تحديد ميزانية شهرية جديدة',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('اختر التصنيف:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategoryId,
                    items: expenseCategories.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Row(
                          children: [
                            Icon(AppIcons.getIcon(c.icon), size: 20, color: Color(c.colorValue)),
                            const SizedBox(width: 10),
                            Text(c.name),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedCategoryId = val);
                    },
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('الحد الأقصى للمصروف:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      hintText: '0.00',
                      prefixIcon: Icon(Icons.speed_rounded),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                      if (amount <= 0 || selectedCategoryId.isEmpty) return;

                      final newBudget = BudgetModel(
                        id: budgetToEdit?.id ?? const Uuid().v4(),
                        categoryId: selectedCategoryId,
                        amount: amount,
                        month: finance.selectedMonth.month,
                        year: finance.selectedMonth.year,
                      );

                      await finance.setBudget(newBudget);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('حفظ الميزانية'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final settings = context.watch<SettingsProvider>();

    final budgets = finance.budgets;
    final month = finance.selectedMonth.month;
    final year = finance.selectedMonth.year;

    final totalBudget = budgets.fold(0.0, (sum, b) => sum + b.amount);
    final totalSpentOnBudgets = budgets.fold(0.0, (sum, b) {
      return sum + finance.getSpentForCategory(b.categoryId, month, year);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('الميزانيات الشهرية'),
        actions: [
          IconButton(
            onPressed: () => _showSetBudgetDialog(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'ميزانية جديدة',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Selector Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () {
                      final prev = DateTime(finance.selectedMonth.year, finance.selectedMonth.month - 1);
                      finance.setSelectedMonth(prev);
                    },
                  ),
                  Text(
                    DateHelper.formatMonth(finance.selectedMonth),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () {
                      final next = DateTime(finance.selectedMonth.year, finance.selectedMonth.month + 1);
                      finance.setSelectedMonth(next);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Summary Card
            if (budgets.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D9488).withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'إجمالي الميزانيات المحددة',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        Text(
                          CurrencyFormatter.format(totalBudget, symbol: settings.currency),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'المصروف الفعلي حتى الآن',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        Text(
                          CurrencyFormatter.format(totalSpentOnBudgets, symbol: settings.currency),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: totalBudget > 0 ? (totalSpentOnBudgets / totalBudget).clamp(0.0, 1.0) : 0.0,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          totalSpentOnBudgets > totalBudget ? Colors.redAccent : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            Text(
              'تفاصيل ميزانيات التصنيفات',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 12),

            if (budgets.isEmpty)
              EmptyStateWidget(
                icon: Icons.pie_chart_outline_rounded,
                title: 'لا توجد ميزانيات محددة لهذا الشهر',
                message: 'حدد ميزانية لكل بند (كالمأكولات والتسوق) لتتحكم في مصاريفك وتتجنب الإسراف.',
                buttonText: 'تحديد ميزانية الآن',
                onButtonPressed: () => _showSetBudgetDialog(context),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: budgets.length,
                itemBuilder: (context, index) {
                  final budget = budgets[index];
                  final cat = finance.getCategoryById(budget.categoryId);
                  final spent = finance.getSpentForCategory(budget.categoryId, month, year);
                  final ratio = budget.amount > 0 ? spent / budget.amount : 0.0;
                  final remaining = budget.amount - spent;
                  final isOver = spent > budget.amount;

                  Color progressColor;
                  if (ratio >= 1.0) {
                    progressColor = AppColors.expense;
                  } else if (ratio >= 0.75) {
                    progressColor = AppColors.accent;
                  } else {
                    progressColor = AppColors.income;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: cat != null
                                    ? Color(cat.colorValue).withValues(alpha: 0.15)
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                cat != null ? AppIcons.getIcon(cat.icon) : Icons.category_rounded,
                                color: cat != null ? Color(cat.colorValue) : Colors.grey,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat?.name ?? 'تصنيف',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isOver
                                        ? 'تم تجاوز الميزانية بمقدار ${CurrencyFormatter.format(spent - budget.amount, symbol: settings.currency)}'
                                        : 'المتبقي: ${CurrencyFormatter.format(remaining, symbol: settings.currency)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isOver ? FontWeight.bold : FontWeight.normal,
                                      color: isOver ? AppColors.expense : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.expense),
                              onPressed: () => finance.deleteBudget(budget.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'تم صرف ${CurrencyFormatter.format(spent, symbol: settings.currency)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            Text(
                              'من ${CurrencyFormatter.format(budget.amount, symbol: settings.currency)} (${(ratio * 100).toStringAsFixed(0)}%)',
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: isDark ? Colors.white12 : Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
