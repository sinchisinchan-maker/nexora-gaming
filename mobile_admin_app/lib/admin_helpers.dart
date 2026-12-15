import 'package:intl/intl.dart';

class AdminHelpers {
  AdminHelpers._();

  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatInr(num amount) => _inr.format(amount);

  static bool isPrivilegedRole(String? role) =>
      role == 'admin' || role == 'moderator';
}
