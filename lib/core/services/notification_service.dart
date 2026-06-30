import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../features/goals/domain/entities/goal.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Initialize Timezones
    tz.initializeTimeZones();
    try {
      // Default local location to Indian Standard Time (matching local GMT+05:30 context)
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (e) {
      if (kDebugMode) {
        print('Could not set local location: $e');
      }
    }

    // 2. Configure Android Initialization Settings
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. Combine Settings
    const InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
    );

    // 4. Initialize Plugin
    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        if (kDebugMode) {
          print('Notification clicked: ${details.id}');
        }
      },
    );

    // 5. Request Permission for Android
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  // Daily Check-in Reminder Scheduling
  Future<void> scheduleDailyCheckIn(int hour, int minute) async {
    // Cancel any previous daily check-in to avoid duplicates
    await cancelDailyCheckIn();

    final tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);

    await _notificationsPlugin.zonedSchedule(
      id: 999, // Static ID for daily check-in
      title: 'HeyFriend Check-in Time 🌟',
      body: "Let's reflect on your day. Take a moment to chat with me!",
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_check_in_channel',
          'Daily Check-in Reminders',
          channelDescription: 'Reminders to check in and reflect on your day',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    if (kDebugMode) {
      print('Daily check-in scheduled for $hour:$minute at $scheduledDate');
    }
  }

  Future<void> cancelDailyCheckIn() async {
    await _notificationsPlugin.cancel(id: 999);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  // Goal-Related Reminders Scheduling
  Future<void> scheduleGoalReminders(Goal goal) async {
    // 1. Cancel previous goal notifications first
    await cancelGoalReminders(goal.id);

    // If goal is already completed or on hold, do not schedule reminders
    if (goal.status == 'Completed' || goal.status == 'On Hold') {
      return;
    }

    final now = DateTime.now();

    // 2. Goal Overdue Reminder
    // Target date is in the past or today, we notify one day after targetDate at 9:00 AM
    final overdueDate = DateTime(goal.targetDate.year, goal.targetDate.month, goal.targetDate.day + 1, 9, 0);
    if (overdueDate.isAfter(now)) {
      final tzOverdueDate = tz.TZDateTime.from(overdueDate, tz.local);
      final overdueId = goal.id.hashCode + 1;
      await _notificationsPlugin.zonedSchedule(
        id: overdueId,
        title: 'Goal is Overdue ⏰',
        body: 'Your goal "${goal.title}" is past its target date. Let\'s check in and update its status!',
        scheduledDate: tzOverdueDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'goal_reminders_channel',
            'Goal Reminders',
            channelDescription: 'Reminders for goal deadlines and updates',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    }

    // 3. Goal Approaching Deadline Reminder (1 day before the deadline)
    final deadline = DateTime(goal.targetDate.year, goal.targetDate.month, goal.targetDate.day, 23, 59, 59);
    final approachingDate = deadline.subtract(const Duration(days: 1));
    if (approachingDate.isAfter(now)) {
      final tzApproachingDate = tz.TZDateTime.from(approachingDate, tz.local);
      final approachingId = goal.id.hashCode + 2;
      await _notificationsPlugin.zonedSchedule(
        id: approachingId,
        title: 'Goal Deadline Tomorrow 🎯',
        body: 'Your goal "${goal.title}" has 1 day left to complete. Let\'s make it happen!',
        scheduledDate: tzApproachingDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'goal_reminders_channel',
            'Goal Reminders',
            channelDescription: 'Reminders for goal deadlines and updates',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    }

    // 4. Goal Deadline Approaching (5 hours before the deadline)
    final fiveHoursBeforeDate = deadline.subtract(const Duration(hours: 5));
    if (fiveHoursBeforeDate.isAfter(now)) {
      final tzFiveHoursBeforeDate = tz.TZDateTime.from(fiveHoursBeforeDate, tz.local);
      final fiveHoursId = goal.id.hashCode + 4;
      await _notificationsPlugin.zonedSchedule(
        id: fiveHoursId,
        title: 'Goal Deadline Approaching ⏰',
        body: 'Only 5 hours left to complete your goal "${goal.title}". You\'re close, finish strong!',
        scheduledDate: tzFiveHoursBeforeDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'goal_reminders_channel',
            'Goal Reminders',
            channelDescription: 'Reminders for goal deadlines and updates',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    }

    // 5. Goal No Progress Updates Reminder (7 days after today)
    final updateReminderDate = DateTime(now.year, now.month, now.day + 7, 9, 0);
    final tzUpdateReminderDate = tz.TZDateTime.from(updateReminderDate, tz.local);
    final updateReminderId = goal.id.hashCode + 3;
    await _notificationsPlugin.zonedSchedule(
      id: updateReminderId,
      title: 'Update Goal Progress 📈',
      body: 'It has been a week since we checked on "${goal.title}". Let\'s review your progress together!',
      scheduledDate: tzUpdateReminderDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'goal_reminders_channel',
          'Goal Reminders',
          channelDescription: 'Reminders for goal deadlines and updates',
          importance: Importance.low,
          priority: Priority.low,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  Future<void> cancelGoalReminders(String goalId) async {
    final baseId = goalId.hashCode;
    await _notificationsPlugin.cancel(id: baseId + 1); // Overdue
    await _notificationsPlugin.cancel(id: baseId + 2); // Approaching (1 day before)
    await _notificationsPlugin.cancel(id: baseId + 3); // No updates
    await _notificationsPlugin.cancel(id: baseId + 4); // 5 hours before
  }
}
