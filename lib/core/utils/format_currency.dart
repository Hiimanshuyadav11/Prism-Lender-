import 'package:intl/intl.dart';

/// Indian-style grouping (PRD: ₹ with commas).
String formatRupees(num amount, {bool compact = false}) {
  final fmt = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  if (compact && amount >= 100000) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
    }
    return '₹${(amount / 100000).toStringAsFixed(1)}L';
  }
  return fmt.format(amount);
}
