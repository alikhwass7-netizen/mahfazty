import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_helper.dart';
import '../../../data/models/debt_model.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/empty_state.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddDebtDialog(BuildContext context, {String initialType = 'lent'}) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    String currentType = initialType;
    DateTime? dueDate;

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
                        'إضافة دين / مستحق مالي',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('فلوس ليا (سلف)')),
                          selected: currentType == 'lent',
                          selectedColor: AppColors.income,
                          labelStyle: TextStyle(
                            color: currentType == 'lent' ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setModalState(() => currentType = 'lent'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('فلوس عليا (استدانة)')),
                          selected: currentType == 'borrowed',
                          selectedColor: AppColors.expense,
                          labelStyle: TextStyle(
                            color: currentType == 'borrowed' ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setModalState(() => currentType = 'borrowed'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم الشخص أو الجهة',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'المبلغ الإجمالي',
                      prefixIcon: Icon(Icons.attach_money_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                    title: Text(dueDate != null ? 'موعد الاستحقاق: ${DateHelper.formatDate(dueDate!)}' : 'تحديد موعد الاستحقاق (اختياري)'),
                    trailing: const Icon(Icons.calendar_month_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        setModalState(() => dueDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات إضافية (اختياري)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      final name = nameController.text.trim();
                      final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                      if (name.isEmpty || amount <= 0) return;

                      final debt = DebtModel(
                        id: const Uuid().v4(),
                        personName: name,
                        type: currentType,
                        amount: amount,
                        dueDate: dueDate,
                        notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                        createdAt: DateTime.now(),
                      );

                      final finance = context.read<FinanceProvider>();
                      await finance.addDebt(debt);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('حفظ'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPayDialog(BuildContext context, DebtModel debt) {
    final payController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('تسجيل دفعة لـ "${debt.personName}"'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المتبقي: ${CurrencyFormatter.format(debt.remainingAmount)}'),
              const SizedBox(height: 14),
              TextField(
                controller: payController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ المدفوع الآن',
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
                final pay = double.tryParse(payController.text.trim()) ?? 0.0;
                if (pay <= 0) return;

                final finance = context.read<FinanceProvider>();
                await finance.payDebt(debt, pay);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('تأكيد الدفع'),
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

    final lentDebts = finance.debts.where((d) => d.type == 'lent').toList();
    final borrowedDebts = finance.debts.where((d) => d.type == 'borrowed').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الديون والمستحقات'),
        actions: [
          IconButton(
            onPressed: () => _showAddDebtDialog(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'إضافة دين',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'أموال لي (${CurrencyFormatter.formatCompact(finance.totalMoneyLent, symbol: settings.currency)})'),
            Tab(text: 'أموال عليّ (${CurrencyFormatter.formatCompact(finance.totalMoneyBorrowed, symbol: settings.currency)})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDebtList(lentDebts, isLent: true, isDark: isDark, settings: settings),
          _buildDebtList(borrowedDebts, isLent: false, isDark: isDark, settings: settings),
        ],
      ),
    );
  }

  Widget _buildDebtList(List<DebtModel> debts, {required bool isLent, required bool isDark, required SettingsProvider settings}) {
    if (debts.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.handshake_outlined,
        title: isLent ? 'لا توجد أموال مستحقة لك' : 'لا توجد ديون مسجلة عليك',
        message: isLent ? 'سجل أي مبالغ أقرضتها لأصدقائك أو أقاربك لمتابعتها.' : 'سجل أي التزامات مالية لتسديدها في موعدها.',
        buttonText: 'إضافة معاملة',
        onButtonPressed: () => _showAddDebtDialog(context, initialType: isLent ? 'lent' : 'borrowed'),
      );
    }

    final finance = context.read<FinanceProvider>();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: debts.length,
      itemBuilder: (context, index) {
        final debt = debts[index];
        final isSettled = debt.isSettled;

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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (isLent ? AppColors.income : AppColors.expense).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isLent ? Icons.arrow_outward_rounded : Icons.arrow_downward_rounded,
                          color: isLent ? AppColors.income : AppColors.expense,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            debt.personName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          if (debt.dueDate != null)
                            Text(
                              'موعد السداد: ${DateHelper.formatDate(debt.dueDate!)}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSettled ? Colors.green.withValues(alpha: 0.15) : Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isSettled ? 'مسدد بالكامل' : 'مستحق',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSettled ? Colors.green : Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الإجمالي: ${CurrencyFormatter.format(debt.amount, symbol: settings.currency)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    'المتبقي: ${CurrencyFormatter.format(debt.remainingAmount, symbol: settings.currency)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isLent ? AppColors.income : AppColors.expense,
                    ),
                  ),
                ],
              ),
              if (debt.notes != null && debt.notes!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  debt.notes!,
                  style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  if (!isSettled)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showPayDialog(context, debt),
                        icon: const Icon(Icons.payment_rounded, size: 16),
                        label: const Text('تسجيل دفعة'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  if (!isSettled) const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense, size: 20),
                    onPressed: () => finance.deleteDebt(debt.id),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
