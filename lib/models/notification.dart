class NotificationModel {
  final int id;
  final String title;
  final String body;
  final String type;
  final int? relatedId;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.relatedId,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['notification_id'] ?? json['id'] ?? 0,
      title: json['title'] ?? '',
      body: json['message'] ?? json['body'] ?? '',
      type: json['type'] ?? '',
      relatedId: json['related_id'] ?? json['relatedId'],
      isRead: json['is_read'] == 1 || json['isRead'] == true,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_id': id,
      'title': title,
      'body': body,
      'type': type,
      'related_id': relatedId,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class NotificationSettings {
  final bool orderNotifications;
  final bool promotionNotifications;
  final bool deliveryNotifications;
  final bool reviewNotifications;
  final bool systemNotifications;

  NotificationSettings({
    this.orderNotifications = true,
    this.promotionNotifications = true,
    this.deliveryNotifications = true,
    this.reviewNotifications = true,
    this.systemNotifications = true,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      orderNotifications: json['order_notifications'] ?? true,
      promotionNotifications: json['promotion_notifications'] ?? true,
      deliveryNotifications: json['delivery_notifications'] ?? true,
      reviewNotifications: json['review_notifications'] ?? true,
      systemNotifications: json['system_notifications'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order_notifications': orderNotifications,
      'promotion_notifications': promotionNotifications,
      'delivery_notifications': deliveryNotifications,
      'review_notifications': reviewNotifications,
      'system_notifications': systemNotifications,
    };
  }
} 