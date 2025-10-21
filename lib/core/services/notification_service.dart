import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'api_service.dart';

/// 🔔 Push Notification Service - Firebase Cloud Messaging
class NotificationService {
  final ApiService _apiService;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  
  FirebaseMessaging? _firebaseMessaging;
  String? _fcmToken;

  NotificationService(this._apiService);

  /// Initialize notifications
  Future<void> initialize() async {
    try {
      // Initialize Firebase
      await Firebase.initializeApp();
      _firebaseMessaging = FirebaseMessaging.instance;

      // Request permission
      final settings = await _firebaseMessaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ Push notification permission granted');
        await _setupFCM();
      } else {
        print('❌ Push notification permission denied');
      }

      // Initialize local notifications
      await _initializeLocalNotifications();
    } catch (e) {
      print('⚠️ Firebase not configured: $e');
      print('💡 To enable push notifications, follow FEATURES_ROADMAP.md');
      // App still works without Firebase
    }
  }

  /// Setup FCM
  Future<void> _setupFCM() async {
    try {
      // Get FCM token
      _fcmToken = await _firebaseMessaging!.getToken();
      print('📱 FCM Token: $_fcmToken');

      if (_fcmToken != null) {
        // Send token to backend
        await _apiService.post('/users/fcm-token', {
          'token': _fcmToken,
        });
      }

      // Handle token refresh
      _firebaseMessaging!.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        _apiService.post('/users/fcm-token', {'token': newToken});
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

      // Handle notification tap (app opened from notification)
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
    } catch (e) {
      print('❌ FCM setup error: $e');
    }
  }

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      'zingo_messages',
      'Messages',
      description: 'New message notifications',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  /// Handle foreground message
  void _handleForegroundMessage(RemoteMessage message) {
    print('📬 Foreground message: ${message.notification?.title}');
    _showLocalNotification(message);
  }

  /// Handle background message (must be top-level function)
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    print('📬 Background message: ${message.notification?.title}');
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    print('👆 Notification tapped: ${message.data}');
    // Navigate to chat screen
    // TODO: Add navigation logic
  }

  /// Handle local notification tap
  void _onNotificationTap(NotificationResponse response) {
    print('👆 Local notification tapped');
    // TODO: Add navigation logic
  }

  /// Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'zingo_messages',
      'Messages',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF00FF88), // Neon green!
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'New Message',
      message.notification?.body ?? '',
      details,
      payload: message.data.toString(),
    );
  }

  /// Show custom local notification (for in-app events)
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'zingo_messages',
      'Messages',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF00FF88),
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecond,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Get FCM token
  String? get fcmToken => _fcmToken;

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _localNotifications.cancelAll();
  }
}
