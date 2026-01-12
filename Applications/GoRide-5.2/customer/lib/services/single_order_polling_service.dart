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
  
  // Polling interval (default: 3 seconds for single order - balanced for real-time updates and server load)
  Duration _pollingInterval = const Duration(seconds: 3);
  
  // Track consecutive errors per order to implement exponential backoff
  final Map<String, int> _errorCounts = {};
  final Map<String, DateTime> _lastErrorTime = {};
  // Track WebSocket message receipt to detect if it's working
  final Map<String, DateTime> _lastWebSocketMessage = {};
  final Map<String, Timer> _websocketHealthCheckTimers = {};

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

    // Try WebSocket first - if it works, use it. Otherwise fallback to polling
    if (!_tryWebSocket(orderId)) {
      // WebSocket not available, use polling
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
    debugPrint('🔌 [SingleOrderPolling] Setting up WebSocket listener for order $orderId on channel $orderChannel');
    
    // Start health check timer - if no WebSocket messages in 10 seconds, fallback to polling
    _websocketHealthCheckTimers[orderId] = Timer.periodic(const Duration(seconds: 10), (timer) {
      final lastMessage = _lastWebSocketMessage[orderId];
      if (lastMessage == null || DateTime.now().difference(lastMessage).inSeconds > 10) {
        debugPrint('⚠️ [SingleOrderPolling] No WebSocket messages received for order $orderId in 10s, falling back to polling');
        _useWebSocket = false;
        timer.cancel();
        _websocketHealthCheckTimers.remove(orderId);
        _startPolling(orderId);
      }
    });
    
    _websocketService.subscribe(orderChannel, eventName: 'order.updated')
        .listen((message) {
      try {
        debugPrint('📨 [SingleOrderPolling] WebSocket message received for order $orderId: $message');
        
        // WebSocket server sends: { event: 'message', channel: 'orders.40', data: {...} }
        // Extract the actual order data from the message
        Map<String, dynamic> orderData;
        if (message.containsKey('data') && message['data'] is Map) {
          orderData = message['data'] as Map<String, dynamic>;
        } else if (message.containsKey('type') && (message['type'] == 'order_status_update' || message['type'] == 'driver_accepted')) {
          // Direct order data (backward compatibility)
          orderData = message;
        } else {
          debugPrint('⚠️ [SingleOrderPolling] Unexpected WebSocket message format: $message');
          return;
        }
        
        debugPrint('🔍 [SingleOrderPolling] Extracted order data: $orderData');
        
        // Mark that we received a WebSocket message (WebSocket is working)
        _lastWebSocketMessage[orderId] = DateTime.now();
        
        // Convert WebSocket message to OrderModel
        // The order data should have order_id, status, driver_id, etc.
        // We need to fetch the full order from API or construct it from the WebSocket data
        if (orderData.containsKey('order_id') || orderData.containsKey('id')) {
          final orderIdFromMessage = orderData['order_id']?.toString() ?? orderData['id']?.toString();
          if (orderIdFromMessage == orderId) {
            // If we have full order data, try to parse it
            // Otherwise, trigger a fetch to get full order data
            if (orderData.containsKey('status') && orderData.containsKey('driver_id')) {
              // We have enough data to create a minimal order update
              // But we should still fetch the full order to ensure consistency
              debugPrint('✅ [SingleOrderPolling] WebSocket order update detected: Status=${orderData['status']}, DriverId=${orderData['driver_id']}');
              // Trigger immediate fetch to get full order data
              _fetchAndEmit(orderId);
            }
          }
        }
      } catch (e, stackTrace) {
        debugPrint('❌ [SingleOrderPolling] Error handling WebSocket order update: $e');
        debugPrint('❌ [SingleOrderPolling] Stack trace: $stackTrace');
        // Don't fallback - keep polling active
      }
    }, onError: (error) {
      debugPrint('❌ [SingleOrderPolling] WebSocket subscription error: $error');
      // WebSocket failed, fallback to polling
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
    _errorCounts.remove(orderId);
    _lastErrorTime.remove(orderId);
    _lastWebSocketMessage.remove(orderId);
    _websocketHealthCheckTimers[orderId]?.cancel();
    _websocketHealthCheckTimers.remove(orderId);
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
    _errorCounts.clear();
    _lastErrorTime.clear();
    _lastWebSocketMessage.clear();
    for (var timer in _websocketHealthCheckTimers.values) {
      timer.cancel();
    }
    _websocketHealthCheckTimers.clear();
  }

  /// Start the polling loop (fallback when WebSocket unavailable)
  void _startPolling(String orderId) {
    // Always use polling, even if WebSocket is connected
    // WebSocket might not receive all updates, so polling ensures we get them
    if (_pollingTimers.containsKey(orderId)) {
      debugPrint('⚠️ [SingleOrderPolling] Polling already active for order $orderId');
      return;
    }

    debugPrint('🔄 [SingleOrderPolling] Starting polling for order $orderId (interval: ${_pollingInterval.inSeconds}s)');
    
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
          // Handle both {success: true, data: {...}} and direct {...} formats
          if (data is Map<String, dynamic>) {
            if (data.containsKey('data') && data['data'] is Map) {
              return data['data'] as Map<String, dynamic>;
            }
            return data;
          }
          return {};
        },
      );

      if (response.success && response.data != null) {
        // Reset error count on successful fetch
        _errorCounts.remove(orderId);
        _lastErrorTime.remove(orderId);
        
        try {
          debugPrint('🔍 [SingleOrderPolling] Raw API response for order $orderId: ${response.data}');
          debugPrint('🔍 [SingleOrderPolling] driver_id in response: ${response.data!['driver_id']} (type: ${response.data!['driver_id']?.runtimeType})');
          final order = OrderApiModel.fromApiJson(response.data!);
          if (order != null) {
            debugPrint('✅ [SingleOrderPolling] Order updated: ID=${order.id}, Status=${order.status}, DriverId=${order.driverId}');
            debugPrint('🔍 [SingleOrderPolling] Raw response driver_id: ${response.data!['driver_id']} (type: ${response.data!['driver_id']?.runtimeType})');
            debugPrint('🔍 [SingleOrderPolling] OrderModel driverId after conversion: ${order.driverId} (type: ${order.driverId?.runtimeType})');
            _orderStreams[orderId]?.add(order);
          } else {
            debugPrint('⚠️ [SingleOrderPolling] OrderApiModel returned null for order $orderId');
          }
        } catch (e, stackTrace) {
          debugPrint('❌ [SingleOrderPolling] Error converting order: $e');
          debugPrint('❌ [SingleOrderPolling] Stack trace: $stackTrace');
          debugPrint('❌ [SingleOrderPolling] Response data: ${response.data}');
          // Don't emit null on error - keep last known state
        }
      } else {
        debugPrint('⚠️ [SingleOrderPolling] API returned success=false for order $orderId: ${response.message}');
        // Don't emit null on error - keep last known state
      }
    } catch (e) {
      // Handle timeout and other errors gracefully
      final errorCount = (_errorCounts[orderId] ?? 0) + 1;
      _errorCounts[orderId] = errorCount;
      _lastErrorTime[orderId] = DateTime.now();
      
      // Log error with context
      if (e.toString().contains('timeout') || e.toString().contains('408')) {
        debugPrint('⏱️ [SingleOrderPolling] Timeout polling order $orderId (attempt $errorCount). Will retry on next interval.');
      } else {
        debugPrint('❌ [SingleOrderPolling] Error polling order $orderId: $e (attempt $errorCount)');
      }
      
      // If too many consecutive errors, increase polling interval temporarily
      if (errorCount >= 5) {
        debugPrint('⚠️ [SingleOrderPolling] Too many errors for order $orderId, consider checking network/server');
      }
      
      // Don't emit on error - keep last known state
      // Polling will continue on next interval
    }
  }

  /// Dispose resources
  void dispose() {
    stopAllPolling();
  }
}




