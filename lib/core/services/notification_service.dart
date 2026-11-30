import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/storage_keys.dart';
import '../storage/local_cache.dart';

/// Handles Firebase Cloud Messaging permissions, token retrieval, and local
/// notification rendering without leaking tokens to logs.
class NotificationService {
  NotificationService({
    required LocalCache localCache,
    FirebaseMessaging? firebaseMessaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _localCache = localCache,
       _firebaseMessaging = firebaseMessaging,
       _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin();

  final LocalCache _localCache;
  final FirebaseMessaging? _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  bool _initialized = false;

  FirebaseMessaging? get _messaging {
    if (_firebaseMessaging != null) return _firebaseMessaging;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseMessaging.instance;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    final messaging = _messaging;
    if (messaging == null) return;

    try {
      await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      const androidInit = AndroidInitializationSettings(
        '@mipmap/launcher_icon',
      );
      const iosInit = DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      );
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      const channel = AndroidNotificationChannel(
        'krs_notifications',
        'KRS Notifications',
        description: 'Important notifications from KRS App',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );

      final androidImpl =
          _localNotifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      if (androidImpl != null) {
        await androidImpl.createNotificationChannel(channel);
      }

      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }
      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'NotificationService initialization skipped: ${e.runtimeType}',
        );
      }
    }
  }

  Future<void> initializeFcmAndCacheToken() async {
    final messaging = _messaging;
    if (messaging == null) return;
    try {
      final settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        final token = await messaging.getToken();
        if (token != null && token.isNotEmpty) {
          await _localCache.setString(StorageKeys.fcmToken, token);
        }
      }
    } catch (_) {
      // Non-fatal if FCM is unavailable.
    }
  }

  Future<String?> getToken() async {
    final messaging = _messaging;
    if (messaging == null) return null;
    try {
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _localCache.setString(StorageKeys.fcmToken, token);
      }
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (message.notification != null) {
      await _showLocalNotification(message);
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'krs_notifications',
      'KRS Notifications',
      channelDescription: 'Important notifications from KRS App',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/launcher_icon',
      color: Color(0xFFE5A122),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'KRS Notification',
      message.notification?.body ?? 'You have a new message',
      platformDetails,
      payload: message.data.toString(),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    if (kDebugMode) {
      debugPrint('Notification opened for type: ${message.data['type']}');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    if (kDebugMode && response.payload != null) {
      debugPrint('Local notification tapped');
    }
  }
}
