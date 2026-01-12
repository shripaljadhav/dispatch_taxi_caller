import 'dart:async';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/api/order_api_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:flutter/foundation.dart';

/// Service for polling a single order in real-time
class SingleOrderPollingService {
  static SingleOrderPollingService? _instance;
  static SingleOrderPollingService get instance {
    _instance ??= SingleOrderPollingService._();
    return _instance!;
  }

  SingleOrderPollingService._();

  final ApiService _apiService = ApiService.instance;
  final Map<String, Timer> _pollingTimers = {};
  final Map<String, StreamController<OrderModel?>> _orderStreams = {};
  
  // Polling interval (default: 3 seconds for single order)
  Duration _pollingInterval = const Duration(seconds: 3);

  /// Start polling a single order
  /// Returns a stream of order updates
  Stream<OrderModel?> startPolling({
    required String orderId,
    Duration? interval,
  }) {
    if (_orderStreams.containsKey(orderId)) {
      return _orderStreams[orderId]!.stream;
    }

    final controller = StreamController<OrderModel?>.broadcast();
    _orderStreams[orderId] = controller;

    if (interval != null) {
      _pollingInterval = interval;
    }

    _startPolling(orderId);

    return controller.stream;
  }

  /// Stop polling for a specific order
  void stopPolling(String orderId) {
    _pollingTimers[orderId]?.cancel();
    _pollingTimers.remove(orderId);
    _orderStreams[orderId]?.close();
    _orderStreams.remove(orderId);
  }

  /// Stop all polling
  void stopAllPolling() {
    for (var timer in _pollingTimers.values) {
      timer.cancel();
    }
    _pollingTimers.clear();
    for (var controller in _orderStreams.values) {
      controller.close();
    }
    _orderStreams.clear();
  }

  /// Start the polling loop
  void _startPolling(String orderId) {
    _pollingTimers[orderId] = Timer.periodic(_pollingInterval, (_) async {
      await _fetchAndEmit(orderId);
    });

    // Initial fetch
    _fetchAndEmit(orderId);
  }

  /// Fetch order and emit to stream
  Future<void> _fetchAndEmit(String orderId) async {
    try {
      final response = await _apiService.get<Map<String, dynamic>>(
        '/orders/$orderId',
        requireAuth: true,
        parser: (data) {
          if (data is Map<String, dynamic>) {
            return data;
          }
          return {};
        },
      );

      if (response.success && response.data != null) {
        try {
          final order = OrderApiModel.fromApiJson(response.data!);
          _orderStreams[orderId]?.add(order);
        } catch (e) {
          debugPrint('Error converting order: $e');
          _orderStreams[orderId]?.add(null);
        }
      } else {
        debugPrint('API returned success=false for order $orderId: ${response.message}');
        // Don't emit null on error - keep last known state
      }
    } catch (e) {
      debugPrint('Error polling order $orderId: $e');
      // Don't emit on error - keep last known state
    }
  }

  /// Dispose resources
  void dispose() {
    stopAllPolling();
  }
}










