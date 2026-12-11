import 'package:fintrack_app/debug_log.dart';
import 'package:fintrack_app/main.dart';
import 'package:fintrack_app/services/notification_settings_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseApi {
  FirebaseApi._();
  static final FirebaseApi instance = FirebaseApi._();

  final _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _listenersRegistered = false;
  bool _tokenRefreshListening = false;
  bool _localReady = false;
  static const _androidChannelId = 'fundelyn_push';

  Future<void> _ensureLocalNotifications() async {
    if (_localReady) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _local.initialize(
      const InitializationSettings(android: android, iOS: darwin, macOS: darwin),
    );
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _androidChannelId,
              'Fundelyn alerts',
              description: 'Budget reminders and daily check-ins',
              importance: Importance.high,
            ),
          );
    }
    _localReady = true;
  }

  /// Call once at startup: listeners + optional permission/token registration.
  Future<void> initialize() async {
    await _ensureLocalNotifications();
    await initPushNotification();
    await refreshRegistrationFromPreferences();
  }

  Future<void> refreshRegistrationFromPreferences() async {
    final prefs = await NotificationSettingsService.instance.loadPreferences();
    if (!prefs.masterEnabled) {
      appLog('FCM: notifications disabled in app — skipping token registration');
      await NotificationSettingsService.instance.syncToFirestore();
      return;
    }
    await initNotifications(requestPermission: true);
  }

  Future<void> initNotifications({bool requestPermission = true}) async {
    final prefs = await NotificationSettingsService.instance.loadPreferences();
    if (!prefs.masterEnabled) return;

    if (requestPermission) {
      appLog('FCM: requesting notification permission');
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      appLog(
        'FCM: permission status=${settings.authorizationStatus}, '
        'alert=${settings.alert}, badge=${settings.badge}',
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return;
      }

      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS)) {
        final ios = _local.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        await ios?.requestPermissions(alert: true, badge: true, sound: true);
      }
    } else {
      appLog('FCM: skipping permission prompt');
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      appLog('FCM: waiting for APNS token (iOS)');
      final apnsToken = await _waitForApnsToken(
        maxAttempts: kDebugMode ? 3 : 20,
      );
      if (apnsToken == null) {
        appLog(
          'FCM: APNS token not available (simulator or push not configured)',
        );
        return;
      }
      appLog('FCM: APNS token received (${apnsToken.length} chars)');
    }

    try {
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        appLog('FCM: device token saved (${token.length} chars)');
        await NotificationSettingsService.instance.syncToFirestore(
          fcmToken: token,
        );
      }
    } on FirebaseException catch (e, st) {
      if (e.code == 'apns-token-not-set') {
        appLog('FCM: getToken skipped', error: e.message);
      } else {
        appLog('FCM: getToken failed', error: e, stackTrace: st);
      }
    }

    _listenForTokenRefresh();
  }

  void _listenForTokenRefresh() {
    if (_tokenRefreshListening) return;
    _tokenRefreshListening = true;
    _firebaseMessaging.onTokenRefresh.listen((token) async {
      appLog('FCM: token refreshed');
      await NotificationSettingsService.instance.syncToFirestore(fcmToken: token);
    });
  }

  Future<void> disablePushInApp() async {
    try {
      await _firebaseMessaging.deleteToken();
    } catch (e, st) {
      appLog('FCM: deleteToken failed', error: e, stackTrace: st);
    }
    await NotificationSettingsService.instance.clearTokenInFirestore();
  }

  Future<String?> _waitForApnsToken({int maxAttempts = 20}) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final token = await _firebaseMessaging.getAPNSToken();
      if (token != null) {
        appLog('FCM: APNS ready after attempt ${attempt + 1}/$maxAttempts');
        return token;
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
    appLog('FCM: APNS not ready after $maxAttempts attempts');
    return null;
  }

  void handleMessage(RemoteMessage? message) {
    if (message == null) return;
    appLog(
      'FCM: opened notification '
      'title=${message.notification?.title} '
      'data=${message.data}',
    );

    navigatorkey.currentState?.pushNamed(
      '/notification_screen',
      arguments: message,
    );
  }

  Future<void> initPushNotification() async {
    if (_listenersRegistered) return;
    _listenersRegistered = true;
    appLog('FCM: registering push listeners');

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        appLog('FCM: app opened from terminated state via notification');
      }
      handleMessage(message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);
    FirebaseMessaging.onMessage.listen((message) async {
      appLog(
        'FCM: foreground message title=${message.notification?.title}',
      );
      await _showForegroundNotification(message);
    });
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _ensureLocalNotifications();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannelId,
        'Fundelyn alerts',
        channelDescription: 'Budget reminders and daily check-ins',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _local.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
    );
  }
}