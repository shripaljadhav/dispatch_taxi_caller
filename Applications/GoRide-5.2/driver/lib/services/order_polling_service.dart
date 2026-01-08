import 'dart:async';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/api/order_api_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/websocket_service.dart';
import 'package:flutter/foundation.dart';

/// Service for polling order updates in real-time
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

  /// Start polling orders for a specific driver
  /// Returns a stream of order lists
  /// Note: driverId parameter is used for stream key generation only
  /// The actual API call uses numeric MySQL driver ID from ApiService.getUserId()
  Stream<List<OrderModel>> startPolling({
    required String driverId, // Used for stream key, but API uses numeric ID from ApiService
    List<String>? statuses,
    Duration? interval,
  }) {
    final streamKey = _getStreamKey(driverId, statuses);
    
    if (_orderStreams.containsKey(streamKey)) {
      return _orderStreams[streamKey]!.stream;
    }

    final controller = StreamController<List<OrderModel>>.broadcast();
    _orderStreams[streamKey] = controller;

    if (interval != null) {
      _pollingInterval = interval;
    }

    // Try WebSocket first, fallback to polling
    if (!_tryWebSocket(streamKey, driverId, statuses)) {
      _startPolling(streamKey, driverId, statuses);
    }

    return controller.stream;
  }

  /// Try to use WebSocket for real-time updates
  bool _tryWebSocket(String streamKey, String driverId, List<String>? statuses) {
    // Initialize WebSocket if not already done
    if (!_websocketService.isConnected) {
      _websocketService.initialize().then((connected) {
        _useWebSocket = connected;
        if (connected) {
          _setupWebSocketListeners(streamKey, driverId, statuses);
        } else {
          // WebSocket failed, fallback to polling
          _startPolling(streamKey, driverId, statuses);
        }
      });
      return false; // Not connected yet, use polling temporarily
    }

    _useWebSocket = true;
    _setupWebSocketListeners(streamKey, driverId, statuses);
    return true;
  }

  /// Setup WebSocket listeners for orders
  void _setupWebSocketListeners(String streamKey, String driverId, List<String>? statuses) {
    // Subscribe to driver's private channel for order updates
    final driverChannel = 'private-driver.$driverId';
    _websocketService.subscribe(driverChannel, eventName: 'order.updated')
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
      _startPolling(streamKey, driverId, statuses);
    });

    // Subscribe to new orders channel
    _websocketService.subscribe('orders.new', eventName: 'order.created')
        .listen((data) {
      // Handle new order if it's available for this driver
      final orderData = data['data'] as Map<String, dynamic>? ?? data;
      // New orders are broadcast to all drivers, filter client-side if needed
      _handleWebSocketNewOrder(orderData);
    }, onError: (error) {
      debugPrint('WebSocket new order subscription error: $error');
    });
  }

  /// Handle WebSocket order update
  void _handleWebSocketOrderUpdate(Map<String, dynamic> data) {
    try {
      final driverId = data['driver_id'] as String? ?? data['driverId'] as String?;
      if (driverId == null) {
        debugPrint('WebSocket order update missing driver ID');
        return;
      }
      
      // Trigger refresh of orders list for this driver
      final streamKey = _getStreamKey(driverId, null);
      if (_orderStreams.containsKey(streamKey)) {
        _fetchAndEmit(streamKey, driverId, null);
      }
    } catch (e) {
      debugPrint('Error handling WebSocket order update: $e');
    }
  }

  /// Handle WebSocket new order
  void _handleWebSocketNewOrder(Map<String, dynamic> data) {
    try {
      // New orders are broadcast to all drivers
      // The driver app will filter based on location/distance
      // For now, trigger a refresh of all active streams
      for (var entry in _orderStreams.entries) {
        final streamKey = entry.key;
        // Extract driverId from streamKey (format: driverId-statusKey)
        final parts = streamKey.split('-');
        if (parts.isNotEmpty) {
          final driverId = parts[0];
          final statuses = parts.length > 1 ? parts[1].split(',') : null;
          _fetchAndEmit(streamKey, driverId, statuses);
        }
      }
    } catch (e) {
      debugPrint('Error handling WebSocket new order: $e');
    }
  }

  /// Stop polling for a specific stream
  void stopPolling({
    required String driverId,
    List<String>? statuses,
  }) {
    final streamKey = _getStreamKey(driverId, statuses);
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

  /// Start the polling loop (fallback when WebSocket unavailable)
  void _startPolling(String streamKey, String driverId, List<String>? statuses) {
    if (_useWebSocket) {
      // WebSocket is active, just do initial fetch
      _fetchAndEmit(streamKey, driverId, statuses);
      return;
    }

    if (_isPolling) return;

    _isPolling = true;
    _pollingTimer = Timer.periodic(_pollingInterval, (_) async {
      await _fetchAndEmit(streamKey, driverId, statuses);
    });

    // Initial fetch
    _fetchAndEmit(streamKey, driverId, statuses);
  }

  /// Fetch orders and emit to stream
  Future<void> _fetchAndEmit(String streamKey, String driverId, List<String>? statuses) async {
    try {
      // Get numeric MySQL driver ID from API service (not Firebase UID)
      final numericDriverId = await _apiService.getUserId();
      if (numericDriverId == null || numericDriverId.isEmpty) {
        debugPrint('⚠️ [OrderPollingService] No numeric driver ID found, cannot fetch orders');
        _orderStreams[streamKey]?.add([]);
        return;
      }
      
      final queryParams = <String, String>{
        'driver_id': numericDriverId, // Use numeric MySQL ID, not Firebase UID
      };

      if (statuses != null && statuses.isNotEmpty) {
        queryParams['status'] = statuses.join(',');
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
        }

        // Sort by created date (newest first)
        orders.sort((a, b) {
          if (a.createdDate == null || b.createdDate == null) return 0;
          return b.createdDate!.compareTo(a.createdDate!);
        });

        _orderStreams[streamKey]?.add(orders);
      } else {
        // If API call failed but returned success=false, emit empty list
        debugPrint('API returned success=false: ${response.message}');
        _orderStreams[streamKey]?.add([]);
      }
    } catch (e) {
      debugPrint('Error polling orders: $e');
      // Emit empty list on error instead of Firebase fallback
      // This prevents UI from breaking while showing that data couldn't be loaded
      _orderStreams[streamKey]?.add([]);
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
  String _getStreamKey(String driverId, List<String>? statuses) {
    final statusKey = statuses?.join(',') ?? 'all';
    return '$driverId-$statusKey';
  }

  /// Dispose resources
  void dispose() {
    stopAllPolling();
  }
}

