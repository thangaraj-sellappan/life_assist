import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      debugPrint('🔔 Initializing NotificationService...');
      
      // Initialize timezone
      tz.initializeTimeZones();
      debugPrint('✅ Timezone initialized');

      // Request notification permissions first
      final permissionGranted = await _requestNotificationPermissions();
      debugPrint('📱 Notification permissions granted: $permissionGranted');

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      final initialized = await _notifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      );

      debugPrint('🔔 Notification plugin initialized: ${initialized ?? false}');
      
      // Schedule any existing habit reminders
      await scheduleAllHabitReminders();

      _initialized = true;
      debugPrint('✅ NotificationService initialization complete');
    } catch (e) {
      debugPrint('❌ Error initializing NotificationService: $e');
    }
  }

  static void _onDidReceiveNotificationResponse(NotificationResponse response) {
    // Handle notification tap
    debugPrint('Notification tapped: ${response.payload}');
  }

  static Future<bool> _requestNotificationPermissions() async {
    try {
      // Check current status
      final status = await Permission.notification.status;
      debugPrint('📱 Current notification permission status: $status');
      
      if (status.isDenied) {
        debugPrint('📱 Requesting notification permission...');
        final newStatus = await Permission.notification.request();
        debugPrint('📱 Permission request result: $newStatus');
        return newStatus == PermissionStatus.granted;
      }
      
      if (status.isPermanentlyDenied) {
        debugPrint('📱 Notification permission permanently denied');
        return false;
      }
      
      // Check if already granted
      final isGranted = status.isGranted;
      debugPrint('📱 Notification permission granted: $isGranted');
      return isGranted;
    } catch (e) {
      debugPrint('❌ Error requesting notification permissions: $e');
      return false;
    }
  }

  static Future<void> scheduleHabitReminder({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
  }) async {
    try {
      await initialize();

      // Check if permissions are granted
      if (!await Permission.notification.isGranted) {
        debugPrint('Notification permission not granted');
        return;
      }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'habit_reminders',
      'Habit Reminders',
      channelDescription: 'Reminders for your daily habits',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
    );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

      // Schedule daily notification
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        _nextInstanceOfTime(time),
        notificationDetails,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'habit_$id',
      );
      
      debugPrint('Successfully scheduled notification for habit $id at ${time.hour}:${time.minute.toString().padLeft(2, '0')}');
    } catch (e) {
      debugPrint('Error scheduling habit reminder: $e');
    }
  }

  static Future<void> cancelHabitReminder(int id) async {
    try {
      await _notifications.cancel(id);
      debugPrint('Successfully cancelled notification for habit $id');
    } catch (e) {
      debugPrint('Error cancelling habit reminder: $e');
    }
  }

  static Future<void> cancelAllReminders() async {
    try {
      await _notifications.cancelAll();
      debugPrint('Successfully cancelled all notifications');
    } catch (e) {
      debugPrint('Error cancelling all reminders: $e');
    }
  }

  static tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, time.hour, time.minute);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return scheduledDate;
  }

  static Future<void> scheduleAllHabitReminders() async {
    try {
      await initialize();
      
      final box = Hive.box('habits');
      int scheduledCount = 0;
      
      for (var key in box.keys) {
        try {
          final habitData = box.get(key) as Map<dynamic, dynamic>?;
          if (habitData == null) continue;
          
          final reminderEnabled = habitData['reminderEnabled'] as bool? ?? false;
          final timeMinutes = habitData['timeMinutes'] as int? ?? 480;
          final title = habitData['title'] as String? ?? 'Habit Reminder';
          
          if (reminderEnabled) {
            final time = TimeOfDay(hour: timeMinutes ~/ 60, minute: timeMinutes % 60);
            await scheduleHabitReminder(
              id: key.hashCode,
              title: '⏰ Time for your habit!',
              body: title,
              time: time,
            );
            scheduledCount++;
          }
        } catch (e) {
          debugPrint('Error scheduling reminder for habit $key: $e');
        }
      }
      
      debugPrint('Scheduled $scheduledCount habit reminders');
    } catch (e) {
      debugPrint('Error scheduling all habit reminders: $e');
    }
  }
}