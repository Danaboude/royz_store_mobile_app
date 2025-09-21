import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dio_client.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Global navigator key for navigation from notifications
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Notification channel for Android
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  Future<void> initialize() async {
    try {
      // Request permission for iOS
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

            // Initialize local notifications
      await _initializeLocalNotifications();

      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Handle notification tap when app is terminated
      RemoteMessage? initialMessage = await _firebaseMessaging
          .getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }

      // Get FCM token and send to server
      await _getAndSendFCMToken();

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen(_sendFCMTokenToServer);
    } catch (e) {
          }
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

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

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create notification channel for Android
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _getAndSendFCMToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
                await _sendFCMTokenToServer(token);
      }
    } catch (e) {
          }
  }

  Future<void> _sendFCMTokenToServer(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userdata = prefs.getString('user_data');
      userdata ??= prefs.getString('vendor_user_data');
      final userToken = prefs.getString('user_token');
      var userData;
      if (userdata != null && userToken != null && userToken.isNotEmpty) {
        userData = jsonDecode(userdata);
        // If userData is a String (bad storage), decode again
        if (userData is String) {
          userData = jsonDecode(userData);
        }
                // Extract userId robustly
        final userId = userData['id'] ?? userData['user_id'] ?? userData['vendor_id'];
                // Ensure Authorization header is set
        DioClient.setToken(userToken);
        await DioClient.instance.post(
          '/notifications/store-token',
          data: {
            'userId': userId,
            'fcmToken': token,
            'deviceType': _getDeviceType(),
          },
        );
              } else {
              }
    } catch (e) {
          }
  }

  String _getDeviceType() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'android';
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return 'ios';
    } else {
      return 'web';
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
            if (message.notification != null) {
            _showLocalNotification(message);
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
        _handleNotificationData(message.data);
  }

  void _onNotificationTap(NotificationResponse response) {
        if (response.payload != null) {
      Map<String, dynamic> data = json.decode(response.payload!);
      _handleNotificationData(data);
    }
  }

  void _handleNotificationData(Map<String, dynamic> data) {
    // Handle different notification types
    String? type = data['type'];
    String? relatedId = data['related_id'];

    switch (type) {
      case 'order':
        // Navigate to order details
        _navigateToOrder(relatedId);
        break;
      case 'promotion':
        // Navigate to promotions
        _navigateToPromotions();
        break;
      case 'delivery':
        // Navigate to delivery tracking
        _navigateToDelivery(relatedId);
        break;
      case 'review':
        // Navigate to product reviews
        _navigateToReviews(relatedId);
        break;
      case 'product':
        // Navigate to product details
        _navigateToProduct(relatedId);
        break;
      case 'category':
        // Navigate to category
        _navigateToCategory(relatedId);
        break;
      default:
        // Default navigation or show message
        _showDefaultNotification(data);
        break;
    }
  }

  void _navigateToOrder(String? orderId) {
    if (navigatorKey.currentState != null && orderId != null) {
      navigatorKey.currentState!.pushNamed(
        '/order-details',
        arguments: orderId,
      );
    }
      }

  void _navigateToPromotions() {
    if (navigatorKey.currentState != null) {
      navigatorKey.currentState!.pushNamed('/promotions');
    }
      }

  void _navigateToDelivery(String? deliveryId) {
    if (navigatorKey.currentState != null && deliveryId != null) {
      navigatorKey.currentState!.pushNamed(
        '/delivery-tracking',
        arguments: deliveryId,
      );
    }
      }

  void _navigateToReviews(String? productId) {
    if (navigatorKey.currentState != null && productId != null) {
      navigatorKey.currentState!.pushNamed(
        '/product-reviews',
        arguments: productId,
      );
    }
      }

  void _navigateToProduct(String? productId) {
    if (navigatorKey.currentState != null && productId != null) {
      navigatorKey.currentState!.pushNamed(
        '/product-details',
        arguments: productId,
      );
    }
      }

  void _navigateToCategory(String? categoryId) {
    if (navigatorKey.currentState != null && categoryId != null) {
      navigatorKey.currentState!.pushNamed('/category', arguments: categoryId);
    }
      }

  void _showDefaultNotification(Map<String, dynamic> data) {
    if (navigatorKey.currentState != null) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text(data['message'] ?? 'New notification received'),
          duration: Duration(seconds: 3),
        ),
      );
    }
      }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: false,
        );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      platformChannelSpecifics,
      payload: json.encode(message.data),
    );
  }

  Future<void> removeFCMToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId != null) {
        await DioClient.instance.post('/notifications/remove-token', data: {});
              }
    } catch (e) {
          }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
          } catch (e) {
          }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
          } catch (e) {
          }
  }

  // Subscribe to promotion notifications
  Future<void> subscribeToPromotions() async {
    await subscribeToTopic('promotions');
    await subscribeToTopic('general');
  }

  // Subscribe to user-specific notifications
  Future<void> subscribeToUserNotifications(String userId) async {
    await subscribeToTopic('user_$userId');
  }

  // Subscribe to category notifications
  Future<void> subscribeToCategory(String categoryId) async {
    await subscribeToTopic('category_$categoryId');
  }
}

// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized
  // await Firebase.initializeApp();

      if (message.notification != null) {
      }
}
