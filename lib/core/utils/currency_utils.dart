import 'package:intl/intl.dart';

class CurrencyUtils {
  static String formatPrice(double price) {
    final formatter =
        NumberFormat.currency(locale: 'ar', symbol: 'د.ن ', decimalDigits: 0);
    return formatter.format(price);
  }
}
