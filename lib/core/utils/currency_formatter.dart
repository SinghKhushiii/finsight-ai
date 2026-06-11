import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String inr(num value) => _inr.format(value);

  static String compactInr(num value) {
    final magnitude = value.abs();
    if (magnitude >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
    }
    if (magnitude >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(2)} L';
    }
    return inr(value);
  }
}
