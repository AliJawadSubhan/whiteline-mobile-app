import 'dart:developer';

import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/core/service/booking_navigation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log('Background notification received');
  log('Message ID: ${message.messageId}');
  log('Data: ${message.data}');
}

class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final FirebaseMessagingService instance = FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Initialize FCM
  Future<void> initialize() async {
    // Request notification permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    log('Notification permission: ${settings.authorizationStatus}');

    // Get FCM token
    await getFCMToken();

    // Listen for token refresh
    _messaging.onTokenRefresh.listen(
      (newToken) {
        log('FCM Token refreshed: $newToken');

        // TODO:
        // Send the new token to your Laravel/backend API
      },
      onError: (error) {
        log('FCM Token refresh error: $error');
      },
    );

    // Foreground notification
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // User taps notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpened);

    // Check if app was opened from a terminated state
    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      _handleNotificationOpened(initialMessage);
    }
  }

  /// Get current FCM token
  Future<String?> getFCMToken() async {
    try {
      final token = await _messaging.getToken();

      log('====================================');
      log('FCM TOKEN:');
      log(token ?? 'NULL');
      PrefsManager().saveString(PrefsManager.fcmToken, token ?? '');
      log('====================================');

      return token;
    } catch (e) {
      log('Error getting FCM token: $e');
      return null;
    }
  }

  /// Foreground notification handler
  void _handleForegroundMessage(RemoteMessage message) {
    log('Foreground notification received');

    log('Message ID: ${message.messageId}');
    log('Title: ${message.notification?.title}');
    log('Body: ${message.notification?.body}');
    log('Data: ${message.data}');
  }

  /// Notification clicked/opened
  void _handleNotificationOpened(RemoteMessage message) {
    log('Notification opened');

    log('Message ID: ${message.messageId}');
    log('Data: ${message.data}');

    BookingNavigation.openFromPush(message.data);
  }
}
