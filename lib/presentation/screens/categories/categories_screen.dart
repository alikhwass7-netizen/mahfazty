import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../data/models/category_model.dart';
import '../../providers/finance_provider.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> with SingleTickerProviderStateMixin {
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

  void _showAddCategoryDialog(BuildContext context, {String initialType = 'expense'}) {
    final nameController = TextEditingController();
    String currentType = initialType;
    String selectedIcon = 'shopping';
    int selectedColor = 0xFFF97316;

    final availableIcons = [
      'food', 'shopping', 'transport', 'home', 'bills', 'health',
      'education', 'entertainment', 'travel', 'gifts', 'personal',
      'coffee', 'repair', 'salary', 'freelance', 'investment', 'award'
    ];

    final availableColors = [
      0xFFF97316, 0xFFEC4899, 0xFF06B6D4, 0xFFEF4444, 0xFF84CC16,
      0xFF14B8A6, 0xFF6366F1, 0xFFA855F7, 0xFF10B981, 0xFF3B82F6,
      0xFFF59E0B, 0xFF0D9488, 0xFFEAB308, 0xFF64748B
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;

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
                        'إضافة تصنيف جديد',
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
                          label: const Center(child: Text('مصروفات')),
                          selected: currentType == 'expense',
                          selectedColor: AppColors.expense,
                          labelStyle: TextStyle(
                            color: currentType == 'expense' ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setModalState(() => currentType = 'expense'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('إيرادات')),
                          selected: currentType == 'income',
                          selectedColor: AppColors.income,
                          labelStyle: TextStyle(
                            color: currentType == 'income' ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setModalState(() => currentType = 'income'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم التصنيف',
                      hintText: 'مثلاً: اشتراكات، صيانة، جيم...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('الأيقونة:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: availableIcons.map((ic) {
                      final isSelected = selectedIcon == ic;
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedIcon = ic),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : (isDark ? AppColors.surfaceDark : Colors.grey.shade100),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : Colors.transparent,
                            ),
                          ),
                          child: Icon(
                            AppIcons.getIcon(ic),
                            color: isSelected ? Colors.white : Colors.grey.shade700,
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
                    runSpacing: 10,
                    children: availableColors.map((col) {
                      final isSelected = selectedColor == col;
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedColor = col),
                        child: Container(
                          width: 34,
                          height: 34,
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
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;

                      final cat = CategoryModel(
                        id: const Uuid().v4(),
                        name: name,
                        type: currentType,
                        icon: selectedIcon,
                        colorValue: selectedColor,
                        isDefault: false,
                      );

                      final finance = context.read<FinanceProvider>();
                      await finance.addCategory(cat);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('حفظ التصنيف'),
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

    final expenseCategories = finance.categories.where((c) => c.type == 'expense').toList();
    final incomeCategories = finance.categories.where((c) => c.type == 'income').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة التصنيفات'),
        actions: [
          IconButton(
            onPressed: () => _showAddCategoryDialog(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'إضافة تصنيف',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'المصروفات (${expenseCategories.length})'),
            Tab(text: 'الإيرادات (${incomeCategories.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryList(expenseCategories, isDark: isDark),
          _buildCategoryList(incomeCategories, isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildCategoryList(List<CategoryModel> categories, {required bool isDark}) {
    final finance = context.read<FinanceProvider>();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final color = Color(cat.colorValue);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(AppIcons.getIcon(cat.icon), color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      cat.isDefault ? 'تصنيف أساسي' : 'تصنيف مخصص',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (!cat.isDefault)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense, size: 20),
                  onPressed: () => finance.deleteCategory(cat.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

