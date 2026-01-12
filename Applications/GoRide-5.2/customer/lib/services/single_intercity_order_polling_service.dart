import 'dart:async';
import 'package:customer/model/intercity_order_model.dart';
import 'package:customer/model/api/intercity_order_api_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/foundation.dart';

/// Service for polling a single intercity order in real-time
class SingleIntercityOrderPollingService {
  static SingleIntercityOrderPollingService? _instance;
  static SingleIntercityOrderPollingService get instance {
    _instance ??= SingleIntercityOrderPollingService._();
    return _instance!;
  }

  SingleIntercityOrderPollingService._();

  final ApiService _apiService = ApiService.instance;
  final Map<String, Timer> _pollingTimers = {};
  final Map<String, StreamController<InterCityOrderModel?>> _orderStreams = {};
  
  // Polling interval (default: 3 seconds for single order)
  Duration _pollingInterval = const Duration(seconds: 3);

  /// Start polling a single intercity order
  Stream<InterCityOrderModel?> startPolling({
    required String orderId,
    Duration? interval,
  }) {
    if (_orderStreams.containsKey(orderId)) {
      return _orderStreams[orderId]!.stream;
    }

    final controller = StreamController<InterCityOrderModel?>.broadcast();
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
        '/intercity-orders/$orderId',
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
          final order = IntercityOrderApiModel.fromApiJson(response.data!);
          _orderStreams[orderId]?.add(order);
        } catch (e) {
          debugPrint('Error converting intercity order: $e');
          _orderStreams[orderId]?.add(null);
        }
      } else {
        debugPrint('API returned success=false for intercity order $orderId: ${response.message}');
      }
    } catch (e) {
      debugPrint('Error polling intercity order $orderId: $e');
    }
  }

  /// Dispose resources
  void dispose() {
    stopAllPolling();
  }
}










