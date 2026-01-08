import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/ui/dashboard_screen.dart';
import 'package:customer/ui/orders/order_details_screen.dart';
import 'package:customer/ui/booking/booking_flow_screen.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/order_polling_service.dart';
import 'package:customer/services/single_order_polling_service.dart';
import 'package:customer/widget/location_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:customer/utils/DarkThemeProvider.dart';

/// Ride Confirmation/Waiting Screen
/// Shows booking confirmation and driver search status
class RideConfirmationScreen extends StatelessWidget {
  final OrderModel orderModel;

  const RideConfirmationScreen({
    super.key,
    required this.orderModel,
  });
  
  final ApiRepository _api = ApiRepository();

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => _handleBackButton(context, orderModel),
        ),
        title: Text(
          'Ride Confirmation'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: StreamBuilder<OrderModel?>(
        stream: SingleOrderPollingService.instance.startPolling(
          orderId: orderModel.id!,
        ),
        builder: (context, snapshot) {
          // Use passed orderModel as fallback if Firestore doesn't have it yet
          // This handles the case where order was just created via API
          final currentOrder = snapshot.hasData && snapshot.data != null 
              ? snapshot.data! 
              : orderModel;
          
          // Show loader only if we're still waiting for initial connection
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final hasDriver = currentOrder.driverId != null && 
                           currentOrder.driverId!.isNotEmpty ||
                           (currentOrder.acceptedDriverId != null && 
                            currentOrder.acceptedDriverId!.isNotEmpty);

          // If driver is found, navigate to Driver Found screen
          if (hasDriver) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Get.off(() => OrderDetailsScreen(), arguments: {
                'orderModel': currentOrder,
              });
            });
          }

          return Column(
            children: [
              // Map View (centered on pickup location)
              Expanded(
                flex: 3,
                child: Container(
                  color: Colors.grey[200],
                  child: currentOrder.sourceLocationLAtLng != null &&
                          currentOrder.sourceLocationLAtLng!.latitude != null &&
                          currentOrder.sourceLocationLAtLng!.longitude != null
                      ? GoogleMap(
                          key: ValueKey('map_${currentOrder.id}'),
                          initialCameraPosition: CameraPosition(
                            target: LatLng(
                              currentOrder.sourceLocationLAtLng!.latitude!,
                              currentOrder.sourceLocationLAtLng!.longitude!,
                            ),
                            zoom: 15,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('pickup'),
                              position: LatLng(
                                currentOrder.sourceLocationLAtLng!.latitude!,
                                currentOrder.sourceLocationLAtLng!.longitude!,
                              ),
                              icon: BitmapDescriptor.defaultMarkerWithHue(
                                BitmapDescriptor.hueGreen,
                              ),
                            ),
                          },
                          myLocationEnabled: true,
                          myLocationButtonEnabled: true,
                          zoomControlsEnabled: false,
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                ),
              ),

              // Bottom Sheet with Confirmation Details
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: themeChange.getThem() ? AppColors.darkGray : AppColors.gray,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 20,
                      bottom: 20 + MediaQuery.of(context).padding.bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Booking Confirmation Message
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Booking Confirmed!'.tr,
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'We are searching for a driver near you'.tr,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Searching Animation
                        Center(
                          child: Column(
                            children: [
                              SizedBox(
                                width: 60,
                                height: 60,
                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Searching for driver...'.tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Estimated wait time: 2-5 minutes'.tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Service Details Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: themeChange.getThem()
                                ? AppColors.darkContainerBackground
                                : AppColors.containerBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: themeChange.getThem()
                                  ? AppColors.darkContainerBorder
                                  : AppColors.containerBorder,
                              width: 0.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ride Details'.tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              LocationView(
                                sourceLocation: currentOrder.sourceLocationName ?? '',
                                destinationLocation: currentOrder.destinationLocationName ?? '',
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Estimated Fare'.tr,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    Constant.amountShow(
                                      amount: currentOrder.offerRate ?? '0.00',
                                    ),
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Cancel Ride Button
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).padding.bottom,
                          ),
                          child: ButtonThem.buildBorderButton(
                            context,
                            title: 'Cancel Ride'.tr,
                            btnHeight: 50,
                            onPress: () => _showCancelConfirmation(context, currentOrder),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Handle back button press
  /// If order is placed, show confirmation dialog before canceling
  void _handleBackButton(BuildContext context, OrderModel orderModel) {
    // Check if order is already placed (has status)
    final isOrderPlaced = orderModel.status != null && 
                         orderModel.status!.isNotEmpty &&
                         orderModel.status != Constant.rideCanceled;
    
    if (isOrderPlaced) {
      // Show confirmation dialog to cancel order
      _showCancelConfirmationForBack(context, orderModel);
    } else {
      // Order not placed yet, just go back to booking flow
      Get.back();
    }
  }

  /// Show cancellation confirmation dialog when back button is pressed
  void _showCancelConfirmationForBack(BuildContext context, OrderModel orderModel) {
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
              'If you cancel:'.tr,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              '• The ride will be cancelled'.tr,
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            Text(
              '• Cancellation fee may apply if driver is assigned'.tr,
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            Text(
              '• You will be returned to the booking screen'.tr,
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
              await _cancelOrder(orderModel, reason: 'Cancelled by user via back button');
              Get.offAll(() => const BookingFlowScreen()); // Navigate back to booking flow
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

  /// Show cancellation confirmation dialog
  void _showCancelConfirmation(BuildContext context, OrderModel orderModel) {
    Get.dialog(
      AlertDialog(
        title: Text('Cancel Ride'.tr),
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
              '• Cancellation fee may apply if driver is already assigned'.tr,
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
            child: Text('No, Keep Ride'.tr),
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
  Future<void> _cancelOrder(OrderModel orderModel, {String? reason}) async {
    try {
      ShowToastDialog.showLoader('Cancelling ride...'.tr);
      
      // Try API first
      final apiService = ApiService.instance;
      final orderId = orderModel.id;
      
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/rides/$orderId/cancel',
        body: {
          if (reason != null) 'reason': reason,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      ShowToastDialog.closeLoader();

      if (response.success) {
        ShowToastDialog.showToast('Ride cancelled successfully'.tr);
        // Navigate back to booking flow screen
        Get.offAll(() => const BookingFlowScreen());
      } else {
        // Fallback if API fails
        try {
          orderModel.status = Constant.rideCanceled;
          orderModel.acceptedDriverId = [];
          await _api.updateOrder(orderModel.id!, orderModel.toJson());
          ShowToastDialog.showToast('Ride cancelled successfully'.tr);
          Get.offAll(() => const BookingFlowScreen());
        } catch (e) {
          ShowToastDialog.showToast(response.message ?? 'Failed to cancel ride'.tr);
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
        Get.offAll(() => const BookingFlowScreen());
      } catch (firestoreError) {
        ShowToastDialog.showToast('Failed to cancel ride'.tr);
      }
    }
  }
}

