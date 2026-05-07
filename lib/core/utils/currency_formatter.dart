import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  static final NumberFormat _numberFormat = NumberFormat('#,##0');

  static String formatCurrency(double amount) {
    return _currencyFormat.format(amount);
  }

  static String formatCurrencyWithoutSymbol(double amount) {
    return _numberFormat.format(amount);
  }

  static String formatCurrencyWithSymbol(double amount, String symbol) {
    return '${formatCurrencyWithoutSymbol(amount)} $symbol';
  }

  static double parseCurrency(String currencyString) {
    try {
      String cleaned = currencyString.replaceAll(RegExp(r'[^\d.,]'), '');

      cleaned = cleaned.replaceAll(',', '.');

      return double.parse(cleaned);
    } catch (e) {
      return 0.0;
    }
  }

  static String formatPercentage(double percentage) {
    return '${percentage.toStringAsFixed(1)}%';
  }

  static String formatLargeNumber(double number) {
    if (number >= 1000000000) {
      return '${(number / 1000000000).toStringAsFixed(1)}B ₫';
    } else if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M ₫';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K ₫';
    } else {
      return formatCurrency(number);
    }
  }

  static String formatCompactCurrency(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M ₫';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K ₫';
    } else {
      return '${amount.toInt()} ₫';
    }
  }

  static String formatBudgetRemaining(double remaining) {
    if (remaining > 0) {
      return 'Còn lại: ${formatCurrency(remaining)}';
    } else if (remaining < 0) {
      return 'Vượt quá: ${formatCurrency(-remaining)}';
    } else {
      return 'Đã hết ngân sách';
    }
  }

  static String formatBudgetPercentage(double spent, double budget) {
    if (budget == 0) return '0%';
    double percentage = (spent / budget) * 100;
    return formatPercentage(percentage);
  }

  static String getBudgetStatusText(double spent, double budget) {
    if (budget == 0) return 'Chưa có ngân sách';

    double percentage = (spent / budget) * 100;

    if (percentage >= 100) {
      return 'Vượt ngân sách';
    } else if (percentage >= 80) {
      return 'Sắp hết ngân sách';
    } else if (percentage >= 50) {
      return 'Đã chi một nửa';
    } else {
      return 'Còn nhiều ngân sách';
    }
  }

  static String formatExpenseAmount(double amount, {bool showSign = false}) {
    String formatted = formatCurrency(amount);
    if (showSign && amount > 0) {
      return '+$formatted';
    } else if (showSign && amount < 0) {
      return formatted;
    }
    return formatted;
  }

  static String formatMonthlyTotal(double total) {
    return 'Tổng tháng: ${formatCurrency(total)}';
  }

  static String formatDailyAverage(double total, int days) {
    if (days == 0) return 'Trung bình/ngày: 0 ₫';
    double average = total / days;
    return 'Trung bình/ngày: ${formatCurrency(average)}';
  }

  static String formatCategoryTotal(double total, String categoryName) {
    return '$categoryName: ${formatCurrency(total)}';
  }

  static String getCurrencySymbol() {
    return '₫';
  }

  static String formatWithSeparators(double number) {
    return _numberFormat.format(number);
  }
}
