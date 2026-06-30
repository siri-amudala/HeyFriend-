import 'package:equatable/equatable.dart';

class NotificationSettings extends Equatable {
  final bool enableGoalReminders;
  final bool enableDailyReminder;
  final int dailyReminderHour;
  final int dailyReminderMinute;

  const NotificationSettings({
    required this.enableGoalReminders,
    required this.enableDailyReminder,
    required this.dailyReminderHour,
    required this.dailyReminderMinute,
  });

  NotificationSettings copyWith({
    bool? enableGoalReminders,
    bool? enableDailyReminder,
    int? dailyReminderHour,
    int? dailyReminderMinute,
  }) {
    return NotificationSettings(
      enableGoalReminders: enableGoalReminders ?? this.enableGoalReminders,
      enableDailyReminder: enableDailyReminder ?? this.enableDailyReminder,
      dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
      dailyReminderMinute: dailyReminderMinute ?? this.dailyReminderMinute,
    );
  }

  @override
  List<Object?> get props => [
        enableGoalReminders,
        enableDailyReminder,
        dailyReminderHour,
        dailyReminderMinute,
      ];
}
