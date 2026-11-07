import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_helper.dart';
import '../../../data/models/savings_goal_model.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/empty_state.dart';

class SavingsGoalsScreen extends StatelessWidget {
  const SavingsGoalsScreen({super.key});

  void _showAddGoalDialog(BuildContext context) {
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    final initialController = TextEditingController();
    String selectedIcon = 'goal';
    int selectedColor = 0xFF10B981;
    DateTime? targetDate;

    final icons = ['goal', 'home', 'travel', 'electronics', 'gift', 'vault'];
    final colors = [0xFF10B981, 0xFF3B82F6, 0xFFF59E0B, 0xFF8B5CF6, 0xFFEC4899];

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
                      const Text(
                        'إنشاء هدف ادخار جديد',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'اسم الهدف',
                      hintText: 'مثلاً: صندوق الطوارئ، شراء هاتف...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: targetController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'المبلغ المطلوب جمعه',
                      hintText: '0.00',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: initialController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'المبلغ المتوفر حالياً (إن وجد)',
                      hintText: '0.00',
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                    title: Text(targetDate != null ? 'تاريخ الهدف: ${DateHelper.formatDate(targetDate!)}' : 'تاريخ تحقيق الهدف (اختياري)'),
                    trailing: const Icon(Icons.event_available_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 90)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2040),
                      );
                      if (picked != null) {
                        setModalState(() => targetDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('الأيقونة:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: icons.map((ic) {
                      final isSelected = selectedIcon == ic;
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedIcon = ic),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            AppIcons.getIcon(ic),
                            color: isSelected ? Colors.white : Colors.black87,
                            size: 22,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('اللون:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: colors.map((col) {
                      final isSelected = selectedColor == col;
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedColor = col),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Color(col),
                            shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      final title = titleController.text.trim();
                      final target = double.tryParse(targetController.text.trim()) ?? 0.0;
                      final saved = double.tryParse(initialController.text.trim()) ?? 0.0;
                      if (title.isEmpty || target <= 0) return;

                      final goal = SavingsGoalModel(
                        id: const Uuid().v4(),
                        title: title,
                        targetAmount: target,
                        savedAmount: saved,
                        targetDate: targetDate,
                        icon: selectedIcon,
                        colorValue: selectedColor,
                        isCompleted: saved >= target,
                        createdAt: DateTime.now(),
                      );

                      final finance = context.read<FinanceProvider>();
                      await finance.addSavingsGoal(goal);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('حفظ الهدف'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDepositDialog(BuildContext context, SavingsGoalModel goal) {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('إضافة مبلغ إلى "${goal.title}"'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المتبقي لاكتمال الهدف: ${CurrencyFormatter.format(goal.remainingAmount)}'),
              const SizedBox(height: 14),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ المودع',
                  hintText: '0.00',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                if (amount <= 0) return;

                final finance = context.read<FinanceProvider>();
                await finance.depositToGoal(goal, amount);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('إيداع'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final settings = context.watch<SettingsProvider>();

    final goals = finance.savingsGoals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('أهداف الادخار والتوفير'),
        actions: [
          IconButton(
            onPressed: () => _showAddGoalDialog(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'هدف جديد',
          ),
        ],
      ),
      body: goals.isEmpty
          ? EmptyStateWidget(
              icon: Icons.flag_rounded,
              title: 'لا توجد أهداف ادخار حتى الآن',
              message: 'حدد أهدافك المالية (مثل: شراء سيارة، تجهيز رحلة، أو ادخار مبلغ) وتتبع تقدمك يومياً.',
              buttonText: 'إنشاء أول هدف',
              onButtonPressed: () => _showAddGoalDialog(context),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: goals.length,
              itemBuilder: (context, index) {
                final goal = goals[index];
                final progress = goal.progressPercentage;
                final isCompleted = goal.isCompleted;
                final color = Color(goal.colorValue);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(AppIcons.getIcon(goal.icon), color: color, size: 26),
                              ),
                              const SizedBox(width: 14),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    goal.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  if (goal.targetDate != null)
                                    Text(
                                      'الموعد: ${DateHelper.formatDate(goal.targetDate!)}',
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          if (isCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'مكتمل 🎉',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'المجموع: ${CurrencyFormatter.format(goal.savedAmount, symbol: settings.currency)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          Text(
                            'الهدف: ${CurrencyFormatter.format(goal.targetAmount, symbol: settings.currency)} (${(progress * 100).toStringAsFixed(0)}%)',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: isDark ? Colors.white12 : Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (!isCompleted)
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _showDepositDialog(context, goal),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('إيداع مبلغ'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: color,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(100, 42),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          if (!isCompleted) const SizedBox(width: 10),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense),
                            onPressed: () => finance.deleteSavingsGoal(goal.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
