import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../categories/categories_screen.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showCurrencyPicker(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    final currencies = [
      {'name': 'جنيه مصري', 'symbol': 'ج.م'},
      {'name': 'ريال سعودي', 'symbol': 'ر.س'},
      {'name': 'درهم إماراتي', 'symbol': 'د.إ'},
      {'name': 'دولار أمريكي', 'symbol': '\$'},
      {'name': 'يورو', 'symbol': '€'},
      {'name': 'دينار كويتي', 'symbol': 'د.ك'},
      {'name': 'ريال قطري', 'symbol': 'ر.ق'},
      {'name': 'دينار أردني', 'symbol': 'د.أ'},
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'اختر العملة الافتراضية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: currencies.length,
                  itemBuilder: (context, index) {
                    final c = currencies[index];
                    final isSelected = settings.currency == c['symbol'];
                    return ListTile(
                      title: Text(c['name']!),
                      trailing: Text(
                        c['symbol']!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppColors.primary : Colors.grey,
                        ),
                      ),
                      leading: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                          : const Icon(Icons.circle_outlined, color: Colors.grey),
                      onTap: () {
                        settings.setCurrency(c['symbol']!);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSetPinDialog(BuildContext context) {
    final pinController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('تعيين رمز حماية PIN'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('أدخل رمزاً مكوناً من 4 أرقام لحماية التطبيق:'),
              const SizedBox(height: 14),
              TextField(
                controller: pinController,
                maxLength: 4,
                keyboardType: TextInputType.number,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8),
                decoration: const InputDecoration(
                  hintText: '••••',
                  counterText: '',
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
              onPressed: () {
                final pin = pinController.text.trim();
                if (pin.length == 4) {
                  context.read<SettingsProvider>().setPinCode(pin);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تفعيل رمز الحماية بنجاح')),
                  );
                }
              },
              child: const Text('تفعيل'),
            ),
          ],
        );
      },
    );
  }

  void _showRestoreDialog(BuildContext context) {
    final jsonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('استيراد نسخة احتياطية'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الصق محتوى ملف النسخة الاحتياطية (JSON) هنا:'),
              const SizedBox(height: 12),
              TextField(
                controller: jsonController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: '{"version": 1, ...}',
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
                final content = jsonController.text.trim();
                if (content.isEmpty) return;

                final success = await context.read<FinanceProvider>().restoreFromJson(content);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success ? 'تم استيراد النسخة الاحتياطية بنجاح' : 'فشل الاستيراد، تأكد من صحة الملف',
                      ),
                      backgroundColor: success ? AppColors.income : AppColors.expense,
                    ),
                  );
                }
              },
              child: const Text('استيراد'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();
    final finance = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات والخصوصية'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Section: General Settings
          _buildSectionHeader('التفضيلات العامة', isDark),
          _buildCard(
            isDark,
            children: [
              ListTile(
                leading: const Icon(Icons.currency_exchange_rounded, color: AppColors.primary),
                title: const Text('العملة الافتراضية'),
                subtitle: Text('العملة الحالية: ${settings.currency}'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => _showCurrencyPicker(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.category_outlined, color: AppColors.primary),
                title: const Text('إدارة تصنيفات المصاريف والدخل'),
                subtitle: const Text('إضافة وتعديل بنود وفئات مخصصة'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CategoriesScreen()),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                title: const Text('المظهر (الوضع الداكن)'),
                trailing: DropdownButton<ThemeMode>(
                  value: settings.themeMode,
                  underline: const SizedBox(),
                  onChanged: (mode) {
                    if (mode != null) settings.setThemeMode(mode);
                  },
                  items: const [
                    DropdownMenuItem(value: ThemeMode.system, child: Text('تلقائي')),
                    DropdownMenuItem(value: ThemeMode.light, child: Text('فاتح')),
                    DropdownMenuItem(value: ThemeMode.dark, child: Text('داكن')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: Security & Privacy
          _buildSectionHeader('الأمان والخصوصية (لوكال 100%)', isDark),
          _buildCard(
            isDark,
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                title: const Text('قفل التطبيق برمز PIN'),
                subtitle: Text(settings.isPinEnabled ? 'مفعل' : 'معطل'),
                value: settings.isPinEnabled,
                onChanged: (enabled) {
                  if (enabled) {
                    _showSetPinDialog(context);
                  } else {
                    settings.removePinCode();
                  }
                },
              ),
              if (settings.isPinEnabled) ...[
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint_rounded, color: AppColors.primary),
                  title: const Text('فتح التطبيق بالبصمة / Face ID'),
                  value: settings.isBiometricsEnabled,
                  onChanged: (val) => settings.setBiometricsEnabled(val),
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
                title: const Text('سياسة الخصوصية'),
                subtitle: const Text('اطّلع على بنود حماية وأمان بياناتك المحلية'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: Backup & Export
          _buildSectionHeader('النسخ الاحتياطي والبيانات', isDark),
          _buildCard(
            isDark,
            children: [
              ListTile(
                leading: const Icon(Icons.backup_outlined, color: AppColors.primary),
                title: const Text('تصدير نسخة احتياطية (JSON)'),
                subtitle: const Text('حفظ جميع محافظك ومعاملاتك في ملف خارجي آمن'),
                onTap: () => finance.exportAndShareJson(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restore_page_outlined, color: AppColors.primary),
                title: const Text('استيراد نسخة احتياطية'),
                subtitle: const Text('استرجاع بياناتك من ملف سابق'),
                onTap: () => _showRestoreDialog(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.table_chart_outlined, color: AppColors.primary),
                title: const Text('تصدير كشف حساب (CSV)'),
                subtitle: const Text('فتح ومراجعة المصاريف في Excel أو Numbers'),
                onTap: () => finance.exportAndShareCsv(),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Danger Zone
          _buildSectionHeader('منطقة الخطر', isDark),
          _buildCard(
            isDark,
            children: [
              ListTile(
                leading: const Icon(Icons.delete_forever_rounded, color: AppColors.expense),
                title: const Text('إعادة ضبط جميع البيانات', style: TextStyle(color: AppColors.expense)),
                subtitle: const Text('حذف كل السجلات وإعادة التطبيق لحالته الأصلية'),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('تحذير نهائي'),
                      content: const Text('سيتم حذف جميع المعاملات والمحافظ والديون ولا يمكن التراجع. هل أنت متأكد؟'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
                          child: const Text('تأكيد المسح'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await finance.resetAll();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تمت إعادة ضبط البيانات بنجاح')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 32),

          // App Info Footer
          Center(
            child: Column(
              children: [
                Text(
                  'mahfazty v1.0.0',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'تطبيق مالي شخصي آمن ومحلي 100% بدون إنترنت',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, right: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
    );
  }

  Widget _buildCard(bool isDark, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(children: children),
    );
  }
}
