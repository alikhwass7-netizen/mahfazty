import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double amount, {String symbol = 'ج.م', bool includeSymbol = true}) {
    final formatter = NumberFormat("#,##0.00", "en_US");
    final formattedNumber = formatter.format(amount);
    if (!includeSymbol) return formattedNumber;
    return '$formattedNumber $symbol';
  }

  static String formatCompact(double amount, {String symbol = 'ج.م'}) {
    if (amount.abs() >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M $symbol';
    } else if (amount.abs() >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K $symbol';
    }
    return '${amount.toStringAsFixed(0)} $symbol';
  }
}

