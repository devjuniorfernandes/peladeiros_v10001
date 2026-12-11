import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../network/api_client.dart';

class FcmService {
  FcmService({
    required ApiClient apiClient,
    required void Function(String route) onDeepLinkRoute,
  })  : _apiClient = apiClient,
        _onDeepLinkRoute = onDeepLinkRoute;

  final ApiClient _apiClient;
  final void Function(String route) _onDeepLinkRoute;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (response) {
        final route = response.payload;
        if (route != null && route.startsWith('/')) {
          _onDeepLinkRoute(route);
        }
      },
    );

    final token = await messaging.getToken();
    if (token != null) {
      await _registerToken(token);
    }

    messaging.onTokenRefresh.listen(_registerToken);

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      final route = message.data['route']?.toString();
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'peladeiros_alerts',
            'Alertas Peladeiros',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: route,
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final route = message.data['route']?.toString();
      if (route != null && route.startsWith('/')) {
        _onDeepLinkRoute(route);
      }
    });

    final initialMessage = await messaging.getInitialMessage();
    final initialRoute = initialMessage?.data['route']?.toString();
    if (initialRoute != null && initialRoute.startsWith('/')) {
      _onDeepLinkRoute(initialRoute);
    }
  }

  Future<String?> currentToken() => FirebaseMessaging.instance.getToken();

  Future<void> _registerToken(String token) async {
    final platform = Platform.isIOS ? 'ios' : 'android';
    try {
      await _apiClient.post(
        '/devices/fcm-token',
        data: {'fcm_token': token, 'platform': platform},
      );
    } catch (_) {
      // Silently retried on next launch or token refresh
    }
  }
}
