import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final _indianFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final _indianFormatWithDecimals = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _numberFormat = NumberFormat.decimalPattern('en_IN');

  /// Formats amount into Indian Rupee format, e.g., ₹1,50,000
  static String format(double amount, {bool showDecimals = false}) {
    if (showDecimals && (amount % 1 != 0)) {
      return _indianFormatWithDecimals.format(amount);
    }
    return _indianFormat.format(amount);
  }

  /// Formats raw number with commas, e.g., 18,500
  static String formatNumber(num value) {
    return _numberFormat.format(value);
  }

  /// Compact format for small badges (e.g., ₹1.5L or ₹25k)
  static String formatCompact(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}k';
    }
    return format(amount);
  }
}
