import 'package:intl/intl.dart';

class NumberFormatter {
  static final NumberFormat _currencyFormat = NumberFormat('#,##0', 'vi_VN');
  static final NumberFormat _decimalFormat = NumberFormat('#,##0.00', 'vi_VN');

  static String formatNumber(double number) {
    return _currencyFormat.format(number);
  }

  static String formatCurrency(double number) {
    return '₫${_currencyFormat.format(number)}';
  }

  static String formatDecimal(double number) {
    return _decimalFormat.format(number);
  }

  static double parseFormattedString(String formattedString) {
    String cleanString = formattedString
        .replaceAll('₫', '')
        .replaceAll(',', '')
        .replaceAll('.', '')
        .replaceAll(' ', '');

    return double.tryParse(cleanString) ?? 0.0;
  }

  static String formatInput(String input) {
    String digitsOnly = input.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.isEmpty) return '';

    double number = double.parse(digitsOnly);
    return _currencyFormat.format(number);
  }
}
