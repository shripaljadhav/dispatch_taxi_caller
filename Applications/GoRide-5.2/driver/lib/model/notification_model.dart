/// Notification model matching backend API response
class NotificationModel {
  final String? id;
  final String? type;
  final String? title;
  final String? message;
  final Map<String, dynamic>? data;
  final String? status;
  final String? eventType;
  final String? createdAt;
  final String? readAt;
  final bool? isRead;

  NotificationModel({
    this.id,
    this.type,
    this.title,
    this.message,
    this.data,
    this.status,
    this.eventType,
    this.createdAt,
    this.readAt,
    this.isRead,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString(),
      type: json['type'],
      title: json['title'],
      message: json['message'],
      data: json['data'] is Map ? json['data'] as Map<String, dynamic> : null,
      status: json['status'],
      eventType: json['event_type'] ?? json['eventType'],
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString(),
      readAt: json['read_at']?.toString() ?? json['readAt']?.toString(),
      isRead: json['is_read'] ?? json['read_at'] != null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'message': message,
      'data': data,
      'status': status,
      'event_type': eventType,
      'created_at': createdAt,
      'read_at': readAt,
      'is_read': isRead,
    };
  }

  /// Get notification icon based on type
  String getIcon() {
    switch (type?.toLowerCase()) {
      case 'order':
      case 'ride':
        return '🚗';
      case 'payment':
        return '💳';
      case 'chat':
        return '💬';
      case 'promotion':
        return '🎁';
      case 'system':
        return '⚙️';
      default:
        return '🔔';
    }
  }
}










