import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:smart_study_companion/models/exam_model.dart';
import 'package:smart_study_companion/models/task_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (kIsWeb) return; // Gracefully disable on Web
    if (_isInitialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.local);

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    _isInitialized = true;
  }

  NotificationDetails get _notificationDetails {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'smart_study_main',
        'Smart Study Reminders',
        channelDescription: 'Reminders for daily study, exams, and tasks',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );
  }

  // --- Daily Study Reminder ---
  Future<void> updateDailyReminder(bool enabled, String time) async {
    if (kIsWeb || !_isInitialized) return;
    const int dailyReminderId = 0;

    await _flutterLocalNotificationsPlugin.cancel(id: dailyReminderId);

    if (!enabled) return;

    final parts = time.split(':');
    final hour = int.tryParse(parts[0]) ?? 18;
    final minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: dailyReminderId,
      title: 'Daily Study Reminder 📚',
      body: 'Time to hit the books! Let\'s reach today\'s goals.',
      scheduledDate: _nextInstanceOfTime(hour, minute),
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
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

  // --- Exam Reminder ---
  Future<void> scheduleExamReminder(ExamModel exam) async {
    if (kIsWeb || !_isInitialized) return;
    final int examId = exam.id.hashCode;

    await _flutterLocalNotificationsPlugin.cancel(id: examId);

    final reminderDate = exam.examDate.subtract(const Duration(days: 1));
    final scheduledDate = tz.TZDateTime(tz.local, reminderDate.year,
        reminderDate.month, reminderDate.day, 9, 0);

    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      return; 
    }

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: examId,
      title: 'Upcoming Exam! 📝',
      body: 'Your ${exam.subject} exam is tomorrow! Review your notes.',
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelExamReminder(String id) async {
    if (kIsWeb || !_isInitialized) return;
    await _flutterLocalNotificationsPlugin.cancel(id: id.hashCode);
  }

  // --- Task Reminder ---
  Future<void> scheduleTaskReminder(TaskModel task) async {
    if (kIsWeb || !_isInitialized) return;
    final int taskId = task.id.hashCode;

    await _flutterLocalNotificationsPlugin.cancel(id: taskId);

    if (task.isCompleted) return;

    final scheduledDate = tz.TZDateTime(tz.local, task.dueDate.year,
        task.dueDate.month, task.dueDate.day, 10, 0);

    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      return; 
    }

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: taskId,
      title: 'Task Due Today ⏰',
      body: 'Don\'t forget: ${task.title}',
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelTaskReminder(String id) async {
    if (kIsWeb || !_isInitialized) return;
    await _flutterLocalNotificationsPlugin.cancel(id: id.hashCode);
  }
}
