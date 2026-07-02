import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    // Initialize Timezone
    tz.initializeTimeZones();
    try {
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      // Fallback if local timezone lookup fails
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // Android Settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS Settings
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification click if needed
      },
    );

    _isInitialized = true;
  }

  Future<bool> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    bool? androidPermissionGranted = false;
    if (androidImplementation != null) {
      androidPermissionGranted = await androidImplementation
          .requestNotificationsPermission();
      try {
        await androidImplementation.requestExactAlarmsPermission();
      } catch (_) {}
    }

    final iosImplementation = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    bool? iosPermissionGranted = false;
    if (iosImplementation != null) {
      iosPermissionGranted = await iosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    return (androidPermissionGranted ?? false) ||
        (iosPermissionGranted ?? false);
  }

  int _getNotificationId(String docId) {
    return docId.hashCode & 0x7FFFFFFF;
  }

  Future<void> syncNotifications(List<Map<String, String>> followUps) async {
    await init();

    // 1. Get all pending scheduled notifications
    final pendingRequests = await _flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    final Set<int> activeNotificationIds = {};

    // 2. Schedule or update notifications for active pending followups
    for (final f in followUps) {
      final id = f['id'];
      final status = f['status'];
      final dateStr = f['date'] ?? '';
      final customerName = f['customerName'] ?? 'Customer';
      final comments = f['comments'] ?? '';

      if (id == null) continue;
      final notificationId = _getNotificationId(id);

      if (status == 'Completed') {
        await cancelNotification(id);
      } else {
        // Parse date string
        final dueDate = _parseDateString(dateStr);
        if (dueDate == null) continue;

        activeNotificationIds.add(notificationId);
        await scheduleFollowUpNotification(
          id: id,
          customerName: customerName,
          comments: comments,
          dueDate: dueDate,
        );
      }
    }

    // 3. Cancel any pending notifications that are no longer in the active list (deleted)
    for (final request in pendingRequests) {
      if (!activeNotificationIds.contains(request.id)) {
        await _flutterLocalNotificationsPlugin.cancel(request.id);
      }
    }
  }

  DateTime? _parseDateString(String dateStr) {
    try {
      final parts = dateStr.trim().split(' ');
      if (parts.length < 3) return null;
      final day = int.tryParse(parts[0]) ?? 1;
      final monthStr = parts[1];
      final year = int.tryParse(parts[2]) ?? 2026;

      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final month = months.indexOf(monthStr) + 1;
      if (month <= 0) return null;
      return DateTime(year, month, day);
    } catch (e) {
      return null;
    }
  }

  Future<void> scheduleFollowUpNotification({
    required String id,
    required String customerName,
    required String comments,
    required DateTime dueDate,
  }) async {
    await init(); // Ensure initialized

    final notificationId = _getNotificationId(id);

    // Cancel any existing notification for this ID
    await cancelNotification(id);

    // Determine the scheduled time. We default to 9:00 AM on the due date.
    var scheduledDateTime = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
      9,
      0,
    );

    final now = DateTime.now();

    if (scheduledDateTime.isBefore(now)) {
      // If the due date is today and it's already past 9:00 AM, schedule it for 2 minutes from now.
      if (dueDate.year == now.year &&
          dueDate.month == now.month &&
          dueDate.day == now.day) {
        scheduledDateTime = now.add(const Duration(minutes: 2));
      } else {
        // Entirely in the past, don't schedule
        return;
      }
    }

    final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(
      scheduledDateTime,
      tz.local,
    );

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'followups_channel',
          'Follow-ups',
          channelDescription: 'Notifications for follow-up reminders',
          importance: Importance.max,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Dynamically check if exact alarms are permitted to prevent PlatformException
    AndroidScheduleMode scheduleMode =
        AndroidScheduleMode.inexactAllowWhileIdle;
    try {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      if (androidImplementation != null) {
        final bool? canScheduleExact = await androidImplementation
            .canScheduleExactNotifications();
        if (canScheduleExact == true) {
          scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
        }
      }
    } catch (_) {
      // Fallback to inexact
    }

    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        notificationId,
        'Follow-up Due: $customerName',
        comments.isNotEmpty
            ? comments
            : 'You have a follow-up scheduled for today.',
        tzScheduledDate,
        platformDetails,
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // Fail silently
    }
  }

  Future<void> cancelNotification(String id) async {
    await init();
    await _flutterLocalNotificationsPlugin.cancel(_getNotificationId(id));
  }
}
