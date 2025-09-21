import 'dio_client.dart';
import '../models/notification.dart';

class NotificationApiService {
  static final NotificationApiService _instance = NotificationApiService._internal();
  factory NotificationApiService() => _instance;
  NotificationApiService._internal();

  Future<List<NotificationModel>> getUserNotifications({int limit = 50, int offset = 0}) async {
    try {
      final response = await DioClient.instance.get(
        '/notifications/user-notifications',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.data['data'] != null) {
        return (response.data['data'] as List)
            .map((json) => NotificationModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
            return [];
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    try {
      await DioClient.instance.post(
        '/notifications/mark-read',
        data: {
          'notificationId': notificationId,
        },
      );
    } catch (e) {
          }
  }

  Future<void> markAllNotificationsAsRead() async {
    try {
      await DioClient.instance.post('/notifications/mark-all-read');
    } catch (e) {
          }
  }

  Future<int> getUnreadNotificationCount() async {
    try {
      final response = await DioClient.instance.get('/notifications/unread-count');
      return response.data['count'] ?? 0;
    } catch (e) {
            return 0;
    }
  }

  Future<NotificationSettings> getNotificationSettings() async {
    try {
      final response = await DioClient.instance.get('/notifications/settings');
      return NotificationSettings.fromJson(response.data['data'] ?? {});
    } catch (e) {
            return NotificationSettings(); // Return default settings
    }
  }

  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    try {
      await DioClient.instance.post(
        '/notifications/settings',
        data: settings.toJson(),
      );
    } catch (e) {
          }
  }

  Future<void> storeFCMToken(String token, String deviceType,int userid) async {
    try {
      await DioClient.instance.post(
        '/notifications/store-token',
        data: {
          'userId':userid,
          'fcmToken': token,
          'deviceType': deviceType,
        },
      );
    } catch (e) {
          }
  }

  Future<void> removeFCMToken() async {
    try {
      await DioClient.instance.post('/notifications/remove-token');
    } catch (e) {
          }
  }
} 