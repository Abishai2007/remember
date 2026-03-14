import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logging/logging.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final _log = Logger('NotificationService');
  static const REMINDER_ID = 0;
  static final NotificationService _instance = NotificationService._internal();
  late Future<void> _init;
  final _notification = FlutterLocalNotificationsPlugin();
  String? selectedNotificationPayload;
  Future<void>? _timezoneConfigFuture;

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal() {
    _init = _initWithRetry();
  }

  Future<void> init() => _init;

  Future<void> _initWithRetry() async {
    try {
      return await InitializationHelper.withRetry(
        () async {
          const AndroidInitializationSettings initializationSettingsAndroid =
              AndroidInitializationSettings('ic_appicon');
          const DarwinInitializationSettings initializationSettingsIOS =
              DarwinInitializationSettings();
          const DarwinInitializationSettings initializationSettingsMacOS =
              DarwinInitializationSettings();
          const InitializationSettings initializationSettings =
              InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
            macOS: initializationSettingsMacOS,
          );
          
          await _notification.initialize(settings: initializationSettings).timeout(
            TimeoutConstants.shortTimeout,
          );
        },
        'NotificationService initialization',
        timeout: TimeoutConstants.standardTimeout,
      );
    } catch (e) {
      _log.warning('Notification service initialization failed, notifications disabled: $e');
      // Graceful degradation - service continues to work without notifications
    }
  }

  Future<void> requestPermission() async {
    if (Platform.isIOS) {
      await _notification
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    } else if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notification.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidImplementation?.requestNotificationsPermission();
      await androidImplementation?.requestExactAlarmsPermission();
    } else if (Platform.isMacOS) {
      await _notification
          .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
  }

  Future<void> scheduleDailyReminder(int h, int m) async {
    // Ensure service is initialized before scheduling
    await _init;
    
    // Ensure timezone is configured before scheduling
    await _ensureTimezoneConfigured();

    final title = L10n.current.t8('Reminder.title');
    final message = L10n.current.t8('Reminder.message');
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
          'me.remem.app.channel.reminder', 'Remember Me Reminder',
          icon: 'ic_notification'),
    );
    await _notification.zonedSchedule(
        id: REMINDER_ID, title: title, body: message,
        scheduledDate: _nextInstanceOfTime(h, m), notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time);
  }

  Future<void> cancelDailyReminder() async {
    await _init;
    await _notification.cancel(id: REMINDER_ID);
  }

  Future<void> show() async {
    await _init;
    
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails('your channel id', 'your channel name',
            channelDescription: 'your channel description',
            importance: Importance.max,
            priority: Priority.high,
            ticker: 'ticker');
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await _notification.show(
        id: 0, title: 'plain title', body: 'plain body',
        notificationDetails: platformChannelSpecifics, payload: 'item x');
  }

  Future<void> scheduleInstantReminder() async {
    await _init;
    
    // Ensure timezone is configured before scheduling
    await _ensureTimezoneConfigured();

    await _notification.zonedSchedule(
        id: REMINDER_ID,
        title: 'scheduled title',
        body: 'scheduled body',
        scheduledDate: tz.TZDateTime.now(tz.local).add(const Duration(seconds: 15)),
        notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
                'your channel id', 'your channel name',
                channelDescription: 'your channel description')),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
  }

  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    await _init;
    return _notification.pendingNotificationRequests();
  }

  /// Ensures timezone is configured before use, lazy-loading it in the background
  Future<void> _ensureTimezoneConfigured() async {
    // Use existing future if already initializing/initialized
    _timezoneConfigFuture ??= _configureLocalTimeZone();
    return _timezoneConfigFuture!;
  }

  /// Configure timezone asynchronously without blocking the main thread
  Future<void> _configureLocalTimeZone() async {
    if (kIsWeb) {
      return; // No timezone configuration needed for web
    }

    try {
      // Run timezone initialization in a separate isolate or defer it
      await Future.delayed(Duration.zero); // Allow other tasks to run

      tz.initializeTimeZones();
      final TimezoneInfo timeZone = await FlutterTimezone.getLocalTimezone().timeout(
        TimeoutConstants.platformChannelTimeout,
        onTimeout: () {
          // Fallback to UTC if timezone detection fails
          return TimezoneInfo(identifier: 'UTC');
        },
      );
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
    } catch (e) {
      // Reset future to allow retries on subsequent calls
      _timezoneConfigFuture = null;
      rethrow;
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int h, int m) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, h, m);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
