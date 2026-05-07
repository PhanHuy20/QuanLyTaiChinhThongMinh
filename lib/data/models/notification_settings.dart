class NotificationSettings {
  final String userId;
  final bool dailyReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool budgetAlertEnabled;
  final double budgetAlertThreshold;
  final bool weeklySummaryEnabled;
  final NotificationFrequency frequency;
  final NotificationTone tone;

  NotificationSettings({
    required this.userId,
    this.dailyReminderEnabled = true,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.budgetAlertEnabled = true,
    this.budgetAlertThreshold = 80.0,
    this.weeklySummaryEnabled = true,
    this.frequency = NotificationFrequency.smart,
    this.tone = NotificationTone.normal,
  });

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      userId: map['userId'] ?? '',
      dailyReminderEnabled: map['dailyReminderEnabled'] ?? true,
      reminderHour: map['reminderHour'] ?? 20,
      reminderMinute: map['reminderMinute'] ?? 0,
      budgetAlertEnabled: map['budgetAlertEnabled'] ?? true,
      budgetAlertThreshold: (map['budgetAlertThreshold'] ?? 80.0).toDouble(),
      weeklySummaryEnabled: map['weeklySummaryEnabled'] ?? true,
      frequency: NotificationFrequency.values.firstWhere(
        (f) => f.name == map['frequency'],
        orElse: () => NotificationFrequency.smart,
      ),
      tone: NotificationTone.values.firstWhere(
        (t) => t.name == map['tone'],
        orElse: () => NotificationTone.normal,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'dailyReminderEnabled': dailyReminderEnabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'budgetAlertEnabled': budgetAlertEnabled,
      'budgetAlertThreshold': budgetAlertThreshold,
      'weeklySummaryEnabled': weeklySummaryEnabled,
      'frequency': frequency.name,
      'tone': tone.name,
    };
  }

  NotificationSettings copyWith({
    String? userId,
    bool? dailyReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? budgetAlertEnabled,
    double? budgetAlertThreshold,
    bool? weeklySummaryEnabled,
    NotificationFrequency? frequency,
    NotificationTone? tone,
  }) {
    return NotificationSettings(
      userId: userId ?? this.userId,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      budgetAlertEnabled: budgetAlertEnabled ?? this.budgetAlertEnabled,
      budgetAlertThreshold: budgetAlertThreshold ?? this.budgetAlertThreshold,
      weeklySummaryEnabled: weeklySummaryEnabled ?? this.weeklySummaryEnabled,
      frequency: frequency ?? this.frequency,
      tone: tone ?? this.tone,
    );
  }

  @override
  String toString() {
    return 'NotificationSettings(userId: $userId, dailyReminderEnabled: $dailyReminderEnabled, reminderTime: $reminderHour:$reminderMinute, budgetAlertEnabled: $budgetAlertEnabled, budgetAlertThreshold: $budgetAlertThreshold%)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is NotificationSettings &&
        other.userId == userId &&
        other.dailyReminderEnabled == dailyReminderEnabled &&
        other.reminderHour == reminderHour &&
        other.reminderMinute == reminderMinute &&
        other.budgetAlertEnabled == budgetAlertEnabled &&
        other.budgetAlertThreshold == budgetAlertThreshold &&
        other.weeklySummaryEnabled == weeklySummaryEnabled &&
        other.frequency == frequency &&
        other.tone == tone;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
        dailyReminderEnabled.hashCode ^
        reminderHour.hashCode ^
        reminderMinute.hashCode ^
        budgetAlertEnabled.hashCode ^
        budgetAlertThreshold.hashCode ^
        weeklySummaryEnabled.hashCode ^
        frequency.hashCode ^
        tone.hashCode;
  }
}

enum NotificationFrequency { daily, everyOtherDay, weekly, smart }

enum NotificationTone { gentle, normal, urgent }
