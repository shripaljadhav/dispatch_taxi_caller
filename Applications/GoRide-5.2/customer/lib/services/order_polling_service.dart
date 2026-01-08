import 'dart:async';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/api/order_api_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/websocket_service.dart';
import 'package:flutter/foundation.dart';

/// Service for polling order updates in real-time
/// Uses WebSocket when available, falls back to polling
class OrderPollingService {
  static OrderPollingService? _instance;
  static OrderPollingService get instance {
    _instance ??= OrderPollingService._();
    return _instance!;
  }

  OrderPollingService._();

  final ApiService _apiService = ApiService.instance;
  final WebSocketService _websocketService = WebSocketService();
  Timer? _pollingTimer;
  final Map<String, StreamController<List<OrderModel>>> _orderStreams = {};
  final Map<String, int> _errorCounts = {}; // Track consecutive errors per stream
  bool _isPolling = false;
  bool _useWebSocket = false;
  
  // Polling interval (default: 5 seconds)
  Duration _pollingInterval = const Duration(seconds: 5);
  // Max consecutive errors before increasing interval
  static const int _maxErrorsBeforeBackoff = 3;
  // Max polling interval (when errors occur)
  static const Duration _maxPollingInterval = Duration(seconds: 30);

  /// Start polling orders for a specific user
  /// Returns a stream of order lists
  /// Uses WebSocket if available, otherwise falls back to polling
  Stream<List<OrderModel>> startPolling({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
    Duration? interval,
  }) {
    final streamKey = _getStreamKey(userId, statuses, paymentStatus);
    
    if (_orderStreams.containsKey(streamKey)) {
      return _orderStreams[streamKey]!.stream;
    }

    final controller = StreamController<List<OrderModel>>.broadcast();
    _orderStreams[streamKey] = controller;

    if (interval != null) {
      _pollingInterval = interval;
    }

    // Try WebSocket first, fallback to polling
    if (!_tryWebSocket(streamKey, userId, statuses, paymentStatus)) {
      _startPolling(streamKey, userId, statuses, paymentStatus);
    }

    return controller.stream;
  }

  /// Try to use WebSocket for real-time updates
  bool _tryWebSocket(String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    // Initialize WebSocket if not already done
    if (!_websocketService.isConnected) {
      _websocketService.initialize().then((connected) {
        _useWebSocket = connected;
        if (connected) {
          _setupWebSocketListeners(streamKey, userId, statuses, paymentStatus);
        }
      });
      return false; // Not connected yet, use polling
    }

    _useWebSocket = true;
    _setupWebSocketListeners(streamKey, userId, statuses, paymentStatus);
    return true;
  }

  /// Setup WebSocket listeners for orders
  void _setupWebSocketListeners(String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    // Subscribe to customer's private channel for order updates
    final customerChannel = 'private-customer.$userId';
    _websocketService.subscribe(customerChannel, eventName: 'order.updated')
        .listen((data) {
      // Handle order update
      if (data['data'] != null) {
        _handleWebSocketOrderUpdate(data['data'] as Map<String, dynamic>);
      } else if (data['id'] != null) {
        _handleWebSocketOrderUpdate(data);
      }
    }, onError: (error) {
      debugPrint('WebSocket subscription error: $error');
      // Fallback to polling on error
      _useWebSocket = false;
      _startPolling(streamKey, userId, statuses, paymentStatus);
    });

    // Subscribe to new orders channel
    _websocketService.subscribe('orders.new', eventName: 'order.created')
        .listen((data) {
      // Handle new order if it belongs to this customer
      final orderData = data['data'] as Map<String, dynamic>? ?? data;
      if (orderData['customer_id'] == userId || orderData['userId'] == userId) {
        _handleWebSocketNewOrder(orderData);
      }
    }, onError: (error) {
      debugPrint('WebSocket new order subscription error: $error');
    });
  }

  /// Handle WebSocket order update
  void _handleWebSocketOrderUpdate(Map<String, dynamic> data) {
    try {
      final userId = data['customer_id'] as String? ?? data['userId'] as String?;
      if (userId == null) {
        debugPrint('WebSocket order update missing user ID');
        return;
      }
      
      // Trigger refresh of orders list for this user
      final streamKey = _getStreamKey(userId, null, null);
      if (_orderStreams.containsKey(streamKey)) {
        _fetchAndEmit(streamKey, userId, null, null);
      }
    } catch (e) {
      debugPrint('Error handling WebSocket order update: $e');
    }
  }

  /// Handle WebSocket new order
  void _handleWebSocketNewOrder(Map<String, dynamic> data) {
    try {
      final userId = data['customer_id'] as String? ?? data['userId'] as String?;
      if (userId == null) {
        debugPrint('WebSocket new order missing user ID');
        return;
      }
      
      // Add to stream
      final streamKey = _getStreamKey(userId, null, null);
      if (_orderStreams.containsKey(streamKey)) {
        // Fetch updated list and emit
        _fetchAndEmit(streamKey, userId, null, null);
      }
    } catch (e) {
      debugPrint('Error handling WebSocket new order: $e');
    }
  }

  /// Stop polling for a specific stream
  void stopPolling({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
  }) {
    final streamKey = _getStreamKey(userId, statuses, paymentStatus);
    _orderStreams[streamKey]?.close();
    _orderStreams.remove(streamKey);
    _errorCounts.remove(streamKey); // Clean up error count

    if (_orderStreams.isEmpty) {
      _pollingTimer?.cancel();
      _pollingTimer = null;
      _isPolling = false;
      _pollingInterval = const Duration(seconds: 5); // Reset to default
    }
  }

  /// Stop all polling
  void stopAllPolling() {
    for (var controller in _orderStreams.values) {
      controller.close();
    }
    _orderStreams.clear();
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isPolling = false;
  }

  /// Start the polling loop
  void _startPolling(String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    if (_isPolling) return;

    _isPolling = true;
    _pollingTimer = Timer.periodic(_pollingInterval, (_) async {
      await _fetchAndEmit(streamKey, userId, statuses, paymentStatus);
    });

    // Initial fetch
    _fetchAndEmit(streamKey, userId, statuses, paymentStatus);
  }

  /// Fetch orders and emit to stream
  Future<void> _fetchAndEmit(String streamKey, String userId, List<String>? statuses, bool? paymentStatus) async {
    try {
      final queryParams = <String, String>{
        'customer_id': userId,
      };

      if (statuses != null && statuses.isNotEmpty) {
        // If multiple statuses, we'll need to fetch separately or use a different approach
        // For now, fetch all and filter client-side
        queryParams['status'] = statuses.join(',');
      }

      if (paymentStatus != null) {
        queryParams['payment_status'] = paymentStatus ? '1' : '0';
      }

      final response = await _apiService.get<List<dynamic>>(
        '/orders',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data;
          }
          return [];
        },
      );

      if (response.success && response.data != null) {
        // Reset error count on success
        _errorCounts[streamKey] = 0;
        
        final orders = <OrderModel>[];
        
        for (var orderData in response.data!) {
          try {
            final order = await _convertToOrderModel(orderData as Map<String, dynamic>);
            if (order != null) {
              orders.add(order);
            }
          } catch (e) {
            debugPrint('Error converting order: $e');
          }
        }

        // Filter by statuses if provided
        if (statuses != null && statuses.isNotEmpty) {
          orders.removeWhere((order) => !statuses.contains(order.status));
          
          // Only exclude cancelled orders if cancelled status is NOT explicitly requested
          // This allows cancelled tab to show cancelled orders
          final hasCancelledStatus = statuses.any((status) {
            final s = status.toLowerCase();
            return s.contains('cancel') || 
                   s == 'ride canceled' || 
                   s == 'ride cancelled' ||
                   s == 'cancelled' ||
                   s == 'canceled';
          });
          
          // If cancelled status is NOT in the requested list, exclude cancelled orders
          if (!hasCancelledStatus) {
            orders.removeWhere((order) {
              final status = order.status?.toLowerCase() ?? '';
              return status.contains('cancel') || 
                     status == 'ride canceled' || 
                     status == 'ride cancelled' ||
                     status == 'cancelled' ||
                     status == 'canceled';
            });
          }
        } else {
          // If no status filter, exclude cancelled orders by default
          orders.removeWhere((order) {
            final status = order.status?.toLowerCase() ?? '';
            return status.contains('cancel') || 
                   status == 'ride canceled' || 
                   status == 'ride cancelled' ||
                   status == 'cancelled' ||
                   status == 'canceled';
          });
        }

        // Sort by created date (newest first)
        orders.sort((a, b) {
          if (a.createdDate == null || b.createdDate == null) return 0;
          return b.createdDate!.compareTo(a.createdDate!);
        });

        _orderStreams[streamKey]?.add(orders);
      } else {
        // Increment error count
        _errorCounts[streamKey] = (_errorCounts[streamKey] ?? 0) + 1;
        _adjustPollingInterval(streamKey);
        
        debugPrint('API returned success=false: ${response.message}');
        // Don't emit empty list on API errors - keep last known state
        // This prevents UI flickering
      }
    } catch (e) {
      // Increment error count
      _errorCounts[streamKey] = (_errorCounts[streamKey] ?? 0) + 1;
      _adjustPollingInterval(streamKey);
      
      debugPrint('Error polling orders: $e');
      // Don't emit on error - keep last known state to prevent UI flickering
    }
  }

  /// Adjust polling interval based on error count (exponential backoff)
  void _adjustPollingInterval(String streamKey) {
    final errorCount = _errorCounts[streamKey] ?? 0;
    if (errorCount >= _maxErrorsBeforeBackoff) {
      // Increase interval exponentially, capped at max
      final newInterval = Duration(
        seconds: (_pollingInterval.inSeconds * (1 << (errorCount - _maxErrorsBeforeBackoff))).clamp(
          _pollingInterval.inSeconds,
          _maxPollingInterval.inSeconds,
        ),
      );
      if (newInterval != _pollingInterval) {
        debugPrint('Increasing polling interval to ${newInterval.inSeconds}s due to errors');
        _pollingInterval = newInterval;
        // Note: Timer will use new interval on next cycle
      }
    }
  }


  /// Convert API order data to OrderModel
  Future<OrderModel?> _convertToOrderModel(Map<String, dynamic> data) async {
    try {
      return OrderApiModel.fromApiJson(data);
    } catch (e) {
      debugPrint('Error converting order model: $e');
      return null;
    }
  }


  /// Generate stream key
  String _getStreamKey(String userId, List<String>? statuses, bool? paymentStatus) {
    final statusKey = statuses?.join(',') ?? 'all';
    final paymentKey = paymentStatus?.toString() ?? 'all';
    return '$userId-$statusKey-$paymentKey';
  }

  /// Dispose resources
  void dispose() {
    stopAllPolling();
  }
}

