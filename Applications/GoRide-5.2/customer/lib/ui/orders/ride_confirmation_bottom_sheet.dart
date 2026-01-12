import 'dart:async';
import 'dart:math' as math;

import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/booking_flow_controller.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/order_polling_service.dart';
import 'package:customer/services/single_order_polling_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/ui/orders/order_details_screen.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Ride Confirmation Bottom Sheet (Ola/Uber style)
/// Shows animated "Searching for driver" with pulsing animation
class RideConfirmationBottomSheet extends StatefulWidget {
  final OrderModel orderModel;

  const RideConfirmationBottomSheet({
    super.key,
    required this.orderModel,
  });

  @override
  State<RideConfirmationBottomSheet> createState() =>
      _RideConfirmationBottomSheetState();
}

class _RideConfirmationBottomSheetState
    extends State<RideConfirmationBottomSheet> with TickerProviderStateMixin {
  final ApiRepository _api = ApiRepository();
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late AnimationController _carMoveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _carMoveAnimation;
  Timer? _autoCancelTimer;
  DateTime? _orderCreatedTime;
  bool _isCancelling = false;
  bool _hasNavigated = false; // Prevent multiple navigations

  @override
  void initState() {
    super.initState();

    // Record order creation time for auto-cancellation
    _orderCreatedTime = DateTime.now();

    // Pulse animation for searching indicator
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

      // Rotation animation for searching circles
      _rotationController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 3),
      )..repeat();

      _rotationAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
        CurvedAnimation(parent: _rotationController, curve: Curves.linear),
      );

      // Car moving animation - car moves in a circular/elliptical path
      _carMoveController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 4),
      )..repeat();

      _carMoveAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
        CurvedAnimation(parent: _carMoveController, curve: Curves.linear),
      );

    // Auto-cancel after 2 minutes (120 seconds) if no driver found
    // Similar to Ola/Uber behavior
    // Use periodic timer to check every 10 seconds, then cancel after 2 minutes
    _autoCancelTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      final elapsed = DateTime.now().difference(_orderCreatedTime!);
      if (elapsed.inSeconds >= 120) {
        // 2 minutes have passed
        timer.cancel();
        _autoCancelIfNoDriver();
      } else {
        // Check if driver was found before 2 minutes
        _checkIfDriverFound();
      }
    });
  }

  @override
  void dispose() {
    _autoCancelTimer?.cancel();
    _pulseController.dispose();
    _rotationController.dispose();
    _carMoveController.dispose();
    super.dispose();
  }

  /// Check if driver was found (to cancel timer early)
  Future<void> _checkIfDriverFound() async {
    if (widget.orderModel.id == null || widget.orderModel.id!.isEmpty) {
      return;
    }

    try {
      final currentOrder =
          await _api.getOrderById(widget.orderModel.id!);
      if (currentOrder == null) return;

      final hasDriver =
          currentOrder.driverId != null && currentOrder.driverId!.isNotEmpty ||
              (currentOrder.acceptedDriverId != null &&
                  currentOrder.acceptedDriverId!.isNotEmpty);

      // If driver found, cancel the auto-cancel timer
      if (hasDriver) {
        _autoCancelTimer?.cancel();
      }
    } catch (e) {
      // Ignore errors in periodic check
    }
  }

  /// Auto-cancel ride if no driver found after 2 minutes
  Future<void> _autoCancelIfNoDriver() async {
    if (_isCancelling) return;

    // Check if order ID is available
    if (widget.orderModel.id == null || widget.orderModel.id!.isEmpty) {
      print('⚠️ [AutoCancel] Order ID is null or empty');
      return;
    }

    print('⏰ [AutoCancel] Checking order after 2 minutes: ${widget.orderModel.id}');

    try {
      // Check if driver was assigned
      final currentOrder =
          await _api.getOrderById(widget.orderModel.id!);
      if (currentOrder == null) {
        print('⚠️ [AutoCancel] Order not found');
        return;
      }

      print('📋 [AutoCancel] Current order status: ${currentOrder.status}');
      print('📋 [AutoCancel] Driver ID: ${currentOrder.driverId}');
      print('📋 [AutoCancel] Accepted Driver ID: ${currentOrder.acceptedDriverId}');

      final hasDriver =
          (currentOrder.driverId != null && currentOrder.driverId!.isNotEmpty) ||
              (currentOrder.acceptedDriverId != null &&
                  currentOrder.acceptedDriverId!.isNotEmpty);

      // Check various "Ride Placed" status variations
      final isRidePlaced = currentOrder.status == Constant.ridePlaced ||
          currentOrder.status?.toLowerCase() == 'ride placed' ||
          currentOrder.status?.toLowerCase() == 'rideplaced';

      print('🚗 [AutoCancel] Has driver: $hasDriver, Is ride placed: $isRidePlaced');

      // Only cancel if no driver found and order is still in "Ride Placed" status
      if (!hasDriver && isRidePlaced) {
        print('❌ [AutoCancel] No driver found, cancelling ride...');
        _isCancelling = true;

        if (mounted) {
          ShowToastDialog.showLoader('No driver found. Cancelling ride...'.tr);
        }

        try {
          final apiService = ApiService.instance;
          final response = await apiService.post<Map<String, dynamic>>(
            '/mobile/rides/${widget.orderModel.id}/cancel',
            body: {'reason': 'Auto-cancelled: No driver found within 2 minutes'},
            requireAuth: true,
          );

          print('✅ [AutoCancel] API cancellation response: ${response.success}');

          if (mounted) {
            ShowToastDialog.closeLoader();
            ShowToastDialog.showToast(
                'Ride cancelled automatically - No driver found'.tr);
            
            // Reset booking controller state
            final bookingController = Get.find<BookingFlowController>();
            bookingController.lastCreatedOrderId.value = '';
            bookingController.lastOrderCreatedAt = null;
            
            Get.back(); // Close bottom sheet
            Get.back(); // Go back to booking screen
          }
        } catch (e) {
          print('❌ [AutoCancel] API cancellation failed: $e');
          if (mounted) {
            ShowToastDialog.closeLoader();
            currentOrder.status = Constant.rideCanceled;
            await _api.updateOrder(currentOrder.id!, currentOrder.toJson());
            
            // Reset booking controller state
            final bookingController = Get.find<BookingFlowController>();
            bookingController.lastCreatedOrderId.value = '';
            bookingController.lastOrderCreatedAt = null;
            
            ShowToastDialog.showToast(
                'Ride cancelled automatically - No driver found'.tr);
            Get.back(); // Close bottom sheet
            Get.back(); // Go back to booking screen
          }
        }
      } else {
        print('✅ [AutoCancel] Driver found or ride already processed, skipping cancellation');
      }
    } catch (e) {
      print('❌ [AutoCancel] Error checking order: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return WillPopScope(
      onWillPop: () async {
        // Prevent accidental dismissal - show confirmation
        final shouldDismiss = await Get.dialog<bool>(
              AlertDialog(
                title: Text('Cancel Ride Search?'.tr),
                content: Text(
                    'Are you sure you want to cancel the driver search?'.tr),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(result: false),
                    child: Text('No, Keep Searching'.tr),
                  ),
                  TextButton(
                    onPressed: () => Get.back(result: true),
                    child: Text('Yes, Cancel'.tr,
                        style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ) ??
            false;

        if (shouldDismiss) {
          // Cancel the ride if user confirms
          await _cancelOrder(widget.orderModel,
              reason: 'Cancelled by user - dismissed bottom sheet');
        }

        return shouldDismiss;
      },
      child: PopScope(
        canPop: false, // Prevent back button from dismissing
        child: Container(
          height:
              MediaQuery.of(context).size.height * 0.5, // Fixed height at 50%
          child: StreamBuilder<OrderModel?>(
            stream: SingleOrderPollingService.instance.startPolling(
              orderId: widget.orderModel.id!,
            ),
            builder: (context, snapshot) {
              final currentOrder = snapshot.hasData && snapshot.data != null
                  ? snapshot.data!
                  : widget.orderModel;

              // Check for driver assignment - also check status
              // Handle both string and numeric driverId
              final driverIdStr = currentOrder.driverId?.toString().trim() ?? '';
              final hasDriver = (driverIdStr.isNotEmpty && driverIdStr != 'null') ||
                  (currentOrder.acceptedDriverId != null &&
                      currentOrder.acceptedDriverId!.isNotEmpty);
              
              // Also check if status indicates driver was accepted
              final driverAccepted = currentOrder.status == 'Driver Accepted' ||
                  currentOrder.status == 'Driver Arrived' ||
                  currentOrder.status == 'Ride Started' ||
                  currentOrder.status == Constant.driverAccepted ||
                  currentOrder.status == Constant.driverArrived ||
                  currentOrder.status == Constant.rideStarted;

              // Debug logging - check raw data
              debugPrint('🔍 [RideConfirmation] Order ID: ${currentOrder.id}, Status: ${currentOrder.status}');
              debugPrint('🔍 [RideConfirmation] DriverId: ${currentOrder.driverId} (type: ${currentOrder.driverId.runtimeType})');
              debugPrint('🔍 [RideConfirmation] AcceptedDriverId: ${currentOrder.acceptedDriverId}');
              debugPrint('🔍 [RideConfirmation] HasDriver: $hasDriver, DriverAccepted: $driverAccepted');

              // Auto-navigate when driver is found or status indicates driver accepted
              if ((hasDriver || driverAccepted) && !_hasNavigated) {
                debugPrint('✅ [RideConfirmation] Driver found! Navigating to order details...');
                // Cancel auto-cancel timer since driver was found
                _autoCancelTimer?.cancel();
                _hasNavigated = true; // Prevent multiple navigations

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  // Close bottom sheet first, then navigate
                  if (Get.isBottomSheetOpen == true || Navigator.canPop(context)) {
                    Get.back(); // Close bottom sheet
                  }
                  // Small delay to ensure bottom sheet is closed
                  Future.delayed(const Duration(milliseconds: 100), () {
                    Get.off(() => OrderDetailsScreen(), arguments: {
                      'orderModel': currentOrder,
                    });
                  });
                });
              }

              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Colors.grey[50]!,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 25,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Drag Handle
                    Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 10,
                          bottom: 20 + MediaQuery.of(context).padding.bottom,
                        ),
                        child: Column(
                          children: [
                            // Animated Searching Indicator (Ola/Uber style)
                            _buildSearchingAnimation(),

                            const SizedBox(height: 24),

                            // Booking Confirmed Card
                            _buildBookingConfirmedCard(themeChange),

                            const SizedBox(height: 20),

                            // Location Details
                            _buildLocationDetails(currentOrder, themeChange),

                            const SizedBox(height: 20),

                            // Ride Details Card
                            _buildRideDetailsCard(currentOrder, themeChange),

                            const SizedBox(height: 20),

                            // Cancel Button
                            ButtonThem.buildBorderButton(
                              context,
                              title: 'Cancel Ride'.tr,
                              btnHeight: 50,
                              onPress: () => _showCancelConfirmation(
                                  context, currentOrder),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Build animated searching indicator (Ola/Uber style)
  Widget _buildSearchingAnimation() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.primary.withOpacity(0.05),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Moving car animation with radar circles
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer rotating radar circle
                AnimatedBuilder(
                  animation: _rotationAnimation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _rotationAnimation.value,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.1),
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // Inner pulsing radar circle
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 120 * _pulseAnimation.value,
                      height: 120 * _pulseAnimation.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2 * (1 - _pulseAnimation.value * 0.5)),
                          width: 2,
                        ),
                      ),
                    );
                  },
                ),
                // Moving car icon - moves in circular path
                AnimatedBuilder(
                  animation: _carMoveAnimation,
                  builder: (context, child) {
                    // Calculate position on circular path
                    final radius = 60.0;
                    final x = radius * math.cos(_carMoveAnimation.value);
                    final y = radius * math.sin(_carMoveAnimation.value);
                    // Calculate rotation to face direction of movement
                    final carRotation = _carMoveAnimation.value + math.pi / 2;
                    
                    return Transform.translate(
                      offset: Offset(x, y),
                      child: Transform.rotate(
                        angle: carRotation,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.5),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_taxi,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Searching text with better styling
          Text(
            'Searching for driver...'.tr,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(height: 10),

          // Animated dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAnimatedDot(0),
              const SizedBox(width: 8),
              _buildAnimatedDot(1),
              const SizedBox(width: 8),
              _buildAnimatedDot(2),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            'This may take 2-5 minutes'.tr,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Build animated dot for loading indicator
  Widget _buildAnimatedDot(int index) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final delay = index * 0.3;
        final animationValue = ((_pulseController.value + delay) % 1.0);
        final opacity = (animationValue < 0.5)
            ? animationValue * 2
            : (1 - animationValue) * 2;

        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.3 + (opacity * 0.7)),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  /// Build booking confirmed card
  Widget _buildBookingConfirmedCard(DarkThemeProvider themeChange) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.15),
            AppColors.primary.withOpacity(0.08),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booking Confirmed!'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'We are searching for a driver near you'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build location details
  Widget _buildLocationDetails(
      OrderModel order, DarkThemeProvider themeChange) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  order.sourceLocationName ?? 'Pickup Location'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (order.destinationLocationName != null) ...[
            const SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.only(left: 5),
              width: 2,
              height: 20,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    order.destinationLocationName!,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Build ride details card
  Widget _buildRideDetailsCard(
      OrderModel order, DarkThemeProvider themeChange) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.grey[50]!,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimated Fare'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                Constant.amountShow(amount: order.offerRate ?? '0.00'),
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (order.service != null) ...[
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: order.service!.image != null &&
                      order.service!.image!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        order.service!.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.directions_car,
                              size: 30, color: Colors.grey[400]);
                        },
                      ),
                    )
                  : Icon(Icons.directions_car,
                      size: 30, color: Colors.grey[400]),
            ),
          ],
        ],
      ),
    );
  }

  /// Show cancellation confirmation
  void _showCancelConfirmation(BuildContext context, OrderModel orderModel) {
    Get.dialog(
      AlertDialog(
        title: Text('Cancel Ride?'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to cancel this ride?'.tr),
            const SizedBox(height: 12),
            Text(
              'Cancellation Policy:'.tr,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              '• Cancellation fee may apply if driver is assigned'.tr,
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            Text(
              '• Refund will be processed within 5-7 business days'.tr,
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('No, Keep Searching'.tr),
          ),
          TextButton(
            onPressed: () async {
              Get.back(); // Close dialog
              await _cancelOrder(orderModel);
            },
            child: Text(
              'Yes, Cancel Ride'.tr,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Cancel order via API
  Future<void> _cancelOrder(OrderModel orderModel,
      {String reason = 'Cancelled by user'}) async {
    try {
      ShowToastDialog.showLoader('Cancelling ride...'.tr);

      final apiService = ApiService.instance;
      final orderId = orderModel.id;

      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/rides/$orderId/cancel',
        body: {'reason': reason},
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      ShowToastDialog.closeLoader();

      if (response.success) {
        ShowToastDialog.showToast('Ride cancelled successfully'.tr);
        // Reset order creation tracking in booking controller
        try {
          final bookingController = Get.find<BookingFlowController>();
          bookingController.lastCreatedOrderId.value = '';
          bookingController.lastOrderCreatedAt = null;
        } catch (e) {
          // Controller might not be available, ignore
        }
        Get.back(); // Close bottom sheet
        Get.back(); // Go back to booking screen
      } else {
        // Fallback to Firestore
        try {
          orderModel.status = Constant.rideCanceled;
          orderModel.acceptedDriverId = [];
          await _api.updateOrder(orderModel.id!, orderModel.toJson());
          ShowToastDialog.showToast('Ride cancelled successfully'.tr);
          // Reset order creation tracking
          try {
            final bookingController = Get.find<BookingFlowController>();
            bookingController.lastCreatedOrderId.value = '';
            bookingController.lastOrderCreatedAt = null;
          } catch (e) {
            // Controller might not be available, ignore
          }
          Get.back(); // Close bottom sheet
          Get.back(); // Go back to booking screen
        } catch (e) {
          ShowToastDialog.showToast(
              response.message ?? 'Failed to cancel ride'.tr);
        }
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      // Fallback to Firestore
      try {
        orderModel.status = Constant.rideCanceled;
        orderModel.acceptedDriverId = [];
        await _api.updateOrder(orderModel.id!, orderModel.toJson());
        ShowToastDialog.showToast('Ride cancelled successfully'.tr);
        Get.back(); // Close bottom sheet
      } catch (firestoreError) {
        ShowToastDialog.showToast('Failed to cancel ride'.tr);
      }
    }
  }
}
