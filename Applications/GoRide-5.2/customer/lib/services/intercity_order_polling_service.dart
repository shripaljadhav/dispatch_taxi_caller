import 'dart:async';
import 'package:customer/model/intercity_order_model.dart';
import 'package:customer/services/api_repository.dart';
import 'package:flutter/foundation.dart';

/// Stub service for intercity order polling
/// TODO: Implement proper intercity order polling
class IntercityOrderPollingService {
  static IntercityOrderPollingService? _instance;
  static IntercityOrderPollingService get instance {
    _instance ??= IntercityOrderPollingService._();
    return _instance!;
  }

  IntercityOrderPollingService._();

  final ApiRepository _api = ApiRepository();
  Timer? _pollingTimer;
  final Map<String, StreamController<List<InterCityOrderModel>>> _orderStreams = {};

  /// Start polling for intercity orders
  Stream<List<InterCityOrderModel>> startPolling({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
  }) {
    final streamKey = 'intercity_$userId${statuses?.join('_') ?? ''}_${paymentStatus ?? ''}';
    
    if (_orderStreams.containsKey(streamKey)) {
      return _orderStreams[streamKey]!.stream;
    }

    final controller = StreamController<List<InterCityOrderModel>>.broadcast();
    _orderStreams[streamKey] = controller;

    _startPolling(streamKey, userId, statuses, paymentStatus);

    return controller.stream;
  }

  void _startPolling(String streamKey, String userId, List<String>? statuses, bool? paymentStatus) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      try {
        final orders = await _api.getIntercityOrders(
          userId: userId,
          statuses: statuses,
          paymentStatus: paymentStatus,
        );
        _orderStreams[streamKey]?.add(orders ?? []);
      } catch (e) {
        debugPrint('Error polling intercity orders: $e');
      }
    });
  }

  void stopPolling({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
  }) {
    final streamKey = 'intercity_$userId${statuses?.join('_') ?? ''}_${paymentStatus ?? ''}';
    _orderStreams[streamKey]?.close();
    _orderStreams.remove(streamKey);
    
    if (_orderStreams.isEmpty) {
      _pollingTimer?.cancel();
      _pollingTimer = null;
    }
  }
}


