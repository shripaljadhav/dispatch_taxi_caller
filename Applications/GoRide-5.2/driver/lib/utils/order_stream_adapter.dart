import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/order_polling_service.dart';

/// Adapter that provides a Stream interface for orders
/// Can use either API polling or Firebase streams
class OrderStreamAdapter {
  /// Get orders stream using API polling
  /// Note: driverId parameter is kept for compatibility but not used when useApi=true
  /// The service will fetch the numeric MySQL driver ID from ApiService
  static Stream<List<OrderModel>> getOrdersStream({
    required String
        driverId, // Kept for compatibility, but not used when useApi=true
    List<String>? statuses,
    bool useApi = true,
    bool?
        paymentStatus, // Toggle to use API or Firebase (for gradual migration)
  }) {
    if (useApi) {
      // Use API polling service - primary method
      // Note: driverId is not used here, service will get numeric ID from ApiService
      return OrderPollingService.instance.startPolling(
        driverId:
            driverId, // Passed for stream key generation, but service uses ApiService.getUserId()
        statuses: statuses,
      );
    } else {
      // Firebase fallback - only for gradual migration/testing
      // Should be removed once API is fully stable
      return _getFirebaseStream(driverId, statuses);
    }
  }

  /// Get Firebase stream (temporary fallback for migration period only)
  /// TODO: Remove this once API polling is fully stable
  static Stream<List<OrderModel>> _getFirebaseStream(
    String driverId,
    List<String>? statuses,
  ) {
    Query query = FirebaseFirestore.instance
        .collection('orders')
        .where('driverId', isEqualTo: driverId);

    if (statuses != null && statuses.isNotEmpty) {
      query = query.where('status', whereIn: statuses);
    }

    query = query.orderBy('createdDate', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// Stop polling for a specific driver
  static void stopPolling({
    required String driverId,
    List<String>? statuses,
  }) {
    OrderPollingService.instance.stopPolling(
      driverId: driverId,
      statuses: statuses,
    );
  }
}
