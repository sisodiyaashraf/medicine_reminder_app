import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter/material.dart';
import 'dart:io';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Initialize Timezone Database
    tz_data.initializeTimeZones();

    // 2. Smart Timezone Detection
    try {
      var rawTimezone = await FlutterTimezone.getLocalTimezone();
      String timeZoneName;

      if (rawTimezone is String) {
        timeZoneName = rawTimezone as String;
      } else {
        timeZoneName = rawTimezone.toString();
      }

      // Handle "Asia/Calcutta" vs "Asia/Kolkata" mismatch
      if (timeZoneName == "Asia/Calcutta") {
        timeZoneName = "Asia/Kolkata";
      }

      tz.setLocalLocation(tz.getLocation(timeZoneName));
      print("✅ Timezone set to: $timeZoneName");

    } catch (e) {
      // Fallback to India Time if auto-detect fails
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      } catch (e) {
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
    }

    // 3. Setup Notification Settings
    // CRITICAL FIX: Changed to @mipmap/ic_launcher to prevent crashes on real devices
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        print("🔔 Notification tapped: ${details.payload}");
      },
    );

    await requestPermissions();
  }

  Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await androidImplementation?.requestNotificationsPermission();
      await androidImplementation?.requestExactAlarmsPermission();
    }
  }

  // --- SCHEDULE NOTIFICATION ---
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay scheduledTime,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);

      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        scheduledTime.hour,
        scheduledTime.minute,
      );

      // If time has passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'med_channel_alarm_v3', // UPDATED ID to force settings refresh
            'Medicine Alarm Clock',
            importance: Importance.max,
            priority: Priority.high,

            // CRITICAL FIX: Use app icon. 'launch_background' causes crashes.
            icon: '@mipmap/ic_launcher',

            channelShowBadge: true,
            enableLights: true,
            enableVibration: true,
            fullScreenIntent: true, // Wake up screen
            audioAttributesUsage: AudioAttributesUsage.alarm,
          ),
        ),
        // Use Alarm Clock mode to bypass battery restrictions
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // Repeats daily
      );

      print("✅ Alarm scheduled for: $scheduledDate");

    } catch (e) {
      print("❌ Error scheduling notification: $e");
    }
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }
}