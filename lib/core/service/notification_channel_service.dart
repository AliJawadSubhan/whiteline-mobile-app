import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationChannelService {
  NotificationChannelService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// MUST match the value in AndroidManifest.xml:
  ///   com.google.firebase.messaging.default_notification_channel_id
  static const String channelId = 'high_importance_channel';
  static const String channelName = 'Ride Alerts';
  static const String channelDescription =
      'Notifications for ride assignments and updates.';

  /// Call this once, before runApp() or immediately after Firebase.initializeApp().
  static Future<void> init() async {
    // ── Android ─────────────────────────────────────────────
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high, // ← THIS makes the banner appear
      playSound: true,
      // sound: RawResourceAndroidNotificationSound('notif'),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // ── iOS (foreground display options) ────────────────────
    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
      iOS: darwinSettings,
    );

    await _plugin.initialize(settings: initSettings);
  }

  /// Expose the plugin if you want to show local notifications
  /// (e.g. from FirebaseMessaging.onMessage while the app is in foreground).
  static FlutterLocalNotificationsPlugin get plugin => _plugin;
}
