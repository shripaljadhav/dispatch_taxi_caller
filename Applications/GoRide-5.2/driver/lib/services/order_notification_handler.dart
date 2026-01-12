import 'dart:convert';
import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/model/api/order_api_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/order_polling_service.dart';
import 'package:driver/widget/new_ride_bottom_sheet.dart';
import 'package:driver/controller/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Centralized handler for new ride order notifications
/// Shows bottom sheet automatically when notification arrives in foreground
/// Also handles when driver taps notification (onMessageOpenedApp or getInitialMessage)
class OrderNotificationHandler {
  static final OrderNotificationHandler _instance = OrderNotificationHandler._internal();
  factory OrderNotificationHandler() => _instance;
  OrderNotificationHandler._internal();

  // Track if bottom sheet is currently showing to prevent duplicates
  bool _isBottomSheetShowing = false;

  /// Handle new order notification data and show bottom sheet
  /// Can be called from:
  /// 1. Foreground notification (onMessage) - auto-shows bottom sheet
  /// 2. Driver taps the notification (onMessageOpenedApp or getInitialMessage)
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
      
      // Extract customer_id from customer data if available
      String? customerId;
      if (customerData != null && customerData is Map) {
        customerId = customerData['id']?.toString() ?? 
                     customerData['customer_id']?.toString() ??
                     customerData['user_id']?.toString();
        log('✅ [OrderNotificationHandler] Extracted customer_id: $customerId');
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
        // Set customer_id explicitly so OrderApiModel can extract userId
        'customer_id': customerId ?? notificationData['customer_id']?.toString(),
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

    // Customer data is already decoded in handleNewOrderNotification
    // No need to decode again here

    _isBottomSheetShowing = true;

    showModalBottomSheet(
      context: context,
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
      
      // Get driver's current location for accept API
      final driverId = await apiService.getUserId();
      if (driverId == null) {
        log('❌ [OrderNotificationHandler] Driver ID not found');
        ShowToastDialog.showToast('Driver ID not found'.tr);
        return;
      }
      
      // Get driver location (if available from LocationController or similar)
      // For now, send without location (backend will use driver's last known location)
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/orders/${order.id}/accept',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        log('✅ [OrderNotificationHandler] Order accepted successfully via API');
        ShowToastDialog.showToast('Ride accepted! Navigate to pickup'.tr);
        
        // Force refresh the orders stream to immediately show the accepted order
        try {
          final driverId = await ApiService.instance.getUserId();
          if (driverId != null && driverId.isNotEmpty) {
            await OrderPollingService.instance.forceRefresh(
              driverId: driverId,
              statuses: [
                'Driver Accepted',
                'Driver Arrived',
                'Ride Started',
                Constant.rideInProgress,
                Constant.rideActive,
                Constant.rideHoldAccepted,
                Constant.rideHold,
              ],
            );
            log('✅ [OrderNotificationHandler] Forced refresh of orders stream');
          }
        } catch (e) {
          log('⚠️ [OrderNotificationHandler] Error forcing refresh: $e');
        }
        
        // Navigate to active orders tab to show the accepted order
        // Use a delayed callback to ensure the app is ready and Navigator is initialized
        Future.delayed(const Duration(milliseconds: 500), () {
          try {
            if (Get.isRegistered<HomeController>()) {
              final homeController = Get.find<HomeController>();
              homeController.selectedIndex.value = 2; // Active orders tab
              log('✅ [OrderNotificationHandler] Switched to active orders tab');
            } else {
              log('⚠️ [OrderNotificationHandler] HomeController not registered yet, will retry');
              // Retry after a longer delay
              Future.delayed(const Duration(seconds: 1), () {
                try {
                  if (Get.isRegistered<HomeController>()) {
                    final homeController = Get.find<HomeController>();
                    homeController.selectedIndex.value = 2;
                    log('✅ [OrderNotificationHandler] Switched to active orders tab (retry)');
                  }
                } catch (e) {
                  log('❌ [OrderNotificationHandler] Error navigating to active orders (retry): $e');
                }
              });
            }
          } catch (e) {
            log('❌ [OrderNotificationHandler] Error navigating to active orders: $e');
            // Don't throw - just log the error
          }
        });
        
        // No need to update order status separately - backend handles it
        // The accept API already updates the order status to "Driver Accepted"
      } else {
        log('❌ [OrderNotificationHandler] Failed to accept order: ${response.message}');
        final errorMessage = response.message ?? 'Failed to accept ride';
        ShowToastDialog.showToast(errorMessage.tr);
        throw Exception(errorMessage);
      }
    } catch (e, stackTrace) {
      log('❌ [OrderNotificationHandler] Error accepting order: $e');
      log('Stack trace: $stackTrace');
      
      // Provide user-friendly error messages
      String errorMessage = 'Error accepting ride';
      if (e.toString().contains('RIDE_ALREADY_ACCEPTED') || 
          e.toString().contains('already accepted')) {
        errorMessage = 'Ride already accepted by another driver';
      } else if (e.toString().contains('ORDER_NOT_FOUND') || 
                 e.toString().contains('not found')) {
        errorMessage = 'Ride no longer available';
      } else if (e.toString().contains('SERVICE_MISMATCH') || 
                 e.toString().contains('not eligible')) {
        errorMessage = 'You are not eligible for this service type';
      } else if (e.toString().contains('DRIVER_OFFLINE') || 
                 e.toString().contains('offline')) {
        errorMessage = 'Please go online to accept rides';
      } else {
        errorMessage = e.toString();
      }
      
      ShowToastDialog.showToast(errorMessage.tr);
      rethrow; // Re-throw so bottom sheet can handle it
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

