import 'package:driver/constant/constant.dart';

/// Configuration for order tabs in My Orders screen (Driver App)
class OrderTab {
  final String id;
  final String label;
  final List<String> statuses;
  final bool? paymentStatus; // null = all, true = paid only, false = unpaid only

  OrderTab({
    required this.id,
    required this.label,
    required this.statuses,
    this.paymentStatus,
  });
}

/// Tab configurations for My Orders screen (Driver App)
class OrderTabConfig {
  static List<OrderTab> get tabs => [
    OrderTab(
      id: 'all',
      label: 'All',
      statuses: [
        Constant.driverAccepted,
        Constant.driverArrived,
        Constant.rideStarted,
        Constant.rideInProgress,
        Constant.rideActive,
        Constant.rideComplete,
        Constant.rideHoldAccepted,
        Constant.rideHold,
      ],
    ),
    OrderTab(
      id: 'accepted',
      label: 'Accepted',
      statuses: [Constant.driverAccepted],
    ),
    OrderTab(
      id: 'arrived',
      label: 'Arrived',
      statuses: [Constant.driverArrived],
    ),
    OrderTab(
      id: 'started',
      label: 'Started',
      statuses: [Constant.rideStarted],
    ),
    OrderTab(
      id: 'in_progress',
      label: 'In Progress',
      statuses: [Constant.rideInProgress, Constant.rideActive],
    ),
    OrderTab(
      id: 'completed',
      label: 'Completed',
      statuses: [Constant.rideComplete],
      paymentStatus: true, // Only show paid completed orders
    ),
    OrderTab(
      id: 'cancelled',
      label: 'Cancelled',
      statuses: [Constant.rideCanceled, Constant.rideRejected],
    ),
  ];

  /// Get tab by ID
  static OrderTab? getTabById(String id) {
    try {
      return tabs.firstWhere((tab) => tab.id == id);
    } catch (e) {
      return null;
    }
  }
}

