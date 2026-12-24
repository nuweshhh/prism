import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/prism_models.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings);

    // Request Android 13+ notification permission
    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  int _notifId(String taskId) => taskId.hashCode & 0x7FFFFFFF;

  Future<void> scheduleTaskReminder(TaskItem task, String subjectName) async {
    await init();
    await cancelTaskReminder(task.id);

    final remindAt = task.effectiveReminderTime;
    if (task.isDone || remindAt == null || !remindAt.isAfter(DateTime.now())) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'prism_deadlines',
      'Deadlines & Reminders',
      channelDescription: 'Reminders for upcoming assignments and tests',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      _notifId(task.id),
      '${task.category.label}:${task.title}',
      '$subjectName · Due soon',
      tz.TZDateTime.from(remindAt, tz.local),
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelTaskReminder(String taskId) async {
    if (!_initialized) return;
    await _plugin.cancel(_notifId(taskId));
  }
}