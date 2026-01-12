import 'dart:async';

import 'package:driver/model/api/order_api_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/websocket_service.dart';
import 'package:flutter/foundation.dart';

/// Service for real-time order updates via WebSocket
/// Fetches orders once on initialization, then relies on WebSocket for updates
class OrderPollingService {
  static OrderPollingService? _instance;
  static OrderPollingService get instance {
    _instance ??= OrderPollingService._();
    return _instance!;
  }

  OrderPollingService._();

  final ApiService _apiService = ApiService.instance;
  final WebSocketService _websocketService = WebSocketService();
  final Map<String, StreamController<List<OrderModel>>> _orderStreams = {};
  final Map<String, bool> _hasInitialFetch =
      {}; // Track if initial fetch completed
  final Map<String, DateTime> _lastFetchTime =
      {}; // Track last fetch time to prevent rapid calls
  final Map<String, bool> _isFetching =
      {}; // Track if fetch is in progress to prevent concurrent calls
  final Map<String, List<OrderModel>> _lastEmittedData =
      {}; // Store last emitted data for new listeners
  int? _fetchCount; // Track fetch count for reduced logging frequency
  static const Duration _minFetchInterval =
      Duration(seconds: 5); // Minimum time between fetches (debounce)

  /// Start order stream for a specific driver
  /// Returns a stream of order lists
  /// Fetches orders once initially, then relies on WebSocket for updates
  /// Note: driverId parameter is used for stream key generation only
  /// The actual API call uses numeric MySQL driver ID from ApiService.getUserId()
  Stream<List<OrderModel>> startPolling({
    required String
        driverId, // Used for stream key, but API uses numeric ID from ApiService
    List<String>? statuses,
    Duration? interval, // Ignored - no polling, only initial fetch
  }) {
    final streamKey = _getStreamKey(driverId, statuses);

    if (_orderStreams.containsKey(streamKey)) {
      // Stream already exists - if we have cached data, emit it first to new listeners
      if (_lastEmittedData.containsKey(streamKey) &&
          _lastEmittedData[streamKey] != null) {
        // Create a stream that first emits cached data, then continues with the existing stream
        final cachedData = _lastEmittedData[streamKey]!;
        final existingStream = _orderStreams[streamKey]!.stream;
        // Use Stream.multi to emit cached data first, then forward from existing stream
        return Stream.multi((controller) {
          // Emit cached data immediately
          controller.add(cachedData);
          // Then forward all events from existing stream
          existingStream.listen(
            (data) {
              if (!controller.isClosed) {
                controller.add(data);
              }
            },
            onError: (error) {
              if (!controller.isClosed) {
                controller.addError(error);
              }
            },
            onDone: () {
              if (!controller.isClosed) {
                controller.close();
              }
            },
            cancelOnError: false,
          );
        });
      }
      // If no cached data but stream exists, return the stream (it should emit data when fetch completes)
      // But also ensure we emit empty list if fetch takes too long or fails
      return _orderStreams[streamKey]!.stream.timeout(
        const Duration(seconds: 30),
        onTimeout: (sink) {
          debugPrint(
              '⚠️ [OrderPollingService] Stream timeout for $streamKey, emitting empty list');
          sink.add([]);
        },
      );
    }

    final controller = StreamController<List<OrderModel>>.broadcast();
    _orderStreams[streamKey] = controller;
    _hasInitialFetch[streamKey] = false;

    // Setup WebSocket listeners and do initial fetch
    _setupWebSocketAndFetch(streamKey, driverId, statuses);

    return controller.stream;
  }

  /// Setup WebSocket listeners and perform initial fetch
  void _setupWebSocketAndFetch(
      String streamKey, String driverId, List<String>? statuses) {
    // Do initial fetch first (only once per stream)
    if (_hasInitialFetch[streamKey] != true) {
      debugPrint(
          '🔄 [OrderPollingService] Performing initial fetch for stream: $streamKey');
      _fetchAndEmit(streamKey, driverId, statuses).then((_) {
        _hasInitialFetch[streamKey] = true;
        debugPrint(
            '✅ [OrderPollingService] Initial fetch completed for stream: $streamKey');
      }).catchError((error) {
        debugPrint(
            '❌ [OrderPollingService] Initial fetch failed for stream: $streamKey, error: $error');
        // Ensure we emit empty list on error so StreamBuilder doesn't stay in waiting state
        _lastEmittedData[streamKey] = [];
        _orderStreams[streamKey]?.add([]);
        _hasInitialFetch[streamKey] = true; // Mark as completed even on error
      });
    } else {
      debugPrint(
          '⏭️ [OrderPollingService] Initial fetch already completed for stream: $streamKey, skipping...');
    }

    // Setup WebSocket for real-time updates
    if (!_websocketService.isConnected) {
      _websocketService.initialize().then((connected) {
        if (connected) {
          _setupWebSocketListeners(streamKey, driverId, statuses);
        } else {
          debugPrint(
              '⚠️ [OrderPollingService] WebSocket connection failed, will only use initial fetch');
        }
      });
    } else {
      _setupWebSocketListeners(streamKey, driverId, statuses);
    }
  }

  /// Setup WebSocket listeners for orders
  void _setupWebSocketListeners(
      String streamKey, String driverId, List<String>? statuses) {
    // Subscribe to driver's private channel for order updates
    final driverChannel = 'private-driver.$driverId';
    debugPrint(
        '🔌 [OrderPollingService] Setting up WebSocket listener for driver $driverId on channel $driverChannel');

    _websocketService
        .subscribe(driverChannel, eventName: 'order.updated')
        .listen((data) {
      debugPrint(
          '📨 [OrderPollingService] WebSocket message received on $driverChannel: $data');
      // Handle order update
      Map<String, dynamic> orderData;
      if (data is Map<String, dynamic>) {
        if (data['data'] != null && data['data'] is Map) {
          orderData = data['data'] as Map<String, dynamic>;
        } else {
          orderData = data;
        }
        debugPrint(
            '📦 [OrderPollingService] Processing order data: $orderData');
        _handleWebSocketOrderUpdate(orderData, streamKey, driverId, statuses);
      } else {
        debugPrint(
            '⚠️ [OrderPollingService] Unexpected WebSocket data format: ${data.runtimeType}');
      }
    }, onError: (error) {
      debugPrint(
          '❌ [OrderPollingService] WebSocket subscription error: $error');
      // On error, just log - don't fallback to polling
    });

    // Subscribe to new orders channel
    _websocketService
        .subscribe('orders.new', eventName: 'order.created')
        .listen((data) {
      // Handle new order if it's available for this driver
      final orderData = data['data'] as Map<String, dynamic>? ?? data;
      // New orders are broadcast to all drivers, filter client-side if needed
      _handleWebSocketNewOrder(orderData);
    }, onError: (error) {
      debugPrint(
          '⚠️ [OrderPollingService] WebSocket new order subscription error: $error');
    });
  }

  /// Handle WebSocket order update
  void _handleWebSocketOrderUpdate(Map<String, dynamic> data, String streamKey,
      String driverId, List<String>? statuses) {
    try {
      // Extract order details from WebSocket message
      final orderId = data['id'] ?? data['order_id'] ?? data['orderId'];
      final orderStatus = data['status'] ?? data['order_status'];

      debugPrint(
          '📨 [OrderPollingService] WebSocket order update received - streamKey: $streamKey, driverId: $driverId, orderId: $orderId, orderStatus: $orderStatus');
      debugPrint('📦 [OrderPollingService] Full WebSocket data: $data');

      // Trigger IMMEDIATE refresh of orders list when WebSocket event is received
      // This ensures real-time UI updates without debouncing delay
      if (_orderStreams.containsKey(streamKey)) {
        if (_orderStreams[streamKey]!.isClosed) {
          debugPrint(
              '⚠️ [OrderPollingService] Stream is closed for key: $streamKey');
        } else {
          debugPrint(
              '🔄 [OrderPollingService] Triggering immediate fetch for stream: $streamKey');
          debugPrint(
              '🔄 [OrderPollingService] Stream exists and is open, proceeding with fetch');
          // Use _fetchAndEmit directly (not _fetchAndEmitIfNeeded) to bypass debouncing for real-time updates
          _fetchAndEmit(streamKey, driverId, statuses).then((_) {
            debugPrint(
                '✅ [OrderPollingService] Order list refreshed after WebSocket update for stream: $streamKey');
          }).catchError((error) {
            debugPrint(
                '❌ [OrderPollingService] Error refreshing order list: $error');
          });
        }
      } else {
        debugPrint(
            '⚠️ [OrderPollingService] Stream not found for key: $streamKey');
        debugPrint(
            '⚠️ [OrderPollingService] Available streams: ${_orderStreams.keys.toList()}');
      }
    } catch (e, stackTrace) {
      debugPrint(
          '❌ [OrderPollingService] Error handling WebSocket order update: $e');
      debugPrint('❌ [OrderPollingService] Stack trace: $stackTrace');
    }
  }

  /// Handle WebSocket new order
  void _handleWebSocketNewOrder(Map<String, dynamic> data) {
    try {
      // New orders are broadcast to all drivers
      // The driver app will filter based on location/distance
      // Trigger a refresh of all active streams, but debounced to prevent too many calls
      for (var entry in _orderStreams.entries) {
        final streamKey = entry.key;
        // Extract driverId from streamKey (format: driverId-statusKey)
        final parts = streamKey.split('-');
        if (parts.isNotEmpty) {
          final driverId = parts[0];
          final statuses = parts.length > 1 ? parts[1].split(',') : null;
          _fetchAndEmitIfNeeded(streamKey, driverId, statuses);
        }
      }
    } catch (e) {
      debugPrint('Error handling WebSocket new order: $e');
    }
  }

  /// Stop order stream for a specific stream
  void stopPolling({
    required String driverId,
    List<String>? statuses,
  }) {
    final streamKey = _getStreamKey(driverId, statuses);
    _orderStreams[streamKey]?.close();
    _orderStreams.remove(streamKey);
    _hasInitialFetch.remove(streamKey);
    _lastFetchTime.remove(streamKey);
    _isFetching.remove(streamKey);
    _lastEmittedData.remove(streamKey);
  }

  /// Stop all order streams
  void stopAllPolling() {
    for (var controller in _orderStreams.values) {
      controller.close();
    }
    _orderStreams.clear();
    _hasInitialFetch.clear();
    _lastFetchTime.clear();
    _isFetching.clear();
    _lastEmittedData.clear();
  }

  /// Force refresh orders for a specific stream
  Future<void> forceRefresh({
    required String driverId,
    List<String>? statuses,
    bool? paymentStatus,
  }) async {
    final streamKey = _getStreamKey(driverId, statuses);
    if (_orderStreams.containsKey(streamKey)) {
      debugPrint(
          '🔄 [OrderPollingService] Force refreshing orders for stream: $streamKey');
      await _fetchAndEmit(streamKey, driverId, statuses);
    }
  }

  /// Fetch and emit only if enough time has passed since last fetch (debounce)
  Future<void> _fetchAndEmitIfNeeded(
      String streamKey, String driverId, List<String>? statuses) async {
    // Check if we're already fetching
    if (_isFetching[streamKey] == true) {
      debugPrint(
          '⏭️ [OrderPollingService] Fetch already in progress for $streamKey, skipping...');
      return;
    }

    // Check if enough time has passed since last fetch
    final lastFetch = _lastFetchTime[streamKey];
    if (lastFetch != null) {
      final timeSinceLastFetch = DateTime.now().difference(lastFetch);
      if (timeSinceLastFetch < _minFetchInterval) {
        debugPrint(
            '⏭️ [OrderPollingService] Too soon since last fetch (${timeSinceLastFetch.inSeconds}s), skipping...');
        return;
      }
    }

    await _fetchAndEmit(streamKey, driverId, statuses);
  }

  /// Fetch orders and emit to stream
  Future<void> _fetchAndEmit(
      String streamKey, String driverId, List<String>? statuses) async {
    // Mark as fetching
    _isFetching[streamKey] = true;
    _lastFetchTime[streamKey] = DateTime.now();

    try {
      // Get numeric MySQL driver ID from API service (not Firebase UID)
      final numericDriverId = await _apiService.getUserId();
      debugPrint(
          '🔍 [OrderPollingService] Fetching orders for driver ID: $numericDriverId (streamKey: $streamKey)');

      if (numericDriverId == null || numericDriverId.isEmpty) {
        debugPrint(
            '⚠️ [OrderPollingService] No numeric driver ID found, cannot fetch orders');
        _orderStreams[streamKey]?.add([]);
        return;
      }

      final queryParams = <String, String>{
        'driver_id': numericDriverId, // Use numeric MySQL ID, not Firebase UID
      };

      if (statuses != null && statuses.isNotEmpty) {
        queryParams['status'] = statuses.join(',');
        debugPrint(
            '🔍 [OrderPollingService] Filtering by statuses: ${statuses.join(", ")}');
      }

      // Log every fetch (since we're only fetching once + on WebSocket events)
      debugPrint(
          '🔵 [OrderPollingService] API Request: GET /orders?${queryParams.entries.map((e) => "${e.key}=${e.value}").join("&")}');
      _fetchCount = (_fetchCount ?? 0) + 1;

      final response = await _apiService.get<List<dynamic>>(
        '/orders',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          // API service already extracts 'data' field, so we receive List directly
          if (data is List) {
            debugPrint(
                '✅ [OrderPollingService] Received List with ${data.length} items');
            return data;
          }
          // Fallback if structure is different
          if (data is Map && data.containsKey('data') && data['data'] is List) {
            final list = data['data'] as List;
            debugPrint(
                '✅ [OrderPollingService] Received Map with data field containing ${list.length} items');
            return list;
          }
          // Always log errors
          debugPrint(
              '⚠️ [OrderPollingService] Unexpected response format: ${data.runtimeType}, data: $data');
          return [];
        },
      );

      debugPrint(
          '📥 [OrderPollingService] API Response: success=${response.success}, hasData=${response.data != null}, dataLength=${response.data?.length ?? 0}');

      if (response.success && response.data != null) {
        final ordersList = response.data!;
        final orders = <OrderModel>[];

        debugPrint(
            '📊 [OrderPollingService] Processing ${ordersList.length} orders from API for driver $numericDriverId');

        for (var orderData in ordersList) {
          try {
            final order =
                await _convertToOrderModel(orderData as Map<String, dynamic>);
            if (order != null) {
              orders.add(order);
            }
          } catch (e) {
            debugPrint('⚠️ [OrderPollingService] Error converting order: $e');
          }
        }

        // Filter by statuses if provided
        if (statuses != null && statuses.isNotEmpty) {
          final beforeFilter = orders.length;
          debugPrint(
              '🔍 [OrderPollingService] Before filtering: ${orders.length} orders');
          debugPrint(
              '🔍 [OrderPollingService] Looking for statuses: ${statuses.join(", ")}');
          orders.removeWhere((order) => !statuses.contains(order.status));
          debugPrint(
              '🔍 [OrderPollingService] After filtering: ${orders.length} orders (removed ${beforeFilter - orders.length})');
        }

        // Sort by created date (newest first)
        orders.sort((a, b) {
          if (a.createdDate == null || b.createdDate == null) return 0;
          return b.createdDate!.compareTo(a.createdDate!);
        });

        debugPrint(
            '✅ [OrderPollingService] Emitting ${orders.length} orders to stream $streamKey');

        // Store last emitted data for new listeners
        _lastEmittedData[streamKey] = orders;
        _orderStreams[streamKey]?.add(orders);
      } else {
        // If API call failed but returned success=false, emit empty list
        debugPrint('API returned success=false: ${response.message}');
        _lastEmittedData[streamKey] = [];
        _orderStreams[streamKey]?.add([]);
      }
    } catch (e) {
      debugPrint('Error polling orders: $e');
      // Emit empty list on error instead of Firebase fallback
      // This prevents UI from breaking while showing that data couldn't be loaded
      _lastEmittedData[streamKey] = [];
      _orderStreams[streamKey]?.add([]);
    } finally {
      // Mark as not fetching
      _isFetching[streamKey] = false;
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
