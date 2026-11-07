import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) {
      return 'اليوم';
    } else if (checkDate == yesterday) {
      return 'أمس';
    } else {
      return DateFormat('yyyy/MM/dd').format(date);
    }
  }

  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  static String formatFull(DateTime date) {
    return DateFormat('yyyy/MM/dd hh:mm a').format(date);
  }

  static String formatMonth(DateTime date) {
    const arabicMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${arabicMonths[date.month - 1]} ${date.year}';
  }
}

