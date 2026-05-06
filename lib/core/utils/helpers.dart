import 'package:intl/intl.dart';

class DateUtils {
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'ar').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm', 'ar').format(date);
  }

  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return (to.difference(from).inHours / 24).round();
  }
}

class CurrencyUtils {
  static String formatPrice(double price) {
    return NumberFormat.currency(symbol: '\u062F\u064A\u0627\u0631 ', decimalDigits: 0).format(price);
  }
}

class ValidationUtils {
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return '\u0627\u0644\u0631\u0642\u0627\u0645 \u0645\u0635\u0646\u0641 \u0627\u0644\u0647\u0627\u062A\u0641';    if (value.length < 10) return '\u0627\u0644\u0631\u0642\u0627\u0645 \u0645\u0635\u0646\u0641 \u062E\u0627\u0637\u064A \u0645\u0646\u0641 \u062D\u062F\u0629';
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return '\u0627\u0644\u0628\u0631\u064A\u062F \u0627\u0644\u0625\u0644\u0643\u062A\u0631\u0648\u0646\u064A \u0645\u0635\u0646\u0641 \u0627\u0644\u0647\u0627\u062A\u0641';    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return '\u0627\u0644\u0628\u0631\u064A\u062F \u0627\u0644\u0625\u0644\u0643\u062A\u0631\u0648\u0646\u064A \u063A\u064A\u0631 \u0635\u062D\u064A\u062D';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return '\u0643\u0644\u0645\u0629 \u0627\u0644\u0633\u0631 \u0645\u0635\u0646\u0641 \u0627\u0644\u0647\u0627\u062A\u0641';    if (value.length < 6) return '\u0643\u0644\u0645\u0629 \u0627\u0644\u0633\u0631 \u064A\u062C\u0628 \u0623\u0646 \u062A\u0643\u0648\u0646 \u0623\u0643\u062B\u0631 \u0645\u0646 6 \u062D\u0631\u0648\u0641';
    return null;
  }
}
