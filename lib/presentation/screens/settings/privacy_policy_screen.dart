import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سياسة الخصوصية'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Badge
            Center(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'خصوصيتك أولويتنا القصوى',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                'تطبيق محفظتي يعمل بنمط محلي 100% (Offline-First)',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 28),

            _buildSection(
              isDark,
              title: '1. عدم جمع أو تخزين البيانات الخارجية',
              content:
                  'تطبيق "محفظتي" لا يتطلب إنشاء أي حساب، ولا يطلب بريدك الإلكتروني أو رقم هاتفك. جميع بياناتك المالية، معاملاتك، محافظك، وميزانياتك تُحفظ محلياً وبشكل مشفر داخل ذاكرة جهازك فقط ولا يتم إرسالها إلى أي خوادم أو أطراف خارجية مطلقاً.',
              icon: Icons.cloud_off_rounded,
            ),
            const SizedBox(height: 16),

            _buildSection(
              isDark,
              title: '2. استخدام بصمة الوجه (Face ID) وبصمة الإصبع',
              content:
                  'يستخدم التطبيق تقنيات المقاييس الحيوية المدمجة في جهازك (Face ID / Touch ID) فقط للتحقق من هوية صاحب الهاتف محلياً قبل فتح التطبيق. لا يمكن للتطبيق الوصول إلى بيانات بصمتك الحيوية، حيث تتم عملية التحقق بالكامل داخل نظام حماية iOS بشكل آمن ومحمي.',
              icon: Icons.fingerprint_rounded,
            ),
            const SizedBox(height: 16),

            _buildSection(
              isDark,
              title: '3. النسخ الاحتياطي وتصدير البيانات',
              content:
                  'عند قيامك بتصدير نسخة احتياطية (JSON) أو كشف حساب (CSV)، يتم إنشاء الملف وتخزينه على جهازك فقط. أنت وحدك من يملك حرية مشاركة الملف أو حفظه على iCloud أو إرساله لمن تشاء.',
              icon: Icons.file_download_outlined,
            ),
            const SizedBox(height: 16),

            _buildSection(
              isDark,
              title: '4. الأذونات والتصاريح',
              content:
                  'لا يطلب التطبيق أي تصاريح غير ضرورية مثل الوصول إلى الموقع الجغرافي، الكاميرا، الميكروفون، أو جهات الاتصال. التطبيق مصمم ليعمل بدون الحاجة حتى للاتصال بالإنترنت.',
              icon: Icons.verified_user_outlined,
            ),
            const SizedBox(height: 24),

            // Footer Notice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'آخر تحديث: نوفمبر 2026 • متوافق تماماً مع إرشادات الخصوصية لمتجر تطبيقات Apple.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    bool isDark, {
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Container(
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
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

