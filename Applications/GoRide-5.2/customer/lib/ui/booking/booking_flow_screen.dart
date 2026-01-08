import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/booking_flow_controller.dart';
import 'package:customer/controller/home_controller.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/model/api/order_api_model.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/ui/orders/order_screen.dart';
import 'package:customer/ui/orders/ride_confirmation_bottom_sheet.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_maps_webservices/places.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Streamlined booking flow screen
/// Reduces booking from 5-6 screens to 2-3 screens with bottom sheet options
class BookingFlowScreen extends StatelessWidget {
  BookingFlowScreen({super.key});
  
  final ApiRepository _api = ApiRepository();

  @override
  Widget build(BuildContext context) {
    return GetX<BookingFlowController>(
      init: BookingFlowController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            title: Text(
              'Book a Ride'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(50),
              child: _buildStepIndicator(controller),
            ),
          ),
          body: SafeArea(
            bottom: true,
            child: Column(
              children: [
                // Main content based on current step
                Expanded(
                  child: _buildStepContent(context, controller),
                ),
                
                // Bottom action buttons
                _buildBottomActions(context, controller),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Step indicator showing progress - matches design format
  /// Step 1: "1 Location > Service 2 Confirm"
  /// Step 2: "Location > 2 Service 3 Confirm"
  /// Step 3: "1 Location 2 Service 3 Confirm"
  Widget _buildStepIndicator(BookingFlowController controller) {
    final currentStep = controller.currentStep.value;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Step 1: Location
          if (currentStep == 0) ...[
            Text(
              '1 ',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Location',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '>',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Service',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                if (controller.validateCurrentStep()) {
                  controller.nextStep();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '2 Confirm',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ] else if (currentStep == 1) ...[
            InkWell(
              onTap: () => controller.goToStep(0),
              child: Text(
                'Location',
                      style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '>',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '2 ',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                        fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Service',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                if (controller.validateCurrentStep()) {
                  controller.nextStep();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '3 Confirm',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                        fontSize: 12,
                    fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          ] else if (currentStep == 2) ...[
            InkWell(
              onTap: () => controller.goToStep(0),
              child: Text(
                '1 Location',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => controller.goToStep(1),
              child: Text(
                '2 Service',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
          Text(
              '3 ',
            style: GoogleFonts.poppins(
              color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Confirm',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }


  /// Main content for each step
  Widget _buildStepContent(BuildContext context, BookingFlowController controller) {
    switch (controller.currentStep.value) {
      case 0:
        return _buildLocationStep(context, controller);
      case 1:
        return _buildServiceStep(context, controller);
      case 2:
        return _buildConfirmStep(context, controller);
      default:
        return _buildLocationStep(context, controller);
    }
  }

  /// Step 0: Location Selection - Redesigned to match the design
  Widget _buildLocationStep(BuildContext context, BookingFlowController controller) {
    // Removed Expanded wrapper since this is already inside an Expanded widget
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
          // Location Input Fields
          Container(
            padding: const EdgeInsets.all(20),
            child: Obx(() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                // Pickup Location
                _buildLocationInputField(
            context,
            controller,
            isSource: true,
                  icon: Icons.home,
                  iconColor: Colors.blue,
                  hintText: 'Enter pickup location'.tr,
            address: controller.sourceAddress.value.isEmpty
                      ? ''
                : controller.sourceAddress.value,
            onTap: () => _selectLocation(context, controller, isSource: true),
          ),
          
          const SizedBox(height: 16),
          
                // Drop-off Location
                _buildLocationInputField(
            context,
            controller,
            isSource: false,
            icon: Icons.location_on,
                  iconColor: Colors.green,
                  hintText: 'Enter destination'.tr,
            address: controller.destinationAddress.value.isEmpty
                      ? ''
                : controller.destinationAddress.value,
            onTap: () => _selectLocation(context, controller, isSource: false),
          ),
          
                const SizedBox(height: 12),
                
                // Add Stop Button
                InkWell(
                  onTap: () => _addStop(context, controller),
                  child: Row(
              children: [
                      Icon(Icons.add, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                Text(
                        'Add Stop',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Recent Destinations - Use real data from HomeController
                Obx(() {
                  try {
                    if (!Get.isRegistered<HomeController>()) {
                      return const SizedBox.shrink();
                    }
                    final homeController = Get.find<HomeController>();
                    if (homeController.recentDestinations.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent'.tr,
                        style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...homeController.recentDestinations.take(3).map((destination) {
                        final address = destination['address'] ?? destination['displayName'] ?? '';
                        final lat = destination['latitude'] ?? destination['lat'] ?? 0.0;
                        final lng = destination['longitude'] ?? destination['lon'] ?? 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildRecentDestination(address, () {
                            controller.setDestinationLocation(
                              LocationLatLng(latitude: lat, longitude: lng),
                              address,
                            );
                          }),
                        );
                        }).toList(),
                      ],
                    );
                  } catch (e) {
                    return const SizedBox.shrink();
                  }
                }),
              ],
            )),
          ),
          
          // Map with Available Vehicles
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Obx(() => _buildMapWithVehicles(context, controller)),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
    );
  }

  Widget _buildLocationInputField(
    BuildContext context,
    BookingFlowController controller, {
    required bool isSource,
    required IconData icon,
    required Color iconColor,
    required String hintText,
    required String address,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
          color: Colors.white,
                borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
                children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                address.isEmpty ? hintText : address,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                  color: address.isEmpty ? Colors.grey[600] : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDestination(String destination, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
              child: Row(
                children: [
          Icon(Icons.access_time, color: Colors.white.withOpacity(0.6), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              destination,
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
                  ),
                ],
              ),
    );
  }

  Widget _buildMapWithVehicles(BuildContext context, BookingFlowController controller) {
    // Get center location (use source if available, otherwise current location, then destination)
    LatLng centerLocation = Constant.currentLocation != null
        ? LatLng(
            Constant.currentLocation!.latitude!,
            Constant.currentLocation!.longitude!,
          )
        : const LatLng(0.0, 0.0);
    
    if (controller.sourceLocation.value != null) {
      centerLocation = LatLng(
        controller.sourceLocation.value!.latitude!,
        controller.sourceLocation.value!.longitude!,
      );
    } else if (controller.destinationLocation.value != null) {
      centerLocation = LatLng(
        controller.destinationLocation.value!.latitude!,
        controller.destinationLocation.value!.longitude!,
      );
    }
    
    // Check if API key is loaded
    if (Constant.mapAPIKey.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Loading map...'.tr,
                style: GoogleFonts.poppins(),
              ),
            ],
          ),
        ),
      );
    }
    
    return GoogleMap(
      key: ValueKey(Constant.mapAPIKey), // Force rebuild when API key changes
      initialCameraPosition: CameraPosition(
        target: centerLocation,
        zoom: 14,
      ),
      mapType: MapType.normal,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: true,
      zoomGesturesEnabled: true,
      markers: _buildVehicleMarkers(controller),
      onMapCreated: (GoogleMapController mapController) {
        // Store controller if needed
      },
    );
  }

  Set<Marker> _buildVehicleMarkers(BookingFlowController controller) {
    final markers = <Marker>{};
    
    // Add source marker if available
    if (controller.sourceLocation.value != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('source'),
          position: LatLng(
            controller.sourceLocation.value!.latitude!,
            controller.sourceLocation.value!.longitude!,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    }
    
    // Add destination marker if available
    if (controller.destinationLocation.value != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: LatLng(
            controller.destinationLocation.value!.latitude!,
            controller.destinationLocation.value!.longitude!,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }
    
    // Add real driver locations from HomeController
    try {
      final homeController = Get.find<HomeController>();
      for (var driver in homeController.nearbyDrivers) {
        if (driver.location != null &&
            driver.location!.latitude != null &&
            driver.location!.longitude != null) {
          markers.add(
            Marker(
              markerId: MarkerId('driver_${driver.id}'),
              position: LatLng(
                driver.location!.latitude!,
                driver.location!.longitude!,
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
              rotation: driver.rotation ?? 0.0,
            ),
          );
        }
      }
    } catch (e) {
      // HomeController might not be initialized, ignore
      debugPrint('Could not load driver locations: $e');
    }
    
    return markers;
  }

  Widget _buildLocationCard(
    BuildContext context,
    BookingFlowController controller, {
    required bool isSource,
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Container(
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Step 1: Service Selection - Redesigned to match the design
  Widget _buildServiceStep(BuildContext context, BookingFlowController controller) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.isLoadingServices.value)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else if (controller.availableServices.isEmpty)
            Center(
              child: Text(
                'No services available'.tr,
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            )
          else
            ..._buildGroupedServices(context, controller),
          
          const SizedBox(height: 20),
          
          // AC/Non-AC Selection (if service supports it)
          Obx(() {
            if (controller.showAcOption.value && controller.selectedService.value != null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AC/Non-AC'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildAcOption(context, controller, isAc: false),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAcOption(context, controller, isAc: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              );
            }
            return const SizedBox.shrink();
          }),
          
          // Corporate Account Option
          _buildCorporateAccountOption(context, controller),
          
          const SizedBox(height: 20),
          
          // Scheduled Ride Option
          _buildScheduledRideOption(context, controller),
          
          const SizedBox(height: 20),
          
          // Estimated Fare Display
          if (controller.estimatedFare.value != '0.00')
            _buildEstimatedFareCard(controller),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedServices(BuildContext context, BookingFlowController controller) {
    // Group services by type (Standard, Economy, etc.)
    final Map<String, List<ServiceModel>> groupedServices = {};
    
    for (var service in controller.availableServices) {
      final serviceName = service.title != null && service.title!.isNotEmpty
          ? (service.title!.firstWhere(
              (t) => t.type == Constant.getLanguage().code,
              orElse: () => service.title!.first,
            ).title ?? 'Standard')
          : 'Standard';
      
      final groupName = serviceName.contains('Economy') || serviceName.contains('economy')
          ? 'Economy'
          : 'Standard';
      
      if (!groupedServices.containsKey(groupName)) {
        groupedServices[groupName] = [];
      }
      groupedServices[groupName]!.add(service);
    }
    
    final widgets = <Widget>[];
    
    groupedServices.forEach((groupName, services) {
      widgets.add(
        _buildServiceGroup(context, controller, groupName, services),
      );
      widgets.add(const SizedBox(height: 16));
    });
    
    return widgets;
  }

  Widget _buildServiceGroup(
    BuildContext context,
    BookingFlowController controller,
    String groupName,
    List<ServiceModel> services,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Group Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
          child: Row(
                children: [
              Icon(Icons.directions_car, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  groupName,
                    style: GoogleFonts.poppins(
                    fontSize: 18,
                      fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              if (services.isNotEmpty) ...[
                // Show fare only if a service from this group is selected
                Obx(() {
                  final selectedService = controller.selectedService.value;
                  final isGroupSelected = selectedService != null && 
                                         services.any((s) => s.id == selectedService.id);
                  if (isGroupSelected && controller.estimatedFare.value != '0.00') {
                    return Text(
                      Constant.amountShow(amount: controller.estimatedFare.value),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
                const SizedBox(width: 8),
                Obx(() {
                  if (controller.duration.value > 0) {
                    return Text(
                      '${(controller.duration.value / 60).toStringAsFixed(0)} min',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    );
                  }
                  return Text(
                    'Est. time',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  );
                }),
              ],
                ],
              ),
            ),
                  const SizedBox(height: 12),
        // Individual Vehicle Options
        ...services.map((service) => _buildVehicleOption(context, controller, service)),
          ],
    );
  }

  Widget _buildVehicleOption(
    BuildContext context,
    BookingFlowController controller,
    ServiceModel service,
  ) {
    final isSelected = controller.selectedService.value?.id == service.id;
    final serviceName = service.title != null && service.title!.isNotEmpty
        ? (service.title!.firstWhere(
            (t) => t.type == Constant.getLanguage().code,
            orElse: () => service.title!.first,
          ).title ?? 'Vehicle')
        : 'Vehicle';
    
    // Calculate preview fare for this specific service (if distance is available)
    String displayFare;
    if (isSelected && controller.estimatedFare.value != '0.00') {
      // Show calculated fare for selected service
      displayFare = controller.estimatedFare.value;
    } else {
      // Show base fare for unselected services
      displayFare = service.basicFareCharge ?? '0.00';
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => controller.selectService(service),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE8F5E9) : Colors.white, // Light green background for selected
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[300]!, // Green border for selected
              width: isSelected ? 3 : 1,
            ),
            boxShadow: isSelected ? [
              BoxShadow(
                color: const Color(0xFF4CAF50).withOpacity(0.4),
                blurRadius: 10,
                spreadRadius: 2,
                offset: const Offset(0, 3),
              ),
            ] : [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              // Selection Indicator - Better visibility
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[400]!,
                    width: isSelected ? 3 : 2,
                  ),
                  color: isSelected ? const Color(0xFF4CAF50) : Colors.transparent,
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withOpacity(0.6),
                      blurRadius: 6,
                      spreadRadius: 2,
                    ),
                  ] : null,
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 22,
                      )
                    : const Icon(
                        Icons.radio_button_unchecked,
                        color: Colors.grey,
                        size: 22,
                      ),
              ),
              const SizedBox(width: 12),
              // Vehicle Image
              SizedBox(
                width: 80,
                height: 60,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: service.image != null && service.image!.isNotEmpty
                      ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    service.image!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.directions_car, size: 30, color: Colors.grey[400]);
                    },
                  ),
                )
                      : Icon(Icons.directions_car, size: 30, color: Colors.grey[400]),
                ),
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceName,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? const Color(0xFF2E7D32) : Colors.black87, // Dark green for selected
                      ),
                    ),
                    const SizedBox(height: 4),
                      Text(
                      Constant.amountShow(amount: displayFare),
                        style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
              if (controller.distance.value > 0)
                Text(
                  '${controller.distance.value.toStringAsFixed(1)} ${controller.distanceType.value}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                )
              else
                Text(
                  'Base fare',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build AC/Non-AC selection option
  Widget _buildAcOption(
    BuildContext context,
    BookingFlowController controller, {
    required bool isAc,
  }) {
    final isSelected = controller.isAcSelected.value == isAc;
    
    return InkWell(
      onTap: () {
        controller.isAcSelected.value = isAc;
        // Recalculate fare when AC/Non-AC changes
        controller.calculateFare();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFFE8F5E9) // Light green background
              : Colors.white, // White background for unselected
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[300]!, // Green border for selected
            width: isSelected ? 3 : 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: const Color(0xFF4CAF50).withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ] : [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isAc ? Icons.ac_unit : Icons.air,
              color: isSelected ? const Color(0xFF2E7D32) : Colors.grey[600]!,
              size: 20,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                isAc ? 'AC'.tr : 'Non-AC'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF2E7D32) : Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.check_circle,
                color: const Color(0xFF4CAF50),
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCorporateAccountOption(BuildContext context, BookingFlowController controller) {
    return InkWell(
      onTap: () => _showCorporateAccountDialog(context, controller),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.business, color: AppColors.primary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Corporate Account',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            Obx(() => Text(
              controller.corporateAccountName.value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            )),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
  
  /// Show corporate account selection dialog
  void _showCorporateAccountDialog(BuildContext context, BookingFlowController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Account Type'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: Text('Personal'.tr),
              onTap: () {
                controller.isCorporateAccount.value = false;
                controller.corporateAccountName.value = 'Personal';
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.business),
              title: Text('Corporate Account'.tr),
              onTap: () {
                controller.isCorporateAccount.value = true;
                controller.corporateAccountName.value = 'Corporate';
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Build scheduled ride option widget
  Widget _buildScheduledRideOption(BuildContext context, BookingFlowController controller) {
    return InkWell(
      onTap: () {
        controller.toggleScheduledRide();
        if (controller.isScheduled.value) {
          _showScheduleDateTimePicker(context, controller);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: controller.isScheduled.value ? AppColors.primary : Colors.grey[300]!,
            width: controller.isScheduled.value ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.schedule,
              color: controller.isScheduled.value ? AppColors.primary : Colors.grey[600],
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Schedule Ride'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  if (controller.isScheduled.value && controller.scheduledDateTime.value != null)
                    Obx(() => Text(
                      _formatScheduledDateTime(controller.scheduledDateTime.value!),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    )),
                ],
              ),
            ),
            Obx(() => Switch(
              value: controller.isScheduled.value,
              onChanged: (value) {
                controller.toggleScheduledRide();
                if (value) {
                  _showScheduleDateTimePicker(context, controller);
                }
              },
              activeColor: AppColors.primary,
            )),
          ],
        ),
      ),
    );
  }

  /// Show date/time picker for scheduled ride
  void _showScheduleDateTimePicker(BuildContext context, BookingFlowController controller) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Date & Time'.tr,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (pickedDate != null) {
                  final TimeOfDay? pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (pickedTime != null) {
                    final scheduledDateTime = DateTime(
                      pickedDate.year,
                      pickedDate.month,
                      pickedDate.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );
                    controller.setScheduledDateTime(scheduledDateTime);
                    Navigator.pop(context);
                  }
                }
              },
              child: Text('Pick Date & Time'.tr),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'.tr),
            ),
          ],
        ),
      ),
    );
  }

  /// Format scheduled date/time for display
  String _formatScheduledDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final scheduled = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    String dateStr;
    if (scheduled == today) {
      dateStr = 'Today';
    } else if (scheduled == today.add(const Duration(days: 1))) {
      dateStr = 'Tomorrow';
    } else {
      dateStr = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
    
    final timeStr = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    return '$dateStr at $timeStr';
  }

  Widget _buildEstimatedFareCard(BookingFlowController controller) {
    return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Estimated Fare',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    Constant.amountShow(amount: controller.estimatedFare.value),
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(
    BuildContext context,
    BookingFlowController controller,
    String method,
  ) {
    final isSelected = controller.selectedPaymentMethod.value == method;
    IconData icon;
    String label;
    
    switch (method) {
      case 'cash':
        icon = Icons.money;
        label = 'Cash'.tr;
        break;
      case 'wallet':
        icon = Icons.account_balance_wallet;
        label = 'Wallet'.tr;
        break;
      case 'card':
        icon = Icons.credit_card;
        label = 'Card'.tr;
        break;
      case 'upi':
        icon = Icons.payment;
        label = 'UPI'.tr;
        break;
      default:
        icon = Icons.payment;
        label = method.toUpperCase();
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => controller.selectPaymentMethod(method),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? AppColors.primary : Colors.grey[600], size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: AppColors.primary, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFareSummary(BuildContext context, BookingFlowController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fare Summary'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildFareRow('Distance'.tr, '${controller.distance.value.toStringAsFixed(1)} ${controller.distanceType.value}'),
          _buildFareRow('Duration'.tr, '${(controller.duration.value / 60).toStringAsFixed(0)} min'),
          const Divider(color: Colors.white30, height: 24),
          _buildFareRow(
            'Total Fare'.tr,
            Constant.amountShow(amount: controller.estimatedFare.value),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildFareRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  /// Step 2: Confirmation - Redesigned to match the design
  Widget _buildConfirmStep(BuildContext context, BookingFlowController controller) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Payment Method
          _buildPaymentMethodSection(context, controller),
          
          const SizedBox(height: 16),
          
          // Coupon Code
          _buildCouponCodeSection(context, controller),
          
          const SizedBox(height: 16),
          
          // Fare Breakdown
          _buildDetailedFareBreakdown(context, controller),
          
          const SizedBox(height: 16),
          
          // Payment Method (Detailed) - Only show card details if card payment is selected
          Obx(() {
            final isCardPayment = controller.selectedPaymentMethod.value.toLowerCase().contains('card') ||
                                 controller.selectedPaymentMethod.value.toLowerCase().contains('stripe') ||
                                 controller.selectedPaymentMethod.value.toLowerCase().contains('visa') ||
                                 controller.selectedPaymentMethod.value.toLowerCase().contains('mastercard');
            
            if (isCardPayment) {
              return Column(
                children: [
                  _buildPaymentMethodDetailed(context, controller),
                  const SizedBox(height: 16),
                ],
              );
            }
            return const SizedBox.shrink();
          }),
          
          const SizedBox(height: 16),
          
          // Total Fare
          _buildTotalFareCard(controller),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection(BuildContext context, BookingFlowController controller) {
    return InkWell(
      onTap: () => _showPaymentMethodDialog(context, controller),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.credit_card, color: AppColors.primary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Obx(() => Text(
                controller.selectedPaymentMethod.value.isEmpty
                    ? 'Select Payment Method'.tr
                    : controller.selectedPaymentMethod.value,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              )),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
  
  /// Show payment method selection dialog
  void _showPaymentMethodDialog(BuildContext context, BookingFlowController controller) {
    showModalBottomSheet(
      backgroundColor: Theme.of(context).colorScheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(15),
          topLeft: Radius.circular(15),
        ),
      ),
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: StatefulBuilder(
            builder: (context, setState) {
              return Obx(
                () => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => Get.back(),
                              child: const Icon(Icons.arrow_back_ios),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  "Select Payment Method".tr,
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // Cash Payment
                              if (controller.paymentModel.value.cash?.enable == true)
                                _buildPaymentOption(
                                  context,
                                  controller,
                                  icon: Icons.money,
                                  label: controller.paymentModel.value.cash!.name ?? 'Cash',
                                  value: controller.paymentModel.value.cash!.name ?? 'Cash',
                                  isSelected: controller.selectedPaymentMethod.value ==
                                      (controller.paymentModel.value.cash!.name ?? 'Cash'),
                                ),
                              // Wallet Payment
                              if (controller.paymentModel.value.wallet?.enable == true)
                                _buildPaymentOption(
                                  context,
                                  controller,
                                  icon: Icons.account_balance_wallet,
                                  label: controller.paymentModel.value.wallet!.name ?? 'Wallet',
                                  value: controller.paymentModel.value.wallet!.name ?? 'Wallet',
                                  isSelected: controller.selectedPaymentMethod.value ==
                                      (controller.paymentModel.value.wallet!.name ?? 'Wallet'),
                                ),
                              // Stripe/Card Payment
                              if (controller.paymentModel.value.strip?.enable == true)
                                _buildPaymentOption(
                                  context,
                                  controller,
                                  icon: Icons.credit_card,
                                  label: controller.paymentModel.value.strip!.name ?? 'Card',
                                  value: controller.paymentModel.value.strip!.name ?? 'Card',
                                  isSelected: controller.selectedPaymentMethod.value ==
                                      (controller.paymentModel.value.strip!.name ?? 'Card'),
                                ),
                              // Razorpay
                              if (controller.paymentModel.value.razorpay?.enable == true)
                                _buildPaymentOption(
                                  context,
                                  controller,
                                  icon: Icons.payment,
                                  label: controller.paymentModel.value.razorpay!.name ?? 'Razorpay',
                                  value: controller.paymentModel.value.razorpay!.name ?? 'Razorpay',
                                  isSelected: controller.selectedPaymentMethod.value ==
                                      (controller.paymentModel.value.razorpay!.name ?? 'Razorpay'),
                                ),
                              // PayStack
                              if (controller.paymentModel.value.payStack?.enable == true)
                                _buildPaymentOption(
                                  context,
                                  controller,
                                  icon: Icons.payment,
                                  label: controller.paymentModel.value.payStack!.name ?? 'PayStack',
                                  value: controller.paymentModel.value.payStack!.name ?? 'PayStack',
                                  isSelected: controller.selectedPaymentMethod.value ==
                                      (controller.paymentModel.value.payStack!.name ?? 'PayStack'),
                                ),
                              // FlutterWave
                              if (controller.paymentModel.value.flutterWave?.enable == true)
                                _buildPaymentOption(
                                  context,
                                  controller,
                                  icon: Icons.payment,
                                  label: controller.paymentModel.value.flutterWave!.name ?? 'FlutterWave',
                                  value: controller.paymentModel.value.flutterWave!.name ?? 'FlutterWave',
                                  isSelected: controller.selectedPaymentMethod.value ==
                                      (controller.paymentModel.value.flutterWave!.name ?? 'FlutterWave'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
  
  Widget _buildPaymentOption(
    BuildContext context,
    BookingFlowController controller, {
    required IconData icon,
    required String label,
    required String value,
    required bool isSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          controller.selectPaymentMethod(value);
          Get.back();
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(icon, color: Colors.black),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(),
                  ),
                ),
                Radio(
                  value: value,
                  groupValue: controller.selectedPaymentMethod.value,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    controller.selectPaymentMethod(value);
                    Get.back();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCouponCodeSection(BuildContext context, BookingFlowController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
              color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Obx(() => Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.couponCodeController.value,
              decoration: InputDecoration(
                hintText: 'Coupon Code',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () => controller.applyCouponCode(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Apply',
              style: GoogleFonts.poppins(
                fontSize: 14,
              fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildDetailedFareBreakdown(BuildContext context, BookingFlowController controller) {
    final baseFare = controller.baseFare.value;
    final distanceCharge = controller.distanceCharge.value;
    final durationCharge = controller.durationCharge.value;
    final discountAmount = controller.couponDiscount.value;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fare Breakdown',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          _buildFareBreakdownRow(
            'Base Fare',
            Constant.amountShow(amount: baseFare.toStringAsFixed(2)),
          ),
          if (distanceCharge > 0) ...[
            const SizedBox(height: 8),
            _buildFareBreakdownRow(
              'Distance (${controller.distance.value.toStringAsFixed(1)} ${controller.distanceType.value})',
              Constant.amountShow(amount: distanceCharge.toStringAsFixed(2)),
            ),
          ],
          if (durationCharge > 0) ...[
            const SizedBox(height: 8),
            _buildFareBreakdownRow(
              'Duration (${(controller.duration.value / 60).toStringAsFixed(1)} min)',
              Constant.amountShow(amount: durationCharge.toStringAsFixed(2)),
            ),
          ],
          if (discountAmount > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Discount Applied',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.green,
                  ),
                ),
                Text(
                  '-${Constant.amountShow(amount: discountAmount.toStringAsFixed(2))}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Obx(() => Text(
                Constant.amountShow(amount: controller.estimatedFare.value),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFareBreakdownRow(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
                    Text(
            label,
                      style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Text(
            amount,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // Removed _buildCorporateAccountSection - duplication removed, only shown in service step

  Widget _buildPaymentMethodDetailed(BuildContext context, BookingFlowController controller) {
    return InkWell(
      onTap: () => _showPaymentMethodDialog(context, controller),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.credit_card, color: AppColors.primary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Obx(() => Text(
                controller.selectedPaymentMethod.value.isEmpty
                    ? 'Select Payment Method'.tr
                    : controller.selectedPaymentMethod.value,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              )),
            ),
            TextButton(
              onPressed: () => _showPaymentMethodDialog(context, controller),
              child: Text(
                'Change'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalFareCard(BookingFlowController controller) {
    // Use the actual estimated fare which includes all charges (base, distance, duration, AC, tax, discount)
    final totalFare = double.tryParse(controller.estimatedFare.value) ?? 0.0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fare Breakdown',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Obx(() => Text(
                Constant.amountShow(amount: controller.estimatedFare.value),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmRow(IconData icon, Color color, String text) {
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

  /// Build stop item widget
  Widget _buildStopItem(BuildContext context, BookingFlowController controller, int index, Map<String, dynamic> stop, {Key? key}) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Drag handle for reordering
          Icon(Icons.drag_handle, color: Colors.grey[400], size: 20),
          const SizedBox(width: 8),
          // Stop number
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Stop address
          Expanded(
            child: Text(
              stop['address'] ?? 'Stop ${index + 1}',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Remove button
          IconButton(
            icon: Icon(Icons.close, color: Colors.red, size: 20),
            onPressed: () => controller.removeStop(index),
          ),
        ],
      ),
    );
  }

  /// Add a new stop
  Future<void> _addStop(BuildContext context, BookingFlowController controller) async {
    await _selectLocation(context, controller, isSource: false, isStop: true);
  }

  /// Bottom action buttons
  Widget _buildBottomActions(BuildContext context, BookingFlowController controller) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: 20 + MediaQuery.of(context).padding.bottom,
      ),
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
      child: Row(
        children: [
          if (controller.currentStep.value > 0)
            Expanded(
              child: ButtonThem.buildBorderButton(
                context,
                title: 'Back'.tr,
                onPress: () => controller.previousStep(),
              ),
            ),
          if (controller.currentStep.value > 0) const SizedBox(width: 12),
          Expanded(
            flex: controller.currentStep.value == 0 ? 1 : 2,
            child: ButtonThem.buildButton(
              context,
              title: controller.currentStep.value == 2
                  ? 'Confirm Booking'.tr
                  : 'Next'.tr,
              onPress: () async {
                if (controller.currentStep.value == 2) {
                  // Prevent duplicate order creation - check if already creating
                  if (controller.isCreatingOrder.value) {
                    ShowToastDialog.showToast('Order is being created, please wait...'.tr);
                    return;
                  }
                  
                  // Check if bottom sheet is already open (order was just created)
                  if (Get.isBottomSheetOpen == true) {
                    ShowToastDialog.showToast('Please wait, your ride is being processed...'.tr);
                    return;
                  }
                  
                  // Check if an order was just created recently (within last 30 seconds)
                  if (controller.lastOrderCreatedAt != null) {
                    final timeSinceLastOrder = DateTime.now().difference(controller.lastOrderCreatedAt!);
                    if (timeSinceLastOrder.inSeconds < 30) {
                      ShowToastDialog.showToast('Please wait before creating another order'.tr);
                      return;
                    }
                  }
                  
                  // Set timestamp BEFORE creating order to prevent rapid duplicate clicks
                  controller.lastOrderCreatedAt = DateTime.now();
                  
                  // Create order
                  final orderData = await controller.createOrder();
                  if (orderData != null) {
                    // Convert API response directly to OrderModel
                    final orderModel = OrderApiModel.fromApiJson(orderData);
                    if (orderModel != null) {
                      // Show bottom sheet confirmation instead of full screen
                      _showRideConfirmationBottomSheet(context, orderModel);
                    } else {
                      // Fallback: Try to get from API with a delay
                      await Future.delayed(const Duration(seconds: 1));
                      final apiOrder = await _api.getOrderById(orderData['id'].toString());
                      if (apiOrder != null) {
                        _showRideConfirmationBottomSheet(context, apiOrder);
                      } else {
                        ShowToastDialog.showToast('Order created but confirmation failed'.tr);
                      }
                    }
                  }
                } else {
                  if (controller.validateCurrentStep()) {
                    controller.nextStep();
                  } else {
                    ShowToastDialog.showToast('Please complete all required fields'.tr);
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Select location using PlacePicker (source, destination, or stop)
  Future<void> _selectLocation(
    BuildContext context,
    BookingFlowController controller, {
    required bool isSource,
    bool isStop = false,
  }) async {
    // Ensure API key is available before showing PlacePicker
    if (Constant.mapAPIKey.isEmpty) {
      ShowToastDialog.showToast('Map API key not loaded. Please try again.'.tr);
      return;
    }
    
    // Get current location for initial position
    LatLng initialPos = const LatLng(-33.8567844, 151.213108);
    if (Constant.currentLocation != null) {
      initialPos = LatLng(
        Constant.currentLocation!.latitude,
        Constant.currentLocation!.longitude,
      );
    } else if (controller.sourceLocation.value != null) {
      initialPos = LatLng(
        controller.sourceLocation.value!.latitude!,
        controller.sourceLocation.value!.longitude!,
      );
    }
    
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          resizeToAvoidBottomInset: false,
          body: PlacePicker(
            apiKey: Constant.mapAPIKey,
            onPlacePicked: (result) {
              Navigator.of(context).pop();
              final location = LocationLatLng(
                latitude: result.geometry!.location.lat,
                longitude: result.geometry!.location.lng,
              );
              
              if (isStop) {
                // Add as stop
                controller.addStop(location, result.formattedAddress ?? '');
              } else if (isSource) {
                controller.setSourceLocation(location, result.formattedAddress ?? '');
              } else {
                controller.setDestinationLocation(location, result.formattedAddress ?? '');
              }
            },
            region: Constant.regionCode != "all" && Constant.regionCode.isNotEmpty
                ? Constant.regionCode
                : null,
            initialPosition: initialPos,
            useCurrentLocation: true,
            autocompleteComponents: Constant.regionCode != "all" && Constant.regionCode.isNotEmpty
                ? [Component(Component.country, Constant.regionCode)]
                : [],
            selectInitialPosition: true,
            usePlaceDetailSearch: true,
            zoomGesturesEnabled: true,
            zoomControlsEnabled: true,
            resizeToAvoidBottomInset: false,
            // Force bottom sheet to be anchored to bottom
            autocompleteOnTrailingWhitespace: true,
            forceSearchOnZoomChanged: false,
          ),
        ),
        fullscreenDialog: false, // Ensure it's not fullscreen
      ),
    );
  }

  /// Show ride confirmation bottom sheet (like Ola/Uber)
  void _showRideConfirmationBottomSheet(BuildContext context, OrderModel orderModel) {
    // Check if bottom sheet is already showing to prevent duplicates
    if (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
      return;
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false, // Prevent accidental dismissal
      enableDrag: false, // Disable dragging to prevent dismissal
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54, // Darker barrier to indicate it's not dismissible
      builder: (context) => WillPopScope(
        onWillPop: () async {
          // Show confirmation dialog before allowing dismissal
          final shouldDismiss = await Get.dialog<bool>(
            AlertDialog(
              title: Text('Cancel Ride Search?'.tr),
              content: Text('Are you sure you want to cancel the driver search?'.tr),
              actions: [
                TextButton(
                  onPressed: () => Get.back(result: false),
                  child: Text('No'.tr),
                ),
                TextButton(
                  onPressed: () => Get.back(result: true),
                  child: Text('Yes, Cancel'.tr, style: const TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ) ?? false;
          
          if (shouldDismiss) {
            // Cancel the ride if user confirms
            final apiService = ApiService.instance;
            try {
              await apiService.post<Map<String, dynamic>>(
                '/mobile/rides/${orderModel.id}/cancel',
                body: {'reason': 'Cancelled by user - dismissed bottom sheet'},
                requireAuth: true,
              );
            } catch (e) {
              debugPrint('Error cancelling ride: $e');
            }
          }
          
          return shouldDismiss;
        },
        child: RideConfirmationBottomSheet(orderModel: orderModel),
      ),
    );
  }
}

