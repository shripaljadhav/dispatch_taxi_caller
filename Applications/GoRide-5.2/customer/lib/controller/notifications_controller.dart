import 'dart:developer';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/notification_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:get/get.dart';

class NotificationsController extends GetxController {
  final ApiService _apiService = ApiService.instance;

  RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  RxBool isLoading = false.obs;
  RxInt unreadCount = 0.obs;
  RxString selectedFilter = 'all'.obs; // 'all', 'unread', 'read'

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  /// Load notifications from API
  Future<void> loadNotifications() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get<List<NotificationModel>>(
        '/mobile/notifications/history',
        queryParams: {
          'per_page': '50',
        },
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
          }
          return <NotificationModel>[];
        },
      );

      if (response.success && response.data != null) {
        notifications.value = response.data!;
        _updateUnreadCount();
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to load notifications');
      }
    } catch (e) {
      log('Error loading notifications: $e');
      ShowToastDialog.showToast('Failed to load notifications');
    } finally {
      isLoading.value = false;
    }
  }

  /// Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      final response = await _apiService.put<Map<String, dynamic>>(
        '/mobile/notifications/$notificationId/read',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        // Update local state
        final index = notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          notifications[index] = NotificationModel(
            id: notifications[index].id,
            type: notifications[index].type,
            title: notifications[index].title,
            message: notifications[index].message,
            data: notifications[index].data,
            status: 'read',
            eventType: notifications[index].eventType,
            createdAt: notifications[index].createdAt,
            readAt: DateTime.now().toIso8601String(),
            isRead: true,
          );
          _updateUnreadCount();
        }
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to mark as read');
        return false;
      }
    } catch (e) {
      log('Error marking notification as read: $e');
      ShowToastDialog.showToast('Failed to mark as read');
      return false;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead() async {
    try {
      final response = await _apiService.post<Map<String, dynamic>>(
        '/mobile/notifications/mark-all-read',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        // Update all notifications to read
        notifications.value = notifications.map((n) {
          return NotificationModel(
            id: n.id,
            type: n.type,
            title: n.title,
            message: n.message,
            data: n.data,
            status: 'read',
            eventType: n.eventType,
            createdAt: n.createdAt,
            readAt: DateTime.now().toIso8601String(),
            isRead: true,
          );
        }).toList();
        _updateUnreadCount();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to mark all as read');
        return false;
      }
    } catch (e) {
      log('Error marking all as read: $e');
      ShowToastDialog.showToast('Failed to mark all as read');
      return false;
    }
  }

  /// Change filter
  void changeFilter(String filter) {
    selectedFilter.value = filter;
  }

  /// Get filtered notifications
  List<NotificationModel> getFilteredNotifications() {
    switch (selectedFilter.value) {
      case 'unread':
        return notifications.where((n) => n.isRead != true).toList();
      case 'read':
        return notifications.where((n) => n.isRead == true).toList();
      case 'all':
      default:
        return notifications;
    }
  }

  /// Update unread count
  void _updateUnreadCount() {
    unreadCount.value = notifications.where((n) => n.isRead != true).length;
  }
}










