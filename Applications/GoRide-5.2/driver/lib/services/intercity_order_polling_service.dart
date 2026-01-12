import 'dart:async';
import 'package:driver/model/intercity_order_model.dart';
import 'package:driver/model/api/intercity_order_api_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:flutter/foundation.dart';

/// Service for polling intercity order updates in real-time
class IntercityOrderPollingService {
  static IntercityOrderPollingService? _instance;
  static IntercityOrderPollingService get instance {
    _instance ??= IntercityOrderPollingService._();
    return _instance!;
  }

  IntercityOrderPollingService._();

  final ApiService _apiService = ApiService.instance;
  Timer? _pollingTimer;
  final Map<String, StreamController<List<InterCityOrderModel>>> _orderStreams = {};
  final Map<String, int> _errorCounts = {};
  bool _isPolling = false;
  
  // Polling interval (default: 5 seconds)
  Duration _pollingInterval = const Duration(seconds: 5);
  static const int _maxErrorsBeforeBackoff = 3;
  static const Duration _maxPollingInterval = Duration(seconds: 30);

  /// Start polling intercity orders for a specific driver
  Stream<List<InterCityOrderModel>> startPolling({
    required String driverId,
    List<String>? statuses,
    String? intercityServiceId,
    Duration? interval,
  }) {
    final streamKey = _getStreamKey(driverId, statuses, intercityServiceId);
    
    if (_orderStreams.containsKey(streamKey)) {
      return _orderStreams[streamKey]!.stream;
    }

    final controller = StreamController<List<InterCityOrderModel>>.broadcast();
    _orderStreams[streamKey] = controller;

    if (interval != null) {
      _pollingInterval = interval;
    }

    _startPolling(streamKey, driverId, statuses, intercityServiceId);

    return controller.stream;
  }

  /// Stop polling for a specific stream
  void stopPolling({
    required String driverId,
    List<String>? statuses,
    String? intercityServiceId,
  }) {
    final streamKey = _getStreamKey(driverId, statuses, intercityServiceId);
    _orderStreams[streamKey]?.close();
    _orderStreams.remove(streamKey);
    _errorCounts.remove(streamKey);

    if (_orderStreams.isEmpty) {
      _pollingTimer?.cancel();
      _pollingTimer = null;
      _isPolling = false;
      _pollingInterval = const Duration(seconds: 5);
    }
  }

  /// Stop all polling
  void stopAllPolling() {
    for (var controller in _orderStreams.values) {
      controller.close();
    }
    _orderStreams.clear();
    _errorCounts.clear();
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isPolling = false;
  }

  /// Start the polling loop
  void _startPolling(String streamKey, String driverId, List<String>? statuses, String? intercityServiceId) {
    if (_isPolling) return;

    _isPolling = true;
    _pollingTimer = Timer.periodic(_pollingInterval, (_) async {
      await _fetchAndEmit(streamKey, driverId, statuses, intercityServiceId);
    });

    // Initial fetch
    _fetchAndEmit(streamKey, driverId, statuses, intercityServiceId);
  }

  /// Fetch orders and emit to stream
  Future<void> _fetchAndEmit(String streamKey, String driverId, List<String>? statuses, String? intercityServiceId) async {
    try {
      final queryParams = <String, String>{
        'driver_id': driverId,
      };

      if (statuses != null && statuses.isNotEmpty) {
        queryParams['status'] = statuses.join(',');
      }

      if (intercityServiceId != null) {
        queryParams['intercity_service_id'] = intercityServiceId;
      }

      final response = await _apiService.get<List<dynamic>>(
        '/intercity-orders',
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
        _errorCounts[streamKey] = 0;
        
        final orders = <InterCityOrderModel>[];
        
        for (var orderData in response.data!) {
          try {
            final order = IntercityOrderApiModel.fromApiJson(orderData as Map<String, dynamic>);
            if (order != null) {
              orders.add(order);
            }
          } catch (e) {
            debugPrint('Error converting intercity order: $e');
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
        _errorCounts[streamKey] = (_errorCounts[streamKey] ?? 0) + 1;
        _adjustPollingInterval(streamKey);
        debugPrint('API returned success=false: ${response.message}');
      }
    } catch (e) {
      _errorCounts[streamKey] = (_errorCounts[streamKey] ?? 0) + 1;
      _adjustPollingInterval(streamKey);
      debugPrint('Error polling intercity orders: $e');
    }
  }

  /// Adjust polling interval based on error count
  void _adjustPollingInterval(String streamKey) {
    final errorCount = _errorCounts[streamKey] ?? 0;
    if (errorCount >= _maxErrorsBeforeBackoff) {
      final newInterval = Duration(
        seconds: (_pollingInterval.inSeconds * (1 << (errorCount - _maxErrorsBeforeBackoff))).clamp(
          _pollingInterval.inSeconds,
          _maxPollingInterval.inSeconds,
        ),
      );
      if (newInterval != _pollingInterval) {
        debugPrint('Increasing polling interval to ${newInterval.inSeconds}s due to errors');
        _pollingInterval = newInterval;
      }
    }
  }

  /// Generate stream key
  String _getStreamKey(String driverId, List<String>? statuses, String? intercityServiceId) {
    final statusKey = statuses?.join(',') ?? 'all';
    final serviceKey = intercityServiceId ?? 'all';
    return '$driverId-$statusKey-$serviceKey';
  }

  /// Dispose resources
  void dispose() {
    stopAllPolling();
  }
}










