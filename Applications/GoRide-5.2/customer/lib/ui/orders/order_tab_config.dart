import 'package:customer/constant/constant.dart';

/// Configuration for order tabs in My Rides screen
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

/// Tab configurations for My Rides screen
class OrderTabConfig {
  static List<OrderTab> get tabs => [
    OrderTab(
      id: 'all',
      label: 'All',
      statuses: [
        Constant.ridePlaced,
        Constant.driverAccepted,
        Constant.driverArrived,
        Constant.rideStarted,
        Constant.rideInProgress,
        Constant.rideActive,
        Constant.rideComplete,
      ],
    ),
    OrderTab(
      id: 'placed',
      label: 'Placed',
      statuses: [Constant.ridePlaced],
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

  /// Get tab index for a given order status
  static int getTabIndexForStatus(String status) {
    for (int i = 0; i < tabs.length; i++) {
      if (tabs[i].statuses.contains(status)) {
        return i;
      }
    }
    // Default to "All" tab if status not found
    return 0;
  }

  /// Get tab ID for a given order status
  static String? getTabIdForStatus(String status) {
    for (var tab in tabs) {
      if (tab.statuses.contains(status)) {
        return tab.id;
      }
    }
    return null;
  }
}

