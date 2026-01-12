import 'package:customer/constant/constant.dart';
import 'package:customer/controller/notifications_controller.dart';
import 'package:customer/model/notification_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<NotificationsController>(
      init: NotificationsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            title: Text(
              'Notifications'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            actions: [
              if (controller.unreadCount.value > 0)
                IconButton(
                  icon: Stack(
                    children: [
                      const Icon(Icons.done_all, color: Colors.white),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            controller.unreadCount.value > 9 ? '9+' : controller.unreadCount.value.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  onPressed: () => _showMarkAllReadDialog(context, controller),
                ),
            ],
          ),
          body: controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.background,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Filter Chips
                      _buildFilterChips(context, controller),
                      
                      // Notifications List
                      Expanded(
                        child: controller.getFilteredNotifications().isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No notifications'.tr,
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      controller.selectedFilter.value == 'unread'
                                          ? 'All notifications are read'.tr
                                          : 'You\'re all caught up!'.tr,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: () => controller.loadNotifications(),
                                child: ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: controller.getFilteredNotifications().length,
                                  itemBuilder: (context, index) {
                                    final notification = controller.getFilteredNotifications()[index];
                                    return _buildNotificationCard(context, controller, notification);
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildFilterChips(BuildContext context, NotificationsController controller) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip(context, controller, 'all', 'All'.tr),
          _buildFilterChip(context, controller, 'unread', 'Unread'.tr),
          _buildFilterChip(context, controller, 'read', 'Read'.tr),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, NotificationsController controller, String value, String label) {
    final isSelected = controller.selectedFilter.value == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) => controller.changeFilter(value),
        selectedColor: AppColors.primary,
        labelStyle: GoogleFonts.poppins(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationsController controller,
    NotificationModel notification,
  ) {
    final isRead = notification.isRead == true;
    final date = notification.createdAt != null
        ? DateTime.tryParse(notification.createdAt!)
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isRead ? Colors.white : Colors.blue[50],
      child: InkWell(
        onTap: () async {
          if (!isRead) {
            await controller.markAsRead(notification.id!);
          }
          _handleNotificationTap(context, notification);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    notification.getIcon(),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title ?? 'Notification'.tr,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: isRead ? FontWeight.w500 : FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (date != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _formatDate(date),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now'.tr;
        }
        return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago'.tr;
      }
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago'.tr;
    } else if (difference.inDays == 1) {
      return 'Yesterday'.tr;
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago'.tr;
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  void _handleNotificationTap(BuildContext context, NotificationModel notification) {
    // Handle navigation based on notification type/data
    final data = notification.data;
    if (data != null) {
      if (data['type'] == 'chat') {
        // Navigate to chat
        // Get.to(() => ChatScreen(...));
      } else if (data['type'] == 'order' || data['type'] == 'city_order_complete') {
        // Navigate to order details
        // Get.to(() => OrderDetailsScreen(orderId: data['orderId']));
      } else if (data['type'] == 'intercity_order_complete') {
        // Navigate to intercity order details
        // Get.to(() => IntercityOrderDetailsScreen(orderId: data['orderId']));
      }
    }
  }

  void _showMarkAllReadDialog(BuildContext context, NotificationsController controller) {
    Get.dialog(
      AlertDialog(
        title: Text('Mark all as read?'.tr),
        content: Text('This will mark all ${controller.unreadCount.value} unread notifications as read.'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await controller.markAllAsRead();
            },
            child: Text('Mark all as read'.tr),
          ),
        ],
      ),
    );
  }
}










