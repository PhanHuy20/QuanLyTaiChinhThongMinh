import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/budget_model.dart';
import 'expense_service.dart';
import 'budget_service.dart';
import 'notification_service.dart';
import 'user_behavior_analyzer.dart';

class SmartNotificationService {
  static final ExpenseService _expenseService = ExpenseService();
  static final BudgetService _budgetService = BudgetService();

  static Future<void> checkAndSendDailyReminder(String userId) async {
    try {
      final behavior = await UserBehaviorAnalyzer.analyzeBehavior(userId);
      final todayExpenses = await _getTodayExpenses(userId);

      if (!UserBehaviorAnalyzer.shouldSendDailyReminder(
        behavior,
        todayExpenses,
      )) {
        return;
      }

      final message = UserBehaviorAnalyzer.getPersonalizedMessage(
        behavior,
        todayExpenses,
      );

      await NotificationService.showBudgetAlert(
        id: 1000,
        title: "Nhắc nhở chi tiêu",
        body: message,
      );

      debugPrint('Daily reminder sent to user: $userId');
    } catch (e) {
      debugPrint('Error sending daily reminder: $e');
    }
  }

  static Future<void> checkBudgetAndNotify(String userId) async {
    try {
      final currentMonth = DateTime.now();
      final budget = await _budgetService.getMonthlyBudget(
        userId,
        currentMonth,
      );

      if (budget == null) return;

      final monthExpensesStream = _expenseService.getExpensesByDateRange(
        userId,
        DateTime(currentMonth.year, currentMonth.month, 1),
        DateTime(currentMonth.year, currentMonth.month + 1, 0),
      );

      final monthExpenses = await monthExpensesStream.first;
      final totalSpent = monthExpenses.fold(
        0.0,
        (sum, expense) => sum + (expense.amount ?? 0),
      );
      final percentage = (totalSpent / (budget.totalAmount ?? 0)) * 100;

      if (percentage >= 80 && percentage < 90) {
        await _sendBudgetAlert(
          percentage: percentage,
          totalSpent: totalSpent,
          budget: budget,
          alertLevel: 'warning',
        );
      } else if (percentage >= 90 && percentage < 100) {
        await _sendBudgetAlert(
          percentage: percentage,
          totalSpent: totalSpent,
          budget: budget,
          alertLevel: 'critical',
        );
      } else if (percentage >= 100) {
        await _sendBudgetAlert(
          percentage: percentage,
          totalSpent: totalSpent,
          budget: budget,
          alertLevel: 'exceeded',
        );
      }
    } catch (e) {
      debugPrint('Error checking budget: $e');
    }
  }

  static Future<void> _sendBudgetAlert({
    required double percentage,
    required double totalSpent,
    required BudgetModel budget,
    required String alertLevel,
  }) async {
    String title;
    String body;

    switch (alertLevel) {
      case 'warning':
        title = "⚠️ Cảnh báo ngân sách";
        body =
            "Bạn đã chi ${percentage.toInt()}% ngân sách tháng này\n"
            "(${_formatCurrency(totalSpent)} / ${_formatCurrency(budget.totalAmount ?? 0)} còn lại)\n\n"
            "Hãy chi tiêu cẩn thận hơn! 💰";
        break;
      case 'critical':
        title = "🔴 Cảnh báo nghiêm trọng!";
        body =
            "Bạn đã chi ${percentage.toInt()}% ngân sách tháng này\n"
            "(${_formatCurrency(totalSpent)} / ${_formatCurrency(budget.totalAmount ?? 0)} còn lại)\n\n"
            "Còn lại: ${_formatCurrency((budget.totalAmount ?? 0) - totalSpent)} - Hãy tiết kiệm! 💸";
        break;
      case 'exceeded':
        title = "🚨 VƯỢT NGÂN SÁCH!";
        body =
            "Bạn đã chi ${_formatCurrency(totalSpent)} / ${_formatCurrency(budget.totalAmount ?? 0)}\n"
            "Vượt: ${_formatCurrency(totalSpent - (budget.totalAmount ?? 0))}\n\n"
            "Hãy xem xét lại chi tiêu! 📉";
        break;
      default:
        return;
    }

    await NotificationService.showBudgetAlert(
      id: 2000 + percentage.toInt(),
      title: title,
      body: body,
    );
  }

  static Future<void> sendWeeklySummary(String userId) async {
    try {
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final weekEnd = weekStart.add(const Duration(days: 6));

      final weekExpensesStream = _expenseService.getExpensesByDateRange(
        userId,
        weekStart,
        weekEnd,
      );

      final weekExpenses = await weekExpensesStream.first;
      final totalSpent = weekExpenses.fold(
        0.0,
        (sum, expense) => sum + (expense.amount ?? 0),
      );
      final avgDaily = totalSpent / 7;

      final categoryTotals = <String, double>{};
      for (final expense in weekExpenses) {
        categoryTotals[expense.categoryName ?? 'Khác'] =
            (categoryTotals[expense.categoryName ?? 'Khác'] ?? 0) +
            (expense.amount ?? 0);
      }

      final topCategory = categoryTotals.isNotEmpty
          ? categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b)
          : null;

      String body =
          "📊 Tóm tắt tuần\n"
          "💰 Tổng chi: ${_formatCurrency(totalSpent)}\n"
          "📈 Trung bình/ngày: ${_formatCurrency(avgDaily)}\n";

      if (topCategory != null) {
        body +=
            "🏆 Top chi tiêu: ${topCategory.key} (${_formatCurrency(topCategory.value)})\n";
      }

      body += "\n💡 Tip: Hãy kiểm soát chi tiêu tốt hơn!";

      await NotificationService.showWeeklySummary(
        id: 3000,
        title: "📊 Báo cáo tuần",
        body: body,
      );

      debugPrint('Weekly summary sent to user: $userId');
    } catch (e) {
      debugPrint('Error sending weekly summary: $e');
    }
  }

  static Future<void> onExpenseAdded(
    String userId,
    ExpenseModel expense,
  ) async {
    await checkBudgetAndNotify(userId);
  }

  static Future<List<ExpenseModel>> _getTodayExpenses(String userId) async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));

    final todayExpensesStream = _expenseService.getExpensesByDateRange(
      userId,
      todayStart,
      todayEnd,
    );

    return await todayExpensesStream.first;
  }

  static String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatter.format(amount);
  }

  static Future<void> scheduleAllNotifications(
    String userId,
    TimeOfDay reminderTime,
  ) async {
    await NotificationService.scheduleDailyReminder(
      id: 1000,
      title: "Nhắc nhở chi tiêu",
      body: "Hãy ghi lại chi tiêu hôm nay! 💰",
      time: reminderTime,
    );

    await NotificationService.scheduleBudgetCheckTask();
    await NotificationService.scheduleDailyReminderTask();
  }

  static Future<void> cancelAllScheduledNotifications() async {
    await NotificationService.cancelAllNotifications();
  }
}
