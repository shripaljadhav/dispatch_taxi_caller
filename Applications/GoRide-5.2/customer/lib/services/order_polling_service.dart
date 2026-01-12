import 'dart:async';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/api/order_api_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/websocket_service.dart';
import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;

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
  final Map<String, List<OrderModel>> _lastEmittedData = {}; // Store last emitted data for new listeners
  final Map<String, bool> _hasInitialFetch = {}; // Track if initial fetch completed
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
    
    debugPrint('🔍 [OrderPolling] startPolling called: userId=$userId, statuses=$statuses, paymentStatus=$paymentStatus, streamKey=$streamKey');
    
    if (_orderStreams.containsKey(streamKey)) {
      debugPrint('✅ [OrderPolling] Stream already exists for $streamKey, returning existing stream');
      // If we have last emitted data, emit it immediately so StreamBuilder doesn't stay in waiting state
      if (_lastEmittedData.containsKey(streamKey)) {
        debugPrint('📦 [OrderPolling] Emitting last known data (${_lastEmittedData[streamKey]!.length} orders) to existing stream');
        // Use a microtask to ensure the stream is ready before emitting
        Future.microtask(() {
          if (_orderStreams.containsKey(streamKey) && !_orderStreams[streamKey]!.isClosed) {
            _orderStreams[streamKey]!.add(_lastEmittedData[streamKey]!);
          }
        });
      } else {
        // If no data has been emitted yet, emit empty list to move StreamBuilder out of waiting state
        debugPrint('📦 [OrderPolling] No previous data, emitting empty list to existing stream');
        Future.microtask(() {
          if (_orderStreams.containsKey(streamKey) && !_orderStreams[streamKey]!.isClosed) {
            _orderStreams[streamKey]!.add(<OrderModel>[]);
          }
        });
        // Also trigger a fetch if initial fetch hasn't completed
        if (!_hasInitialFetch.containsKey(streamKey) || !_hasInitialFetch[streamKey]!) {
          debugPrint('🔄 [OrderPolling] Triggering fetch for existing stream that has not fetched yet');
          _fetchAndEmit(streamKey, userId, statuses, paymentStatus).catchError((error) {
            debugPrint('❌ [OrderPolling] Error in fetch for existing stream: $error');
          });
        }
      }
      return _orderStreams[streamKey]!.stream;
    }

    debugPrint('🆕 [OrderPolling] Creating new stream for $streamKey');
    final controller = StreamController<List<OrderModel>>.broadcast();
    _orderStreams[streamKey] = controller;

    if (interval != null) {
      _pollingInterval = interval;
    }

    // Emit empty list immediately so StreamBuilder doesn't stay in waiting state
    debugPrint('🔍 [OrderPolling] Emitting initial empty list to stream: $streamKey');
    controller.add(<OrderModel>[]);
    debugPrint('✅ [OrderPolling] Initial empty list emitted');

    // Do an immediate fetch to ensure stream emits data right away
    // This prevents the UI from staying in loading state
    debugPrint('🔍 [OrderPolling] Starting immediate fetch for $streamKey');
    _fetchAndEmit(streamKey, userId, statuses, paymentStatus).catchError((error) {
      debugPrint('❌ [OrderPolling] Error in immediate fetch: $error');
    });

    // Try WebSocket first, fallback to polling
    if (!_tryWebSocket(streamKey, userId, statuses, paymentStatus)) {
      debugPrint('🔍 [OrderPolling] WebSocket not available, starting polling for $streamKey');
      _startPolling(streamKey, userId, statuses, paymentStatus);
    } else {
      debugPrint('✅ [OrderPolling] WebSocket available for $streamKey');
    }

    debugPrint('✅ [OrderPolling] Stream created and returned for $streamKey');
    return controller.stream;
  }

  /// Try to use WebSocket for real-time updates
  bool _tryWebSocket(String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    // Initialize WebSocket if not already done
    if (!_websocketService.isConnected) {
      // Start polling immediately while WebSocket is connecting
      _startPolling(streamKey, userId, statuses, paymentStatus);
      
      _websocketService.initialize().then((connected) {
        _useWebSocket = connected;
        if (connected) {
          _setupWebSocketListeners(streamKey, userId, statuses, paymentStatus);
          // Stop polling if WebSocket is now connected
          // But keep the stream active for WebSocket updates
        }
      });
      return false; // Not connected yet, use polling
    }

    _useWebSocket = true;
    _setupWebSocketListeners(streamKey, userId, statuses, paymentStatus);
    // Do initial fetch even when using WebSocket
    _fetchAndEmit(streamKey, userId, statuses, paymentStatus);
    return true;
  }

  /// Setup WebSocket listeners for orders
  void _setupWebSocketListeners(String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    // Do initial fetch when setting up WebSocket listeners
    _fetchAndEmit(streamKey, userId, statuses, paymentStatus);
    
    // Subscribe to customer's private channel for order updates
    final customerChannel = 'private-customer.$userId';
    _websocketService.subscribe(customerChannel, eventName: 'order.updated')
        .listen((data) {
      // Handle order update
      if (data['data'] != null) {
        _handleWebSocketOrderUpdate(data['data'] as Map<String, dynamic>, streamKey, userId, statuses, paymentStatus);
      } else if (data['id'] != null) {
        _handleWebSocketOrderUpdate(data, streamKey, userId, statuses, paymentStatus);
      }
    }, onError: (error) {
      debugPrint('WebSocket subscription error: $error');
      // Fallback to polling on error
      _useWebSocket = false;
      if (!_isPolling) {
        _startPolling(streamKey, userId, statuses, paymentStatus);
      }
    });

    // Subscribe to new orders channel
    _websocketService.subscribe('orders.new', eventName: 'order.created')
        .listen((data) {
      // Handle new order if it belongs to this customer
      final orderData = data['data'] as Map<String, dynamic>? ?? data;
      if (orderData['customer_id'] == userId || orderData['userId'] == userId) {
        _handleWebSocketNewOrder(orderData, streamKey, userId, statuses, paymentStatus);
      }
    }, onError: (error) {
      debugPrint('WebSocket new order subscription error: $error');
    });
  }

  /// Handle WebSocket order update
  void _handleWebSocketOrderUpdate(Map<String, dynamic> data, String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    try {
      // Extract order details from WebSocket message
      final orderId = data['id'] ?? data['order_id'] ?? data['orderId'];
      final orderStatus = data['status'] ?? data['order_status'];
      
      debugPrint('📨 [OrderPollingService] WebSocket order update received - streamKey: $streamKey, userId: $userId, orderId: $orderId, orderStatus: $orderStatus');
      
      // Trigger IMMEDIATE refresh of orders list when WebSocket event is received
      // This ensures real-time UI updates
      if (_orderStreams.containsKey(streamKey) && !_orderStreams[streamKey]!.isClosed) {
        debugPrint('🔄 [OrderPollingService] Triggering immediate fetch for stream: $streamKey');
        _fetchAndEmit(streamKey, userId, statuses, paymentStatus).then((_) {
          debugPrint('✅ [OrderPollingService] Order list refreshed after WebSocket update');
        }).catchError((error) {
          debugPrint('❌ [OrderPollingService] Error refreshing order list: $error');
        });
      } else {
        debugPrint('⚠️ [OrderPollingService] Stream not found or closed for key: $streamKey');
      }
    } catch (e) {
      debugPrint('❌ [OrderPollingService] Error handling WebSocket order update: $e');
    }
  }

  /// Handle WebSocket new order
  void _handleWebSocketNewOrder(Map<String, dynamic> data, String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    try {
      // Fetch updated list and emit with the correct filters
      if (_orderStreams.containsKey(streamKey)) {
        _fetchAndEmit(streamKey, userId, statuses, paymentStatus);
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
    _lastEmittedData.remove(streamKey);
    _hasInitialFetch.remove(streamKey);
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
    _lastEmittedData.clear();
    _hasInitialFetch.clear();
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isPolling = false;
  }

  /// Force refresh orders for a specific stream (for pull-to-refresh)
  Future<void> forceRefresh({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
  }) async {
    final streamKey = _getStreamKey(userId, statuses, paymentStatus);
    if (_orderStreams.containsKey(streamKey)) {
      debugPrint('🔄 [OrderPolling] Force refreshing orders for stream: $streamKey');
      await _fetchAndEmit(streamKey, userId, statuses, paymentStatus);
    } else {
      debugPrint('⚠️ [OrderPolling] Stream not found for force refresh: $streamKey');
    }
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

      // Only add payment_status filter if explicitly provided
      // Don't filter by payment_status for active rides - show all orders regardless of payment status
      // if (paymentStatus != null) {
      //   queryParams['payment_status'] = paymentStatus ? '1' : '0';
      // }

      debugPrint('🔍 [OrderPolling] Fetching orders for user: $userId, statuses: $statuses, paymentStatus: $paymentStatus');
      debugPrint('🔍 [OrderPolling] Query params: $queryParams');
      
      final response = await _apiService.get<List<dynamic>>(
        '/orders',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            debugPrint('✅ [OrderPolling] API returned ${data.length} orders (raw)');
            return data;
          }
          debugPrint('⚠️ [OrderPolling] API returned non-list data: ${data.runtimeType}, data: $data');
          return [];
        },
      );

      debugPrint('🔍 [OrderPolling] Response success: ${response.success}, hasData: ${response.data != null}, dataLength: ${response.data?.length ?? 0}');

      if (response.success && response.data != null && response.data!.isNotEmpty) {
        // Reset error count on success
        _errorCounts[streamKey] = 0;
        
        final orders = <OrderModel>[];
        
        debugPrint('🔍 [OrderPolling] Converting ${response.data!.length} orders to OrderModel');
        
        for (var orderData in response.data!) {
          try {
            if (orderData is! Map<String, dynamic>) {
              debugPrint('⚠️ [OrderPolling] Order data is not a Map: ${orderData.runtimeType}');
              continue;
            }
            final order = await _convertToOrderModel(orderData);
            if (order != null) {
              orders.add(order);
            } else {
              debugPrint('⚠️ [OrderPolling] Order conversion returned null for order: ${orderData['id']}');
            }
          } catch (e, stackTrace) {
            debugPrint('❌ [OrderPolling] Error converting order ${orderData['id']}: $e');
            debugPrint('❌ [OrderPolling] Stack trace: $stackTrace');
          }
        }
        
        debugPrint('🔍 [OrderPolling] Successfully converted ${orders.length}/${response.data!.length} orders');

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
          
          // Exclude completed rides if "Ride Completed" is NOT explicitly in the statuses list
          // This ensures Active Rides tab doesn't show completed rides
          final hasCompletedStatus = statuses.any((status) {
            final s = status.toLowerCase();
            return s.contains('completed') || 
                   s == 'ride completed' ||
                   s == 'ride complete';
          });
          
          if (!hasCompletedStatus) {
            orders.removeWhere((order) {
              final status = order.status?.toLowerCase() ?? '';
              return status.contains('completed') || 
                     status == 'ride completed' ||
                     status == 'ride complete';
            });
          }
        } else {
          // If no status filter, exclude cancelled and completed orders by default
          orders.removeWhere((order) {
            final status = order.status?.toLowerCase() ?? '';
            return status.contains('cancel') || 
                   status == 'ride canceled' || 
                   status == 'ride cancelled' ||
                   status == 'cancelled' ||
                   status == 'canceled' ||
                   status.contains('completed') || 
                   status == 'ride completed' ||
                   status == 'ride complete';
          });
        }

        // Sort by created date (newest first)
        orders.sort((a, b) {
          if (a.createdDate == null || b.createdDate == null) return 0;
          return b.createdDate!.compareTo(a.createdDate!);
        });

        debugPrint('🔍 [OrderPolling] Emitting ${orders.length} orders to stream: $streamKey');
        if (_orderStreams.containsKey(streamKey) && !_orderStreams[streamKey]!.isClosed) {
          // Store last emitted data for new listeners
          _lastEmittedData[streamKey] = orders;
          _hasInitialFetch[streamKey] = true;
          _orderStreams[streamKey]?.add(orders);
          debugPrint('✅ [OrderPolling] Orders emitted successfully to stream: ${orders.length} orders');
        } else {
          debugPrint('⚠️ [OrderPolling] Stream not available or closed: $streamKey');
        }
      } else if (response.success && response.data != null && response.data!.isEmpty) {
        // API returned success but empty list - this is valid, emit empty list
        debugPrint('✅ [OrderPolling] API returned empty list (no orders found)');
        if (_orderStreams.containsKey(streamKey) && !_orderStreams[streamKey]!.isClosed) {
          // Store last emitted data (empty list)
          _lastEmittedData[streamKey] = <OrderModel>[];
          _hasInitialFetch[streamKey] = true;
          _orderStreams[streamKey]?.add(<OrderModel>[]);
        }
      } else {
        // Increment error count
        _errorCounts[streamKey] = (_errorCounts[streamKey] ?? 0) + 1;
        _adjustPollingInterval(streamKey);
        
        debugPrint('❌ [OrderPolling] API returned success=false or null data. Message: ${response.message}');
        // Don't emit on error - keep last known state to prevent UI flickering
        // Only emit empty list if this is the first fetch (no previous data)
        if (!_orderStreams.containsKey(streamKey) || _orderStreams[streamKey]!.isClosed) {
          debugPrint('⚠️ [OrderPolling] Stream not available, cannot emit error state');
        }
      }
    } catch (e, stackTrace) {
      // Increment error count
      _errorCounts[streamKey] = (_errorCounts[streamKey] ?? 0) + 1;
      _adjustPollingInterval(streamKey);
      
      debugPrint('❌ [OrderPolling] Exception polling orders: $e');
      debugPrint('❌ [OrderPolling] Stack trace: $stackTrace');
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

