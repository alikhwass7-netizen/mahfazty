import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/date_helper.dart';
import '../../../data/models/transaction_model.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final String? initialType; // 'expense', 'income', 'transfer'

  const AddTransactionScreen({super.key, this.initialType});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  late String _selectedType;
  String? _selectedWalletId;
  String? _selectedToWalletId;
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? 'expense';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimaryLight,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final finance = context.read<FinanceProvider>();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال مبلغ صحيح أكبر من صفر')),
      );
      return;
    }

    if (_selectedWalletId == null && finance.wallets.isNotEmpty) {
      _selectedWalletId = finance.wallets.first.id;
    }

    if (_selectedType == 'transfer') {
      if (_selectedToWalletId == null || _selectedToWalletId == _selectedWalletId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرجاء اختيار محفظة وجهة مختلفة للتحويل')),
        );
        return;
      }
    }

    String title = _titleController.text.trim();
    if (title.isEmpty) {
      if (_selectedType == 'transfer') {
        title = 'تحويل بين المحافظ';
      } else {
        final cat = finance.getCategoryById(_selectedCategoryId);
        title = cat?.name ?? (_selectedType == 'income' ? 'دخل عام' : 'مصروف عام');
      }
    }

    final tx = TransactionModel(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      type: _selectedType,
      walletId: _selectedWalletId ?? finance.wallets.first.id,
      toWalletId: _selectedType == 'transfer' ? _selectedToWalletId : null,
      categoryId: _selectedType != 'transfer' ? _selectedCategoryId : null,
      date: _selectedDate,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: DateTime.now(),
    );

    await finance.addTransaction(tx);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final settings = context.watch<SettingsProvider>();

    // Ensure wallet is selected
    if (_selectedWalletId == null && finance.wallets.isNotEmpty) {
      _selectedWalletId = finance.wallets.first.id;
    }
    if (_selectedType == 'transfer' && _selectedToWalletId == null && finance.wallets.length > 1) {
      _selectedToWalletId = finance.wallets[1].id;
    }

    final filteredCategories = finance.categories
        .where((c) => c.type == (_selectedType == 'income' ? 'income' : 'expense'))
        .toList();

    if (_selectedCategoryId == null && filteredCategories.isNotEmpty && _selectedType != 'transfer') {
      _selectedCategoryId = filteredCategories.first.id;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة معاملة جديدة'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Transaction Type Segmented Toggle
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _buildTypeButton('expense', 'مصروف', AppColors.expense),
                    _buildTypeButton('income', 'دخل', AppColors.income),
                    _buildTypeButton('transfer', 'تحويل', AppColors.transfer),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 2. Amount Input Field
              Center(
                child: Column(
                  children: [
                    Text(
                      'المبلغ (${settings.currency})',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    IntrinsicWidth(
                      child: TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: _selectedType == 'expense'
                              ? AppColors.expense
                              : (_selectedType == 'income' ? AppColors.income : AppColors.transfer),
                        ),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          fillColor: Colors.transparent,
                          contentPadding: EdgeInsets.zero,
                          hintStyle: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white24 : Colors.black26,
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'أدخل المبلغ';
                          if (double.tryParse(val) == null) return 'مبلغ غير صالح';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 3. Title / Description Input
              Text(
                'الوصف / العنوان (اختياري)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'مثلاً: غداء، مشتريات السوبرماركت...',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
              ),
              const SizedBox(height: 20),

              // 4. Wallet Selection
              Text(
                _selectedType == 'transfer' ? 'من محفظة' : 'المحفظة / الحساب',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedWalletId,
                items: finance.wallets.map((w) {
                  return DropdownMenuItem(
                    value: w.id,
                    child: Row(
                      children: [
                        Icon(AppIcons.getIcon(w.icon), size: 20, color: Color(w.colorValue)),
                        const SizedBox(width: 10),
                        Text(w.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedWalletId = val),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_rounded),
                ),
              ),
              const SizedBox(height: 20),

              // 5. Transfer Destination Wallet (if transfer)
              if (_selectedType == 'transfer') ...[
                Text(
                  'إلى محفظة',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedToWalletId,
                  items: finance.wallets.map((w) {
                    return DropdownMenuItem(
                      value: w.id,
                      child: Row(
                        children: [
                          Icon(AppIcons.getIcon(w.icon), size: 20, color: Color(w.colorValue)),
                          const SizedBox(width: 10),
                          Text(w.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedToWalletId = val),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.subdirectory_arrow_right_rounded),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // 6. Category Selection (if not transfer)
              if (_selectedType != 'transfer') ...[
                Text(
                  'التصنيف',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: filteredCategories.map((cat) {
                    final isSelected = _selectedCategoryId == cat.id;
                    final catColor = Color(cat.colorValue);
                    return ChoiceChip(
                      label: Text(
                        cat.name,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      avatar: Icon(
                        AppIcons.getIcon(cat.icon),
                        size: 16,
                        color: isSelected ? Colors.white : catColor,
                      ),
                      selected: isSelected,
                      selectedColor: catColor,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected
                              ? catColor
                              : (isDark ? AppColors.borderDark : AppColors.borderLight),
                        ),
                      ),
                      onSelected: (val) {
                        setState(() {
                          _selectedCategoryId = cat.id;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],

              // 7. Date Picker
              Text(
                'التاريخ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        DateHelper.formatDate(_selectedDate),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 8. Notes
              Text(
                'ملاحظات إضافية',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'أضف أي تفاصيل أو ملاحظات...',
                ),
              ),
              const SizedBox(height: 32),

              // 9. Submit Button
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedType == 'expense'
                      ? AppColors.expense
                      : (_selectedType == 'income' ? AppColors.income : AppColors.transfer),
                ),
                child: const Text('حفظ المعاملة'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton(String type, String label, Color activeColor) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
            _selectedCategoryId = null;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
