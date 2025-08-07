import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_native_timezone/flutter_native_timezone.dart';
import 'package:flutter/material.dart'; // For MaterialPageRoute, etc.
import 'package:timezone/data/latest.dart' as tz;

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  // Initializes the notification plugin and sets up platform-specific settings.
  static Future<void> initNotifications() async {
    // Android settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combined initialization settings
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize the plugin
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      // Callback when a notification is tapped
      onDidReceiveNotificationResponse:
          (NotificationResponse notificationResponse) async {
        // Handle notification tap here (e.g., navigate to a specific screen)
        debugPrint('Notification tapped: ${notificationResponse.payload}');
      },
    );

    // Request permissions for iOS
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Initialize timezones for scheduled notifications
    tz.initializeTimeZones();
    final String timeZoneName = await FlutterNativeTimezone.getLocalTimezone();
// Set the local location for timezone calculations
tz.setLocalLocation(tz.getLocation(timeZoneName));
  }

  // Schedules a local notification for a specific date and time.
  static Future<void> scheduleNotification(
      DateTime scheduledDate, String payload) async {
    // Ensure the scheduled date is in the future
    if (scheduledDate.isBefore(DateTime.now())) {
      debugPrint('Cannot schedule notification for a past date.');
      return;
    }

    // Define the notification details for Android
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'daily_capture_channel_id', // Channel ID
      'DailyCapture Reminders', // Channel name
      channelDescription:
          'Reminders for planned photos in DailyCapture app.', // Channel description
      importance: Importance.max, // High importance
      priority: Priority.high, // High priority
      showWhen: false, // Don't show timestamp
    );

    // Define the notification details for iOS
    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    // Combined notification details
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    // Schedule the notification
    // The ID should be unique for each notification. Using a hash of the date and payload.
    final int notificationId = scheduledDate.hashCode + payload.hashCode;

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      notificationId, // Unique ID for the notification
      'DailyCapture Reminder', // Notification title
      'Reminder: You planned a photo for today. Check your gallery!', // Notification body
      // Schedule for 8:00 AM on the specified date in the local timezone
      tz.TZDateTime(
        tz.local,
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        8, // Hour (8 AM)
        0, // Minute
      ),
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // For exact timing
      payload: payload, // Custom data to pass with the notification
    );
    debugPrint(
        'Notification scheduled for ${scheduledDate.toIso8601String()} with payload: $payload');
  }
}
