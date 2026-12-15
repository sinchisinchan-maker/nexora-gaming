import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatInr(num amount) {
    return _inrFormat.format(amount);
  }

  static int discountPercent(double price, double? originalPrice) {
    if (originalPrice == null || originalPrice <= price || originalPrice <= 0) {
      return 0;
    }
    return (((originalPrice - price) / originalPrice) * 100).round();
  }
}
