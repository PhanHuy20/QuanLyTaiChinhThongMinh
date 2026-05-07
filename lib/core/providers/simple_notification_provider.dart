import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/notification_settings.dart';
import '../services/notification_service.dart';
import '../services/smart_notification_service.dart';

class SimpleNotificationProvider extends ChangeNotifier {
  NotificationSettings? _settings;
  bool _isLoading = false;

  NotificationSettings? get settings => _settings;
  bool get isLoading => _isLoading;

  Future<void> loadSettings(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsString = prefs.getString('notification_settings_$userId');

      if (settingsString != null) {
        final settingsMap = jsonDecode(settingsString) as Map<String, dynamic>;
        _settings = NotificationSettings.fromMap(settingsMap);
      } else {
        _settings = NotificationSettings(userId: userId);
        await saveSettings();
      }
    } catch (e) {
      _settings = NotificationSettings(userId: userId);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveSettings() async {
    if (_settings == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'notification_settings_${_settings!.userId}',
        jsonEncode(_settings!.toMap()),
      );

      await _updateNotificationSchedule();
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving notification settings: $e');
    }
  }

  Future<void> updateDailyReminder(bool enabled) async {
    if (_settings == null) return;

    _settings = _settings!.copyWith(dailyReminderEnabled: enabled);
    await saveSettings();
  }

  Future<void> updateReminderTime(int hour, int minute) async {
    if (_settings == null) return;

    _settings = _settings!.copyWith(reminderHour: hour, reminderMinute: minute);
    await saveSettings();
  }

  Future<void> updateBudgetAlert(bool enabled) async {
    if (_settings == null) return;

    _settings = _settings!.copyWith(budgetAlertEnabled: enabled);
    await saveSettings();
  }

  Future<void> updateBudgetAlertThreshold(double threshold) async {
    if (_settings == null) return;

    _settings = _settings!.copyWith(budgetAlertThreshold: threshold);
    await saveSettings();
  }

  Future<void> updateWeeklySummary(bool enabled) async {
    if (_settings == null) return;

    _settings = _settings!.copyWith(weeklySummaryEnabled: enabled);
    await saveSettings();
  }

  Future<void> updateFrequency(NotificationFrequency frequency) async {
    if (_settings == null) return;

    _settings = _settings!.copyWith(frequency: frequency);
    await saveSettings();
  }

  Future<void> updateTone(NotificationTone tone) async {
    if (_settings == null) return;

    _settings = _settings!.copyWith(tone: tone);
    await saveSettings();
  }

  Future<void> _updateNotificationSchedule() async {
    if (_settings == null) return;

    await SmartNotificationService.cancelAllScheduledNotifications();

    await NotificationService.scheduleMorningGreeting();

    if (_settings!.weeklySummaryEnabled) {
      await NotificationService.scheduleWeeklySummary();
    }

    if (_settings!.budgetAlertEnabled) {
      await NotificationService.scheduleDailyBudgetCheck();
    }

    if (_settings!.dailyReminderEnabled) {
      await SmartNotificationService.scheduleAllNotifications(
        _settings!.userId,
        TimeOfDay(
          hour: _settings!.reminderHour,
          minute: _settings!.reminderMinute,
        ),
      );
    }
  }

  Future<void> initializeNotifications(String userId) async {
    await NotificationService.initialize();
    await NotificationService.requestPermissions();
    await loadSettings(userId);
  }

  Future<void> testNotification() async {
    await NotificationService.showBudgetAlert(
      id: 9999,
      title: "Test Thông báo",
      body: "Đây là thông báo test để kiểm tra hoạt động! 🔔",
    );
  }

  Future<void> testMorningGreeting() async {
    await NotificationService.showBudgetAlert(
      id: 9998,
      title: "Chào buổi sáng! 🌅",
      body:
          "🌅 Chào buổi sáng! Ngày mới bắt đầu với những quyết định thông minh. Hãy chi tiêu có kế hoạch để có một ngày tuyệt vời nhé! 💰✨",
    );
  }

  Future<void> testWeeklySummary() async {
    await NotificationService.showWeeklySummary(
      id: 9997,
      title: "📊 Báo cáo tuần (Test)",
      body:
          "📊 Tóm tắt tuần\n💰 Tổng chi: ₫1,500,000\n📈 Trung bình/ngày: ₫214,286\n🏆 Top chi tiêu: Ăn uống (₫500,000)\n\n💡 Tip: Hãy kiểm soát chi tiêu tốt hơn!",
    );
  }

  Future<void> testBudgetAlert() async {
    await NotificationService.showBudgetAlert(
      id: 9996,
      title: "⚠️ Cảnh báo ngân sách (Test)",
      body:
          "Bạn đã chi 85% ngân sách tháng này\n(₫8,500,000 / ₫10,000,000 còn lại)\n\nHãy chi tiêu cẩn thận hơn! 💰",
    );
  }

  Future<void> testWeeklySummaryWithRealData() async {
    if (_settings == null) return;

    await SmartNotificationService.sendWeeklySummary(_settings!.userId);
    debugPrint('Weekly summary sent with real data');
  }

  String getFrequencyDisplayName(NotificationFrequency frequency) {
    switch (frequency) {
      case NotificationFrequency.daily:
        return 'Hàng ngày';
      case NotificationFrequency.everyOtherDay:
        return 'Cách ngày';
      case NotificationFrequency.weekly:
        return 'Hàng tuần';
      case NotificationFrequency.smart:
        return 'Thông minh';
    }
  }

  String getToneDisplayName(NotificationTone tone) {
    switch (tone) {
      case NotificationTone.gentle:
        return 'Nhẹ nhàng';
      case NotificationTone.normal:
        return 'Bình thường';
      case NotificationTone.urgent:
        return 'Khẩn cấp';
    }
  }

  String getThresholdDisplayText(double threshold) {
    return 'Cảnh báo khi chi tiêu ≥ ${threshold.toInt()}% ngân sách';
  }

  String getReminderTimeDisplayText() {
    if (_settings == null) return '20:00';

    final hour = _settings!.reminderHour.toString().padLeft(2, '0');
    final minute = _settings!.reminderMinute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
