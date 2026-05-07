import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'smart_notification_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;

    await Workmanager().initialize(callbackDispatcher);
  }

  static void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');

    switch (response.payload) {
      case 'budget_check':
        _triggerBudgetCheck();
        break;
      case 'weekly_summary':
        _triggerWeeklySummary();
        break;
      case 'morning_greeting':
        break;
      default:
        break;
    }
  }

  static void _triggerBudgetCheck() {
    debugPrint('Budget check triggered by notification tap');
  }

  static void _triggerWeeklySummary() {
    debugPrint('Weekly summary triggered by notification tap');
  }

  static Future<void> requestPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  static Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(time),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Nhắc nhở hàng ngày',
          channelDescription: 'Nhắc nhở ghi chi tiêu hàng ngày',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> showBudgetAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_alert',
          'Cảnh báo ngân sách',
          channelDescription: 'Thông báo khi sắp hết ngân sách',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  static Future<void> showWeeklySummary({
    required int id,
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_summary',
          'Tóm tắt tuần',
          channelDescription: 'Báo cáo tóm tắt chi tiêu hàng tuần',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  static Future<void> scheduleBudgetCheckTask() async {}

  static Future<void> scheduleDailyBudgetCheck() async {
    debugPrint('Budget check is handled automatically on expense add');
  }

  static Future<void> scheduleDailyReminderTask() async {}

  static Future<void> scheduleWeeklySummary() async {
    await Workmanager().cancelByUniqueName('weekly_summary_task');

    final now = DateTime.now();
    int daysUntilSunday = 7 - now.weekday;
    if (daysUntilSunday == 0) {
      if (now.hour >= 20) {
        daysUntilSunday = 7;
      }
    }

    final nextSunday = now.add(Duration(days: daysUntilSunday));

    await Workmanager().registerOneOffTask(
      'weekly_summary_task',
      'weekly_summary',
      initialDelay: Duration(
        days: daysUntilSunday == 0 ? 0 : daysUntilSunday,
        hours: 20 - now.hour,
        minutes: 0 - now.minute,
      ),
    );

    debugPrint(
      'Weekly summary background task scheduled for: $nextSunday 20:00',
    );
  }

  static Future<void> scheduleMorningGreeting() async {
    await cancelNotification(2000);

    final List<String> morningMessages = [
      "🌅 Chào buổi sáng! Ngày mới bắt đầu với những quyết định thông minh. Hãy chi tiêu có kế hoạch để có một ngày tuyệt vời nhé! 💰✨",
      "☀️ Chào buổi sáng! Hôm nay là cơ hội tuyệt vời để quản lý tài chính tốt hơn. Hãy bắt đầu ngày mới với những lựa chọn chi tiêu thông minh! 🌟",
      "🌞 Buổi sáng tốt lành! Đừng quên ghi lại chi tiêu hôm nay để có cái nhìn rõ ràng về tài chính của bạn. Một ngày tiết kiệm là một ngày thành công! 💪",
      "🌅 Chào buổi sáng! Hãy bắt đầu ngày mới bằng cách lập kế hoạch chi tiêu hợp lý. Những thói quen tốt hôm nay sẽ tạo nên tương lai tài chính vững chắc! 🚀",
      "☀️ Chào buổi sáng! Ngày mới mang đến cơ hội mới. Hãy chi tiêu có mục đích và tiết kiệm cho những dự định tương lai. Bạn làm được mà! 💝",
      "🌞 Buổi sáng tuyệt vời! Hãy nhớ rằng mỗi đồng tiền bạn tiết kiệm hôm nay là một bước tiến gần hơn đến mục tiêu tài chính của bạn. Chúc bạn một ngày thịnh vượng! 🌈",
      "🌅 Chào buổi sáng! Thói quen quản lý chi tiêu hàng ngày sẽ giúp bạn xây dựng nền tảng tài chính vững chắc. Hãy bắt đầu ngay hôm nay! ⭐",
      "☀️ Buổi sáng tốt lành! Đừng để những khoản chi tiêu nhỏ làm ảnh hưởng đến kế hoạch tài chính lớn. Hãy thông minh trong từng quyết định! 🎯",
    ];

    final randomMessage =
        morningMessages[DateTime.now().day % morningMessages.length];

    await _notifications.zonedSchedule(
      2000,
      'Chào buổi sáng! 🌅',
      randomMessage,
      _nextInstanceOfTime(const TimeOfDay(hour: 7, minute: 0)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'morning_greeting',
          'Chào buổi sáng',
          channelDescription: 'Thông báo chào buổi sáng hàng ngày',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(''),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          badgeNumber: 1,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'morning_greeting',
    );
  }

  static tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    debugPrint('Background task: $task with input: $inputData');

    switch (task) {
      case 'weekly_summary':
        try {
          final prefs = await SharedPreferences.getInstance();
          final userId = prefs.getString('current_user_id');

          if (userId != null) {
            await SmartNotificationService.sendWeeklySummary(userId);
            debugPrint('Weekly summary sent via background task');
          }
        } catch (e) {
          debugPrint('Error sending weekly summary: $e');
        }
        break;

      case 'checkBudget':
        debugPrint('Checking budget...');
        break;

      case 'sendDailyReminder':
        debugPrint('Sending daily reminder...');
        break;
    }
    return Future.value(true);
  });
}
