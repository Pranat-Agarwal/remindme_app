import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin
  _notificationsPlugin = FlutterLocalNotificationsPlugin();

  // 🔑 INIT
  static Future<void> init() async {
    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings =
    InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(initSettings);

    // ⏱ TIMEZONE (MANDATORY)
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    // 🔔 CHANNELS (MANDATORY)
    await _createChannels();
  }

  static Future<void> _createChannels() async {
    const alarmChannel = AndroidNotificationChannel(
      'remindme_alarm_channel',
      'RemindMe Alarms',
      description: 'High priority reminders',
      importance: Importance.max,
    );

    const instantChannel = AndroidNotificationChannel(
      'remindme_instant_channel',
      'Instant Notifications',
      description: 'Instant alerts',
      importance: Importance.max,
    );

    final androidPlugin =
    _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(alarmChannel);
    await androidPlugin?.createNotificationChannel(instantChannel);
  }

  // 🔔 ONE-TIME ALARM
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'remindme_alarm_channel',
          'RemindMe Alarms',
          channelDescription: 'High priority reminders',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null, // 🔥 DO NOT CHANGE
    );
  }

  // 🔔 INSTANT NOTIFICATION
  static Future<void> showInstant({
    required String title,
    required String body,
  }) async {
    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'remindme_instant_channel',
          'Instant Notifications',
          channelDescription: 'Instant alerts',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }
}
