import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/models/expense_model.dart';
import 'expense_service.dart';

enum UserBehaviorType {
  activeUser, // Ghi chi tiêu đều đặn
  occasionalUser, // Ghi chi tiêu thỉnh thoảng
  inactiveUser, // Ít khi ghi chi tiêu
  newUser, // Người dùng mới
}

class UserBehavior {
  final UserBehaviorType type;
  final double activityFrequency; // 0.0 - 1.0
  final double consistency; // 0.0 - 1.0
  final int currentStreak; // Số ngày liên tục ghi chi tiêu
  final int maxStreak; // Chuỗi dài nhất
  final DateTime? lastActivityDate;
  final int totalExpenseDays; // Tổng số ngày có chi tiêu trong 30 ngày

  UserBehavior({
    required this.type,
    required this.activityFrequency,
    required this.consistency,
    required this.currentStreak,
    required this.maxStreak,
    this.lastActivityDate,
    required this.totalExpenseDays,
  });
}

class UserBehaviorAnalyzer {
  static final ExpenseService _expenseService = ExpenseService();

  static Future<UserBehavior> analyzeBehavior(String userId) async {
    final last30Days = await _getLast30DaysActivity(userId);
    final activityFrequency = _calculateFrequency(last30Days);
    final consistency = _calculateConsistency(last30Days);
    final streaks = _calculateStreaks(last30Days);
    final lastActivityDate = _getLastActivityDate(last30Days);

    final behaviorType = _determineBehaviorType(
      activityFrequency,
      consistency,
      lastActivityDate,
    );

    return UserBehavior(
      type: behaviorType,
      activityFrequency: activityFrequency,
      consistency: consistency,
      currentStreak: streaks.current,
      maxStreak: streaks.max,
      lastActivityDate: lastActivityDate,
      totalExpenseDays: last30Days.length,
    );
  }

  static Future<List<DateTime>> _getLast30DaysActivity(String userId) async {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    try {
      final expensesStream = _expenseService.getExpensesByDateRange(
        userId,
        thirtyDaysAgo,
        now,
      );

      final expenses = await expensesStream.first;

      final activityDays = expenses
          .map(
            (expense) => DateTime(
              expense.date!.year,
              expense.date!.month,
              expense.date!.day,
            ),
          )
          .toSet()
          .toList();

      activityDays.sort((a, b) => b.compareTo(a));
      return activityDays;
    } catch (e) {
      debugPrint('Error getting activity: $e');
      return [];
    }
  }

  static double _calculateFrequency(List<DateTime> activityDays) {
    const totalDays = 30;
    final activeDays = activityDays.length;
    return activeDays / totalDays;
  }

  static double _calculateConsistency(List<DateTime> activityDays) {
    if (activityDays.isEmpty) return 0.0;

    int maxStreak = 0;
    int currentStreak = 0;
    DateTime? lastDate;

    for (final date in activityDays) {
      if (lastDate != null) {
        final diff = lastDate.difference(date).inDays;
        if (diff == 1) {
          currentStreak++;
        } else {
          maxStreak = math.max(maxStreak, currentStreak);
          currentStreak = 1;
        }
      } else {
        currentStreak = 1;
      }
      lastDate = date;
    }

    maxStreak = math.max(maxStreak, currentStreak);
    return maxStreak / 30.0;
  }

  static ({int current, int max}) _calculateStreaks(
    List<DateTime> activityDays,
  ) {
    if (activityDays.isEmpty) return (current: 0, max: 0);

    int maxStreak = 0;
    int currentStreak = 0;
    DateTime? lastDate;

    for (final date in activityDays) {
      if (lastDate != null) {
        final diff = lastDate.difference(date).inDays;
        if (diff == 1) {
          currentStreak++;
        } else {
          maxStreak = math.max(maxStreak, currentStreak);
          currentStreak = 1;
        }
      } else {
        currentStreak = 1;
      }
      lastDate = date;
    }

    maxStreak = math.max(maxStreak, currentStreak);

    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    if (activityDays.isNotEmpty &&
        activityDays.first.year == yesterday.year &&
        activityDays.first.month == yesterday.month &&
        activityDays.first.day == yesterday.day) {
      currentStreak = maxStreak;
    } else {
      currentStreak = 0;
    }

    return (current: currentStreak, max: maxStreak);
  }

  static DateTime? _getLastActivityDate(List<DateTime> activityDays) {
    return activityDays.isNotEmpty ? activityDays.first : null;
  }

  static UserBehaviorType _determineBehaviorType(
    double frequency,
    double consistency,
    DateTime? lastActivityDate,
  ) {
    final daysSinceLastActivity = lastActivityDate != null
        ? DateTime.now().difference(lastActivityDate).inDays
        : 999;

    if (frequency >= 0.8 && consistency >= 0.7) {
      return UserBehaviorType.activeUser;
    } else if (frequency >= 0.4 && consistency >= 0.3) {
      return UserBehaviorType.occasionalUser;
    } else if (frequency >= 0.1 || daysSinceLastActivity <= 7) {
      return UserBehaviorType.inactiveUser;
    } else {
      return UserBehaviorType.newUser;
    }
  }

  static int _daysSinceLastActivity(DateTime? lastActivityDate) {
    if (lastActivityDate == null) return 999;
    return DateTime.now().difference(lastActivityDate).inDays;
  }

  static bool shouldSendDailyReminder(
    UserBehavior behavior,
    List<ExpenseModel> todayExpenses,
  ) {
    final now = DateTime.now();
    final daysSinceLastActivity = _daysSinceLastActivity(
      behavior.lastActivityDate,
    );

    switch (behavior.type) {
      case UserBehaviorType.activeUser:
        return todayExpenses.isEmpty && now.hour >= 18;

      case UserBehaviorType.occasionalUser:
        return todayExpenses.isEmpty &&
            now.hour >= 20 &&
            daysSinceLastActivity >= 1;

      case UserBehaviorType.inactiveUser:
        return todayExpenses.isEmpty &&
            now.hour >= 21 &&
            daysSinceLastActivity >= 2;

      case UserBehaviorType.newUser:
        return todayExpenses.isEmpty && now.hour >= 19;
    }
  }

  static String getPersonalizedMessage(
    UserBehavior behavior,
    List<ExpenseModel> todayExpenses,
  ) {
    final daysSinceLastActivity = _daysSinceLastActivity(
      behavior.lastActivityDate,
    );

    switch (behavior.type) {
      case UserBehaviorType.activeUser:
        if (todayExpenses.isEmpty) {
          return "Chào buổi tối! 🌙\nBạn thường ghi chi tiêu đều đặn.\nHôm nay có gì đặc biệt không ghi nhỉ? 🤔\n\nHãy dành 1 phút để ghi lại nhé! 📝";
        }
        return "Chào buổi tối! 🌙\nTuyệt vời! Bạn đã ghi đầy đủ chi tiêu hôm nay.\nHãy duy trì thói quen tốt này! 👏";

      case UserBehaviorType.occasionalUser:
        if (todayExpenses.isEmpty) {
          return "Chào bạn! 👋\nĐã $daysSinceLastActivity ngày rồi bạn chưa ghi chi tiêu.\nCó phải bạn đang bận rộn không?\n\nHãy dành chút thời gian để cập nhật nhé! 💰";
        }
        return "Chào buổi tối! 🌙\nBạn đã ghi ${todayExpenses.length} chi tiêu hôm nay.\nCòn thiếu gì không? Hãy kiểm tra lại nhé! ✅";

      case UserBehaviorType.inactiveUser:
        if (todayExpenses.isEmpty) {
          return "Chào bạn! 🌟\nQuản lý tài chính là thói quen tốt.\nHãy bắt đầu lại với việc ghi chi tiêu nhé!\n\nMỗi bước nhỏ đều quan trọng! 🚀";
        }
        return "Chào buổi tối! 🌙\nTuyệt vời! Bạn đã ghi chi tiêu hôm nay.\nHãy tiếp tục duy trì! 💪";

      case UserBehaviorType.newUser:
        if (todayExpenses.isEmpty) {
          return "Chào mừng bạn! 🎉\nHãy bắt đầu hành trình quản lý tài chính.\nGhi chi tiêu hàng ngày giúp bạn kiểm soát tốt hơn!\n\nThử ghi chi tiêu đầu tiên nào! 💡";
        }
        return "Chào buổi tối! 🌙\nTuyệt vời! Bạn đã ghi chi tiêu hôm nay.\nHãy tiếp tục phát huy! 🎯";
    }
  }
}
