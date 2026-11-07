import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final settings = context.watch<SettingsProvider>();

    var list = finance.filteredTransactions;
    if (_searchQuery.isNotEmpty) {
      list = list.where((tx) {
        final titleMatch = tx.title.toLowerCase().contains(_searchQuery.toLowerCase());
        final notesMatch = tx.notes?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false;
        return titleMatch || notesMatch;
      }).toList();
    }

    final totalAmount = list.fold(0.0, (sum, tx) {
      if (tx.type == 'income') return sum + tx.amount;
      if (tx.type == 'expense') return sum - tx.amount;
      return sum;
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل المعاملات'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
              );
            },
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'إضافة معاملة',
          ),
          IconButton(
            onPressed: () => finance.exportAndShareCsv(),
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'تصدير كـ CSV',
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: 'ابحث في المعاملات أو الملاحظات...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // 2. Filter Pills (All, Expenses, Incomes, Transfers)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip(null, 'الكل', finance.filterType == null),
                const SizedBox(width: 8),
                _buildFilterChip('expense', 'المصروفات', finance.filterType == 'expense', color: AppColors.expense),
                const SizedBox(width: 8),
                _buildFilterChip('income', 'الإيرادات', finance.filterType == 'income', color: AppColors.income),
                const SizedBox(width: 8),
                _buildFilterChip('transfer', 'التحويلات', finance.filterType == 'transfer', color: AppColors.transfer),
              ],
            ),
          ),

          // 3. Results Summary Strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${list.length} معاملة مسجلة',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                Text(
                  'الصافي: ${CurrencyFormatter.format(totalAmount, symbol: settings.currency)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: totalAmount >= 0 ? AppColors.income : AppColors.expense,
                  ),
                ),
              ],
            ),
          ),

          // 4. Transactions List
          Expanded(
            child: list.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.receipt_long_outlined,
                    title: 'لا توجد معاملات مطابقة',
                    message: 'سجل معاملاتك ومصاريفك اليومية لتبدأ في تتبع أموالك بكل سهولة.',
                    buttonText: 'إضافة معاملة الآن',
                    onButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
                      );
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      return TransactionTile(transaction: list[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String? type, String label, bool isSelected, {Color? color}) {
    final finance = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = color ?? AppColors.primary;

    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? Colors.white
              : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
      ),
      selected: isSelected,
      selectedColor: activeColor,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? activeColor : (isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
      ),
      onSelected: (_) {
        finance.setFilterType(type);
      },
    );
  }
}

