import 'dart:async';
import 'package:customer/model/order_model.dart';
import 'package:customer/services/order_polling_service.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using MySQL backend
import 'package:flutter/foundation.dart';

/// Adapter that provides a Stream interface for orders
/// Can use either API polling or Firebase streams
class OrderStreamAdapter {
  /// Get orders stream using API polling
  static Stream<List<OrderModel>> getOrdersStream({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
    bool useApi = true, // Toggle to use API or Firebase (for gradual migration)
  }) {
    if (useApi) {
      // Use API polling service - primary method
      return OrderPollingService.instance.startPolling(
        userId: userId,
        statuses: statuses,
        paymentStatus: paymentStatus,
      );
    } else {
      // Firebase fallback - only for gradual migration/testing
      // Should be removed once API is fully stable
      return _getFirebaseStream(userId, statuses, paymentStatus);
    }
  }

  /// Get Firebase stream (temporary fallback for migration period only)
  /// TODO: Remove this once API polling is fully stable
  /// NOTE: This is disabled - using MySQL backend via API
  static Stream<List<OrderModel>> _getFirebaseStream(
    String userId,
    List<String>? statuses,
    bool? paymentStatus,
  ) {
    // Firebase removed - using MySQL backend
    return Stream.value(<OrderModel>[]);
  }

  /// Stop polling for a specific user
  static void stopPolling({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
  }) {
    OrderPollingService.instance.stopPolling(
      userId: userId,
      statuses: statuses,
      paymentStatus: paymentStatus,
    );
  }
}

