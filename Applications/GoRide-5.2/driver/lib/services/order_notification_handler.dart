import 'dart:convert';
import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/api/order_api_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/widget/new_ride_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Centralized handler for new ride order notifications
/// Follows best practices - only shows bottom sheet when driver taps notification
class OrderNotificationHandler {
  static final OrderNotificationHandler _instance = OrderNotificationHandler._internal();
  factory OrderNotificationHandler() => _instance;
  OrderNotificationHandler._internal();

  // Track if bottom sheet is currently showing to prevent duplicates
  bool _isBottomSheetShowing = false;

  /// Handle new order notification data and show bottom sheet
  /// This should ONLY be called when:
  /// 1. Driver taps the notification (onMessageOpenedApp or getInitialMessage)
  /// 2. NOT called from polling or onMessage (foreground notification)
  Future<void> handleNewOrderNotification(
    BuildContext context,
    Map<String, dynamic> notificationData,
  ) async {
    if (_isBottomSheetShowing) {
      log('⚠️  [OrderNotificationHandler] Bottom sheet already showing, ignoring');
      return;
    }

    try {
      log('🔔 [OrderNotificationHandler] Processing new order notification');
      log('📦 [OrderNotificationHandler] Data: $notificationData');

      // Extract order data from notification payload
      final String? orderId = notificationData['order_id']?.toString();
      
      if (orderId == null || orderId.isEmpty) {
        log('❌ [OrderNotificationHandler] Missing order_id in notification');
        return;
      }

      // Convert notification data to order format
      // Backend sends: order_id, firebase_order_id, order_number, source_location, destination_location, distance, final_rate
      // We need to convert this to OrderModel format
      
      // Decode customer JSON string if it exists (FCM sends it as JSON-encoded string)
      dynamic customerData;
      if (notificationData['customer'] != null) {
        if (notificationData['customer'] is String) {
          try {
            customerData = jsonDecode(notificationData['customer']);
            log('✅ [OrderNotificationHandler] Decoded customer data from JSON string');
          } catch (e) {
            log('⚠️  [OrderNotificationHandler] Failed to decode customer JSON: $e');
            customerData = notificationData['customer'];
          }
        } else {
          customerData = notificationData['customer'];
        }
      }
      
      final orderJson = <String, dynamic>{
        'id': orderId,
        'firebase_id': notificationData['firebase_order_id']?.toString(),
        'order_id': notificationData['order_number']?.toString(),
        'source_location_name': notificationData['source_location']?.toString(),
        'destination_location_name': notificationData['destination_location']?.toString(),
        'distance': notificationData['distance']?.toString(),
        'final_rate': notificationData['final_rate']?.toString(),
        'offer_rate': notificationData['final_rate']?.toString(),
        'status': 'Ride Placed',
        // Customer data (decoded from JSON string if needed)
        'customer': customerData,
        'pickup_distance_text': notificationData['pickup_distance_text']?.toString(),
        'ride_distance_text': notificationData['ride_distance_text']?.toString(),
      };

      log('🔄 [OrderNotificationHandler] Converting to OrderModel');
      final OrderModel? order = OrderApiModel.fromApiJson(orderJson);

      if (order == null) {
        log('❌ [OrderNotificationHandler] Failed to convert order data');
        return;
      }

      log('✅ [OrderNotificationHandler] Order converted successfully, showing bottom sheet');
      _showOrderBottomSheet(context, order, notificationData);

    } catch (e, stackTrace) {
      log('❌ [OrderNotificationHandler] Error handling notification: $e');
      log('Stack trace: $stackTrace');
    }
  }

  /// Show the new ride bottom sheet
  void _showOrderBottomSheet(
    BuildContext context,
    OrderModel order,
    Map<String, dynamic> rawData,
  ) {
    if (!Get.context!.mounted) {
      log('⚠️  [OrderNotificationHandler] Context not mounted');
      return;
    }

    // Decode customer JSON string if it's a string (from FCM payload)
    Map<String, dynamic>? customerData;
    if (rawData['customer'] != null) {
      if (rawData['customer'] is String) {
        try {
          customerData = jsonDecode(rawData['customer']) as Map<String, dynamic>;
          log('✅ [OrderNotificationHandler] Decoded customer JSON string');
        } catch (e) {
          log('⚠️  [OrderNotificationHandler] Failed to decode customer JSON: $e');
          customerData = null;
        }
      } else if (rawData['customer'] is Map) {
        customerData = rawData['customer'] as Map<String, dynamic>;
      }
    }

    _isBottomSheetShowing = true;

    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => NewRideBottomSheet(
        order: order,
        onAccept: (o) async {
          _isBottomSheetShowing = false;
          await _acceptOrder(o);
        },
        onReject: (o) async {
          _isBottomSheetShowing = false;
          await _rejectOrder(o);
        },
      ),
    ).then((_) {
      _isBottomSheetShowing = false;
    });
  }

  /// Accept order via API and update Firebase
  Future<void> _acceptOrder(OrderModel order) async {
    try {
      log('✅ [OrderNotificationHandler] Accepting order ${order.id}');
      
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/orders/${order.id}/accept',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        log('✅ [OrderNotificationHandler] Order accepted successfully via API');
        ShowToastDialog.showToast('Ride accepted! Navigate to pickup'.tr);
        
        // Update order status via API
        try {
          final driverId = await ApiService.instance.getUserId();
          if (driverId != null) {
            await ApiRepository().updateOrder(
              order.id.toString(),
              {
                'status': 'Ride Active',
                'driver_id': driverId,
              },
            );
            log('✅ [OrderNotificationHandler] Order updated via API');
          }
        } catch (e) {
          log('⚠️  [OrderNotificationHandler] API update warning: $e');
          // Don't fail the whole flow if API update fails
        }
      } else {
        log('❌ [OrderNotificationHandler] Failed to accept order: ${response.message}');
        ShowToastDialog.showToast('Failed to accept: ${response.message}'.tr);
      }
    } catch (e, stackTrace) {
      log('❌ [OrderNotificationHandler] Error accepting order: $e');
      log('Stack trace: $stackTrace');
      ShowToastDialog.showToast('Error accepting ride: ${e.toString()}'.tr);
    }
  }

  /// Reject order via API
  Future<void> _rejectOrder(OrderModel order) async {
    try {
      log('⚠️  [OrderNotificationHandler] Rejecting order ${order.id}');
      
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/orders/${order.id}/reject',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        log('✅ [OrderNotificationHandler] Order rejected successfully');
        ShowToastDialog.showToast('Ride rejected'.tr);
      } else {
        log('❌ [OrderNotificationHandler] Failed to reject order: ${response.message}');
      }
    } catch (e, stackTrace) {
      log('❌ [OrderNotificationHandler] Error rejecting order: $e');
      log('Stack trace: $stackTrace');
    }
  }

  /// Check if bottom sheet is currently showing
  bool get isShowing => _isBottomSheetShowing;

  /// Reset showing state (use carefully)
  void reset() {
    _isBottomSheetShowing = false;
  }
}

