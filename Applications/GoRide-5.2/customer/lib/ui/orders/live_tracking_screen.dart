import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/live_tracking_controller.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/ui/chat_screen/chat_screen.dart';
import 'package:customer/ui/dashboard_screen.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/widget/sos_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:share_plus/share_plus.dart';

class LiveTrackingScreen extends StatelessWidget {
  LiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<LiveTrackingController>(
      init: LiveTrackingController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            elevation: 2,
            backgroundColor: AppColors.primary,
            title: Text("Live Tracking".tr),
            leading: InkWell(
                onTap: () {
                  // Back button - return to home if ride not active, otherwise just go back
                  final status = controller.orderModel.value.status ?? '';
                  final isActive = status.contains('In Progress') || 
                                  status.contains('Active') || 
                                  status.contains('Started') ||
                                  status.contains('Picked Up') ||
                                  status == 'Driver Accepted' ||
                                  status == 'Driver Arrived';
                  
                  if (!isActive && Navigator.canPop(context)) {
                    Get.back();
                  } else if (!isActive) {
                    // If no previous route and ride not active, go to home
                    Get.offAll(() => DashBoardScreen());
                  } else {
                    Get.back();
                  }
                },
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                )),
            actions: [
              // Share button
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () => _shareRideDetails(context, controller),
                tooltip: 'Share Ride'.tr,
              ),
              // Emergency SOS button
              if (controller.orderModel.value.id != null)
                IconButton(
                  icon: const Icon(Icons.warning, color: Colors.white),
                  onPressed: () {
                    // TODO: Implement SOS functionality
                    ShowToastDialog.showToast('SOS feature coming soon'.tr);
                  },
                  tooltip: 'Emergency SOS'.tr,
                ),
            ],
          ),
          body: Stack(
            children: [
              // Map
              Constant.selectedMapType == 'osm'
                  ? OSMFlutter(
                      controller: controller.mapOsmController,
                      osmOption: const OSMOption(
                        userTrackingOption: UserTrackingOption(
                          enableTracking: false,
                          unFollowUser: false,
                        ),
                        zoomOption: ZoomOption(
                          initZoom: 16,
                          minZoomLevel: 2,
                          maxZoomLevel: 19,
                          stepZoom: 1.0,
                        ),
                        roadConfiguration: RoadOption(
                          roadColor: Colors.yellowAccent,
                        ),
                      ),
                      onMapIsReady: (active) async {
                        if (active) {
                          controller.getArgument();
                          ShowToastDialog.closeLoader();
                        }
                      })
                  : Obx(
                      () => GoogleMap(
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        mapType: MapType.terrain,
                        zoomControlsEnabled: false,
                        polylines: Set<Polyline>.of(controller.polyLines.values),
                        padding: const EdgeInsets.only(
                          top: 22.0,
                          bottom: 300, // Space for bottom sheet
                        ),
                        markers: Set<Marker>.of(controller.markers.values),
                        onMapCreated: (GoogleMapController mapController) {
                          controller.mapController = mapController;
                        },
                        initialCameraPosition: CameraPosition(
                          zoom: 15,
                          target: LatLng(Constant.currentLocation != null ? Constant.currentLocation!.latitude : 45.521563,
                              Constant.currentLocation != null ? Constant.currentLocation!.longitude : -122.677433),
                        ),
                      ),
                    ),
              
              // Trip Timeline (Top)
              Positioned(
                top: 10,
                left: 16,
                right: 16,
                child: _buildTripTimeline(controller),
              ),
              
              // Driver Info Card & Live Fare Meter (Bottom Sheet)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildDriverInfoBottomSheet(context, controller),
              ),
              
              // SOS Button
              if (controller.orderModel.value.id != null)
                Positioned(
                  bottom: 320,
                  right: 16,
                  child: SosButton(
                    orderId: controller.orderModel.value.id,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Share ride details via WhatsApp/SMS
  static Future<void> _shareRideDetails(
    BuildContext context,
    LiveTrackingController controller,
  ) async {
    try {
      final orderId = controller.orderModel.value.id;
      if (orderId == null) {
        ShowToastDialog.showToast('Order ID not available'.tr);
        return;
      }

      // Generate shareable link
      // TODO: Replace with actual public tracking URL from backend
      final trackingUrl = '${Constant.globalUrl}track/$orderId';
      
      final shareText = '''
🚗 Ride Tracking

Order ID: $orderId
Track your ride: $trackingUrl

${controller.orderModel.value.sourceLocationName ?? ''} → ${controller.orderModel.value.destinationLocationName ?? ''}
''';

      await Share.share(
        shareText,
        subject: 'Ride Tracking - Order $orderId'.tr,
      );
    } catch (e) {
      ShowToastDialog.showToast('Failed to share ride details'.tr);
    }
  }

  /// Trip Timeline Widget
  /// Shows: Accepted → Arriving → Started → Destination
  static Widget _buildTripTimeline(LiveTrackingController controller) {
    final status = controller.orderModel.value.status ?? '';
    
    // Determine current step based on status
    int currentStep = 0;
    if (status.contains('Accepted')) currentStep = 1;
    else if (status.contains('Arrived')) currentStep = 2;
    else if (status.contains('Picked Up') || status.contains('Started')) currentStep = 3;
    else if (status.contains('Completed')) currentStep = 4;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTimelineStep('Accepted'.tr, currentStep >= 1, Icons.check_circle),
          _buildTimelineConnector(currentStep > 1),
          _buildTimelineStep('Arriving'.tr, currentStep >= 2, Icons.location_on),
          _buildTimelineConnector(currentStep > 2),
          _buildTimelineStep('Started'.tr, currentStep >= 3, Icons.play_circle),
          _buildTimelineConnector(currentStep > 3),
          _buildTimelineStep('Destination'.tr, currentStep >= 4, Icons.flag),
        ],
      ),
    );
  }

  static Widget _buildTimelineStep(String label, bool isCompleted, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: isCompleted ? AppColors.primary : Colors.grey[400],
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: isCompleted ? AppColors.primary : Colors.grey[600],
              fontWeight: isCompleted ? FontWeight.w600 : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static Widget _buildTimelineConnector(bool isActive) {
    return Container(
      width: 20,
      height: 2,
      color: isActive ? AppColors.primary : Colors.grey[300],
      margin: const EdgeInsets.only(bottom: 20),
    );
  }

  /// Driver Info Bottom Sheet with Live Fare Meter
  static Widget _buildDriverInfoBottomSheet(
    BuildContext context,
    LiveTrackingController controller,
  ) {
    return DraggableScrollableSheet(
      initialChildSize: 0.35,
      minChildSize: 0.25,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 16,
                    bottom: 16 + MediaQuery.of(context).padding.bottom,
                  ),
                  children: [
                    // Driver Info Card
                    _buildDriverInfoCard(controller),
                    
                    const SizedBox(height: 16),
                    
                    // Live Fare Meter
                    _buildLiveFareMeter(controller),
                    
                    const SizedBox(height: 16),
                    
                    // ETA & Distance
                    _buildEtaAndDistance(controller),
                    
                    const SizedBox(height: 16),
                    
                    // Fare Breakdown
                    _buildFareBreakdown(controller),
                    
                    const SizedBox(height: 16),
                    
                    // Trip Details
                    _buildTripDetails(controller),
                    
                    const SizedBox(height: 16),
                    
                    // Contact Driver & Cancel Ride Buttons
                    _buildActionButtons(context, controller),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  /// Contact Driver & Cancel Ride Action Buttons
  static Widget _buildActionButtons(BuildContext context, LiveTrackingController controller) {
    final status = controller.orderModel.value.status ?? '';
    final canCancel = !status.contains('In Progress') && 
                     !status.contains('Started') && 
                     !status.contains('Picked Up') &&
                     !status.contains('Completed');
    
    return Column(
      children: [
        // Contact Driver Button
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showContactDriverOptions(context, controller),
                icon: const Icon(Icons.phone, size: 18),
                label: Text('Contact Driver'.tr),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _shareRideDetails(context, controller),
                icon: const Icon(Icons.share, size: 18),
                label: Text('Share Ride'.tr),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        
        // Cancel Ride Button (only if ride not started)
        if (canCancel) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _showCancelRideDialog(context, controller),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: const BorderSide(color: Colors.red),
              foregroundColor: Colors.red,
            ),
            child: Text('Cancel Ride'.tr),
          ),
        ],
      ],
    );
  }
  
  /// Show contact driver options (Call/Message)
  static void _showContactDriverOptions(BuildContext context, LiveTrackingController controller) {
    final driverPhone = controller.driverUserModel.value.phoneNumber;
    final countryCode = controller.driverUserModel.value.countryCode ?? '+1';
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Contact Driver'.tr,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.phone, color: AppColors.primary),
              title: Text('Call Driver'.tr),
              subtitle: driverPhone != null ? Text('$countryCode $driverPhone') : null,
              onTap: () {
                Get.back();
                if (driverPhone != null) {
                  // TODO: Implement phone call using url_launcher
                  ShowToastDialog.showToast('Calling driver...'.tr);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.message, color: AppColors.primary),
              title: Text('Message Driver'.tr),
              onTap: () {
                Get.back();
                // Navigate to chat screen
                Get.to(() => ChatScreens(
                  orderId: controller.orderModel.value.id ?? '',
                  driverId: controller.driverUserModel.value.id ?? '',
                ));
              },
            ),
          ],
        ),
      ),
    );
  }
  
  /// Show cancel ride confirmation dialog
  static void _showCancelRideDialog(BuildContext context, LiveTrackingController controller) {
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
              '• A cancellation fee may apply'.tr,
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
              Get.back();
              // Cancel the ride
              try {
                controller.orderModel.value.status = Constant.rideCanceled;
                await ApiRepository().updateOrder(controller.orderModel.value.id!, controller.orderModel.value.toJson());
                ShowToastDialog.showToast('Ride cancelled successfully'.tr);
                Get.offAll(() => DashBoardScreen());
              } catch (e) {
                ShowToastDialog.showToast('Failed to cancel ride'.tr);
              }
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

  static Widget _buildDriverInfoCard(LiveTrackingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          // Driver Avatar
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            backgroundImage: controller.driverUserModel.value.profilePic != null &&
                    controller.driverUserModel.value.profilePic!.isNotEmpty
                ? NetworkImage(controller.driverUserModel.value.profilePic!)
                : null,
            child: controller.driverUserModel.value.profilePic == null ||
                    controller.driverUserModel.value.profilePic!.isEmpty
                ? Icon(Icons.person, color: AppColors.primary, size: 30)
                : null,
          ),
          const SizedBox(width: 16),
          
          // Driver Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.driverUserModel.value.fullName ?? 'Driver'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      controller.driverUserModel.value.reviewsCount != null &&
                              controller.driverUserModel.value.reviewsSum != null
                          ? (double.parse(controller.driverUserModel.value.reviewsSum!) /
                                  double.parse(controller.driverUserModel.value.reviewsCount!))
                              .toStringAsFixed(1)
                          : '0.0',
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '•',
                      style: GoogleFonts.poppins(color: Colors.grey),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      controller.driverUserModel.value.phoneNumber ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Call Button
          IconButton(
            icon: const Icon(Icons.phone, color: AppColors.primary),
            onPressed: () {
              // TODO: Implement call functionality
            },
          ),
        ],
      ),
    );
  }

  static Widget _buildLiveFareMeter(LiveTrackingController controller) {
    final finalRate = controller.orderModel.value.finalRate ?? '0';
    final offerRate = controller.orderModel.value.offerRate ?? '0';
    final currentFare = finalRate != '0' ? finalRate : offerRate;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Fare'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                Constant.amountShow(amount: currentFare),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.timer, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Obx(() {
                      final etaValue = controller.eta.value;
                      return Text(
                        etaValue.isNotEmpty
                            ? 'ETA: $etaValue'
                            : 'Calculating...'.tr,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildEtaAndDistance(LiveTrackingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Obx(() => _buildEtaItem(
            Icons.access_time,
            'ETA'.tr,
            controller.eta.value.isNotEmpty ? controller.eta.value : 'Calculating...'.tr,
          )),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          _buildEtaItem(
            Icons.straighten,
            'Distance'.tr,
            controller.orderModel.value.distance != null
                ? '${controller.orderModel.value.distance} ${controller.orderModel.value.distanceType ?? Constant.distanceType}'
                : '--',
          ),
        ],
      ),
    );
  }

  static Widget _buildEtaItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  static Widget _buildFareBreakdown(LiveTrackingController controller) {
    final order = controller.orderModel.value;
    final baseFare = order.offerRate ?? '0';
    final finalRate = order.finalRate ?? '0';
    final distance = order.distance ?? '0';
    final distanceType = order.distanceType ?? Constant.distanceType;
    final acCharges = order.acNonAcCharges ?? '0';
    final isAcSelected = order.isAcSelected ?? false;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fare Breakdown'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (finalRate != '0' && baseFare != finalRate)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Updated'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _buildBreakdownRow(
            'Base Fare'.tr,
            Constant.amountShow(amount: baseFare),
          ),
          if (distance != '0') ...[
            const SizedBox(height: 8),
            _buildBreakdownRow(
              'Distance (${distance} $distanceType)'.tr,
              '--',
            ),
          ],
          if (isAcSelected && acCharges != '0') ...[
            const SizedBox(height: 8),
            _buildBreakdownRow(
              'AC Charges'.tr,
              Constant.amountShow(amount: acCharges),
            ),
          ],
          const Divider(height: 24),
          _buildBreakdownRow(
            'Total Fare'.tr,
            Constant.amountShow(amount: finalRate != '0' ? finalRate : baseFare),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  static Widget _buildBreakdownRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            color: isTotal ? Colors.black87 : Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.w600,
            color: isTotal ? AppColors.primary : Colors.black87,
          ),
        ),
      ],
    );
  }

  static Widget _buildTripDetails(LiveTrackingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trip Details'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            Icons.radio_button_checked,
            Colors.green,
            controller.orderModel.value.sourceLocationName ?? 'Pickup'.tr,
          ),
          const SizedBox(height: 8),
          _buildDetailRow(
            Icons.location_on,
            Colors.red,
            controller.orderModel.value.destinationLocationName ?? 'Destination'.tr,
          ),
          if (controller.orderModel.value.otp != null) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.lock, color: AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Text(
                  'OTP: ${controller.orderModel.value.otp}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Share this OTP with driver to start the ride'.tr,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static Widget _buildDetailRow(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
