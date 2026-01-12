import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/home_controller.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'dart:developer';

/// Redesigned Customer Home Screen - Uber Style
/// Single-screen booking flow as per gap analysis recommendations
/// 
/// Key Features:
/// - Map-based main view
/// - Pickup/Dropoff inputs at top
/// - Draggable bottom sheet for service selection
/// - One-screen booking flow (7-9 screens reduced to 1)
/// - Bottom sheet with service cards
/// - Payment method selector
/// - Quick access to saved places
class HomeScreenRedesigned extends StatefulWidget {
  const HomeScreenRedesigned({Key? key}) : super(key: key);

  @override
  State<HomeScreenRedesigned> createState() => _HomeScreenRedesignedState();
}

class _HomeScreenRedesignedState extends State<HomeScreenRedesigned> {
  GoogleMapController? _mapController;
  final DraggableScrollableController _sheetController = DraggableScrollableController();
  bool _isDestinationSelected = false;
  ServiceModel? _selectedService;
  String _selectedPaymentMethod = 'cash';

  @override
  void dispose() {
    _sheetController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetX<HomeController>(
      init: HomeController(),
      builder: (controller) {
        // Fetch location on init
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (controller.currentLocation.value.isEmpty) {
            controller.getLocation();
          }
        });

        return Scaffold(
          body: Stack(
            children: [
              // Background Map
              GoogleMap(
                onMapCreated: (mapController) {
                  _mapController = mapController;
                },
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    controller.sourceLocationLat.value.isNotEmpty
                        ? double.parse(controller.sourceLocationLat.value)
                        : 18.664432,
                    controller.sourceLocationLng.value.isNotEmpty
                        ? double.parse(controller.sourceLocationLng.value)
                        : 73.8880295,
                  ),
                  zoom: 14,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                markers: _buildMarkers(controller),
                polylines: _buildPolylines(controller),
              ),

              // Top Bar - Pickup/Dropoff Inputs
              SafeArea(
                child: Column(
                  children: [
                    _buildTopSearchBar(context, controller),
                    
                    const Spacer(),
                    
                    // Draggable Bottom Sheet
                    _buildBottomSheet(controller),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Top Search Bar - Uber Style
  Widget _buildTopSearchBar(BuildContext context, HomeController controller) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Menu Button
                InkWell(
                  onTap: () {
                    Scaffold.of(context).openDrawer();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: const Icon(Icons.menu, size: 28),
                ),
                
                const SizedBox(width: 16),
                
                // Title
                Expanded(
                  child: Text(
                    'Where to?'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                
                // Profile Button
                InkWell(
                  onTap: () {
                    // Navigate to profile
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: const Icon(Icons.person, color: Colors.white, size: 22),
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Pickup Input
          InkWell(
            onTap: () => _selectPickupLocation(controller),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      controller.currentLocation.value.isEmpty
                          ? 'Current Location'.tr
                          : controller.currentLocation.value,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Destination Input
          InkWell(
            onTap: () => _selectDestination(controller),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      controller.destinationLocation.value.isEmpty
                          ? 'Where to?'.tr
                          : controller.destinationLocation.value,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: controller.destinationLocation.value.isEmpty
                            ? Colors.grey[600]
                            : Colors.black,
                        fontWeight: controller.destinationLocation.value.isEmpty
                            ? FontWeight.w400
                            : FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.search, color: Colors.grey),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Draggable Bottom Sheet
  Widget _buildBottomSheet(HomeController controller) {
    final hasDestination = controller.destinationLocation.value.isNotEmpty;

    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: hasDestination ? 0.4 : 0.25,
      minChildSize: 0.25,
      maxChildSize: 0.85,
      snap: true,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle Bar
                Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                if (!hasDestination)
                  _buildSavedPlaces(controller)
                else
                  _buildServiceSelection(controller),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Saved Places (Home, Work, Favorites)
  Widget _buildSavedPlaces(HomeController controller) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saved Places'.tr,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildSavedPlaceItem(
            icon: Icons.home,
            title: 'Home',
            subtitle: 'Add home address',
            onTap: () {
              // Add home logic
            },
          ),
          
          _buildSavedPlaceItem(
            icon: Icons.work,
            title: 'Work',
            subtitle: 'Add work address',
            onTap: () {
              // Add work logic
            },
          ),
          
          _buildSavedPlaceItem(
            icon: Icons.star,
            title: 'Saved Places',
            subtitle: 'View all saved places',
            onTap: () {
              // View saved places
            },
          ),
          
          const SizedBox(height: 16),
          
          // Recent Searches
          Text(
            'Recent'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No recent searches'.tr,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedPlaceItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  /// Service Selection Cards (Economy, Premium, XL)
  Widget _buildServiceSelection(HomeController controller) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose a ride'.tr,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          // Service Cards
          if (controller.serviceList.isNotEmpty)
            ...controller.serviceList.take(3).map((service) {
              return _buildServiceCard(
                service: service,
                isSelected: _selectedService?.id == service.id,
                onTap: () {
                  setState(() {
                    _selectedService = service;
                  });
                },
              );
            }).toList()
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Loading services...'.tr,
                  style: GoogleFonts.poppins(color: Colors.grey),
                ),
              ),
            ),
          
          const SizedBox(height: 20),
          
          // Payment Method
          _buildPaymentMethodSelector(),
          
          const SizedBox(height: 20),
          
          // Book Now Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _selectedService != null
                  ? () => _confirmBooking(controller)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Confirm Ride'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Schedule for later
          Center(
            child: TextButton(
              onPressed: () {
                // Schedule ride logic
              },
              child: Text(
                'Schedule for later'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required ServiceModel service,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Service Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.directions_car, size: 28),
            ),
            
            const SizedBox(width: 16),
            
            // Service Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name ?? 'Service',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '2-4 mins away',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            
            // Price
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Constant.amountShow(amount: '50'), // TODO: Calculate actual fare
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 20,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method'.tr,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            // Show payment method options
            _showPaymentMethodDialog();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _selectedPaymentMethod == 'cash'
                      ? Icons.money
                      : Icons.credit_card,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  _selectedPaymentMethod == 'cash' ? 'Cash' : 'Card',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                const Spacer(),
                const Icon(Icons.arrow_drop_down, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Helper methods
  void _selectPickupLocation(HomeController controller) {
    log('📍 Select pickup location');
    // TODO: Implement place picker
    ShowToastDialog.showToast('Select pickup location');
  }

  void _selectDestination(HomeController controller) {
    log('📍 Select destination');
    // TODO: Implement place picker
    ShowToastDialog.showToast('Select destination');
    
    // For demo: Set a dummy destination
    controller.destinationLocation.value = "Sample Destination";
    setState(() {
      _isDestinationSelected = true;
    });
  }

  void _showPaymentMethodDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.money),
                title: const Text('Cash'),
                trailing: _selectedPaymentMethod == 'cash'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'cash';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.credit_card),
                title: const Text('Card'),
                trailing: _selectedPaymentMethod == 'card'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'card';
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmBooking(HomeController controller) {
    log('🚀 Confirming booking...');
    ShowToastDialog.showToast('Booking ride...');
    // TODO: Implement actual booking logic
  }

  Set<Marker> _buildMarkers(HomeController controller) {
    // TODO: Add pickup and destination markers
    return {};
  }

  Set<Polyline> _buildPolylines(HomeController controller) {
    // TODO: Draw route between pickup and destination
    return {};
  }
}




