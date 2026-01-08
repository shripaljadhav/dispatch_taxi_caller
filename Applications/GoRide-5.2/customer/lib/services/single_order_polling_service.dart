import 'dart:async';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/api/order_api_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/websocket_service.dart';
import 'package:flutter/foundation.dart';

/// Service for polling a single order in real-time
/// Uses WebSocket when available, falls back to polling
class SingleOrderPollingService {
  static SingleOrderPollingService? _instance;
  static SingleOrderPollingService get instance {
    _instance ??= SingleOrderPollingService._();
    return _instance!;
  }

  SingleOrderPollingService._();

  final ApiService _apiService = ApiService.instance;
  final WebSocketService _websocketService = WebSocketService();
  final Map<String, Timer> _pollingTimers = {};
  final Map<String, StreamController<OrderModel?>> _orderStreams = {};
  bool _useWebSocket = false;
  
  // Polling interval (default: 3 seconds for single order)
  Duration _pollingInterval = const Duration(seconds: 3);

  /// Start polling a single order
  /// Returns a stream of order updates
  /// Uses WebSocket if available, otherwise falls back to polling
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

    // Try WebSocket first, fallback to polling
    if (!_tryWebSocket(orderId)) {
      _startPolling(orderId);
    }

    return controller.stream;
  }

  /// Try to use WebSocket for real-time updates
  bool _tryWebSocket(String orderId) {
    if (!_websocketService.isConnected) {
      _websocketService.initialize().then((connected) {
        _useWebSocket = connected;
        if (connected) {
          _setupWebSocketListener(orderId);
        } else {
          // WebSocket failed, fallback to polling
          _startPolling(orderId);
        }
      });
      return false; // Not connected yet, use polling temporarily
    }

    _useWebSocket = true;
    _setupWebSocketListener(orderId);
    return true;
  }

  /// Setup WebSocket listener for specific order
  void _setupWebSocketListener(String orderId) {
    // Subscribe to order-specific channel
    final orderChannel = 'orders.$orderId';
    _websocketService.subscribe(orderChannel, eventName: 'order.updated')
        .listen((data) {
      try {
        // Extract order data from WebSocket message
        final orderData = data['data'] as Map<String, dynamic>? ?? data;
        final order = OrderApiModel.fromApiJson(orderData);
        _orderStreams[orderId]?.add(order);
      } catch (e) {
        debugPrint('Error handling WebSocket order update: $e');
        // Fallback to polling on error
        _useWebSocket = false;
        _startPolling(orderId);
      }
    }, onError: (error) {
      debugPrint('WebSocket subscription error: $error');
      // Fallback to polling on error
      _useWebSocket = false;
      _startPolling(orderId);
    });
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

  /// Start the polling loop (fallback when WebSocket unavailable)
  void _startPolling(String orderId) {
    if (_useWebSocket) {
      // WebSocket is active, just do initial fetch
      _fetchAndEmit(orderId);
      return;
    }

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




