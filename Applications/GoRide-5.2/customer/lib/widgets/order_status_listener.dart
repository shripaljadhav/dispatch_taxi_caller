import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/ui/orders/order_details_screen.dart';
import 'package:get/get.dart';

/// Real-time Order Status Listener for Customer App
/// Checks order status every 3 seconds and updates UI accordingly
class OrderStatusListener {
  Timer? _statusTimer;
  final String orderId;
  final Function(OrderStatus) onStatusChanged;
  final Function(Driver)? onDriverAssigned;
  final Function()? onNoDriverFound;
  final Function()? onCancelled;

  OrderStatusListener({
    required this.orderId,
    required this.onStatusChanged,
    this.onDriverAssigned,
    this.onNoDriverFound,
    this.onCancelled,
  });

  /// Start listening for order status changes
  void start() {
    // Check immediately
    _checkStatus();

    // Then check every 3 seconds
    _statusTimer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) => _checkStatus(),
    );
  }

  Future<void> _checkStatus() async {
    try {
      final order = await ApiRepository().getOrderById(orderId);
      if (order == null) return;

      // Map order status to OrderStatus enum
      OrderStatus status;
      if (order.status == 'Ride Placed') {
        status = OrderStatus.ridePlaced;
      } else if (order.status == 'Driver Accepted' || 
                 order.status == 'Driver Arrived' ||
                 order.status == 'Ride InProgress' || 
                 order.status == 'Ride Active' ||
                 order.status == 'Ride Started') {
        status = OrderStatus.rideAccepted;
      } else if (order.status == 'Ride Completed') {
        status = OrderStatus.rideCompleted;
      } else if (order.status == 'Ride Canceled' || order.status == 'Ride Cancelled') {
        status = OrderStatus.cancelled;
      } else {
        status = OrderStatus.ridePlaced;
      }

      // Notify status changed
      onStatusChanged(status);

      // Handle specific status changes
      final hasDriver = (order.driverId != null && order.driverId!.isNotEmpty) ||
                        (order.acceptedDriverId != null && order.acceptedDriverId!.isNotEmpty);
      
      if (hasDriver && order.driverId != null) {
        // Fetch driver details
        final driver = await ApiRepository().getDriver(order.driverId!);
        if (driver != null) {
          stop();
          onDriverAssigned?.call(Driver(
            id: driver.id ?? '',
            fullName: driver.fullName ?? '',
            phoneNumber: driver.phoneNumber ?? '',
            profilePic: driver.profilePic,
            rating: double.tryParse(driver.reviewsSum ?? '0') ?? 0.0,
            vehicleName: driver.vehicleInformation?.vehicleName ?? '',
            vehicleNumber: driver.vehicleInformation?.vehicleNumber ?? '',
            currentLatitude: driver.currentLatitude ?? 0.0,
            currentLongitude: driver.currentLongitude ?? 0.0,
          ));
        }
      } else if (status == OrderStatus.cancelled) {
        stop();
        onCancelled?.call();
      }
      // Note: We don't have a "noDriverAvailable" status in the current system
      // This would need to be handled by timeout logic elsewhere
    } catch (e) {
      debugPrint('❌ [OrderStatusListener] Error checking order status: $e');
    }
  }

  /// Stop listening
  void stop() {
    _statusTimer?.cancel();
    _statusTimer = null;
  }
}

/// Searching Driver Bottom Sheet with Real-time Updates
class SearchingDriverBottomSheet extends StatefulWidget {
  final String orderId;
  final VoidCallback? onCancel;

  const SearchingDriverBottomSheet({
    Key? key,
    required this.orderId,
    this.onCancel,
  }) : super(key: key);

  @override
  State<SearchingDriverBottomSheet> createState() =>
      _SearchingDriverBottomSheetState();
}

class _SearchingDriverBottomSheetState
    extends State<SearchingDriverBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  OrderStatusListener? _statusListener;
  String _statusMessage = 'Searching for nearby drivers...';
  int _secondsElapsed = 0;
  Timer? _elapsedTimer;

  @override
  void initState() {
    super.initState();

    // Setup loading animation
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Start elapsed time counter
    _elapsedTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (mounted) {
          setState(() => _secondsElapsed++);
          _updateStatusMessage();
        }
      },
    );

    // Start listening for status changes
    _statusListener = OrderStatusListener(
      orderId: widget.orderId,
      onStatusChanged: (status) {
        if (mounted) {
          _updateStatusMessage();
        }
      },
      onDriverAssigned: (driver) {
        if (mounted) {
          Navigator.pop(context);
          _showDriverFoundScreen(driver);
        }
      },
      onNoDriverFound: () {
        if (mounted) {
          Navigator.pop(context);
          _showNoDriverDialog();
        }
      },
      onCancelled: () {
        if (mounted) {
          Navigator.pop(context);
          _showCancelledDialog();
        }
      },
    );

    _statusListener!.start();
  }

  void _updateStatusMessage() {
    if (_secondsElapsed < 10) {
      _statusMessage = 'Searching for nearby drivers...';
    } else if (_secondsElapsed < 30) {
      _statusMessage = 'Finding the best driver for you...';
    } else if (_secondsElapsed < 60) {
      _statusMessage = 'Still searching... This may take a moment';
    } else {
      _statusMessage = 'Expanding search to nearby areas...';
    }
  }

  void _showDriverFoundScreen(Driver driver) async {
    // Get the order to pass to OrderDetailsScreen
    final order = await ApiRepository().getOrderById(widget.orderId);
    if (order != null && mounted) {
      // Navigate to order details screen using GetX
      Get.to(() => OrderDetailsScreen(), arguments: {
        'orderModel': order,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Driver found! ${driver.fullName} (${driver.rating.toStringAsFixed(1)}⭐)',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showNoDriverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.orange),
            SizedBox(width: 12),
            Text('No Drivers Available'),
          ],
        ),
        content: const Text(
          'Sorry, no drivers are available in your area right now. '
          'Please try again in a few minutes or check surge pricing areas.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back
            },
            child: const Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back
              // User can retry by creating a new order from the booking screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCancelledDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Ride Cancelled'),
        content: const Text('Your ride has been cancelled.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCancel() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Ride?'),
        content: const Text(
          'Are you sure you want to cancel this ride request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('NO'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('YES, CANCEL'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final order = await ApiRepository().getOrderById(widget.orderId);
        if (order != null) {
          await ApiRepository().updateOrder(widget.orderId, {
            ...order.toJson(),
            'status': 'Ride Canceled',
          });
        }
        Navigator.pop(context);
        widget.onCancel?.call();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ride cancelled successfully'),
            backgroundColor: Colors.orange,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _statusListener?.stop();
    _animationController.dispose();
    _elapsedTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated loading indicator
          RotationTransition(
            turns: _animationController,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue, width: 3),
                gradient: LinearGradient(
                  colors: [
                    Colors.blue,
                    Colors.blue.withOpacity(0.3),
                  ],
                ),
              ),
              child: const Icon(
                Icons.search,
                size: 40,
                color: Colors.blue,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Status message
          Text(
            _statusMessage,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Elapsed time
          Text(
            '${_secondsElapsed}s elapsed',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),

          // Tips
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'We\'re notifying all nearby drivers. You\'ll be connected soon!',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Cancel button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _handleCancel,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.red),
              ),
              child: const Text(
                'CANCEL RIDE',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper function to show searching bottom sheet
void showSearchingDriverSheet({
  required BuildContext context,
  required String orderId,
  VoidCallback? onCancel,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (context) => SearchingDriverBottomSheet(
      orderId: orderId,
      onCancel: onCancel,
    ),
  );
}

enum OrderStatus {
  ridePlaced,
  rideAccepted,
  driverEnRoute,
  driverArrived,
  rideStarted,
  rideCompleted,
  noDriverAvailable,
  cancelled,
}

class Driver {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? profilePic;
  final double rating;
  final String vehicleName;
  final String vehicleNumber;
  final double currentLatitude;
  final double currentLongitude;

  Driver({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.profilePic,
    required this.rating,
    required this.vehicleName,
    required this.vehicleNumber,
    required this.currentLatitude,
    required this.currentLongitude,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'].toString(),
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      profilePic: json['profile_pic'],
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      vehicleName: json['vehicle_name'] ?? '',
      vehicleNumber: json['vehicle_number'] ?? '',
      currentLatitude: (json['current_latitude'] as num?)?.toDouble() ?? 0.0,
      currentLongitude: (json['current_longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }
}


