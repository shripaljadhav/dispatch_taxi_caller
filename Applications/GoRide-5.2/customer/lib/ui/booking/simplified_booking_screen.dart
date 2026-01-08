import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:customer/controller/booking_flow_controller.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/ui/orders/ride_confirmation_screen.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/widgets/order_status_listener.dart';

class SimplifiedBookingScreen extends StatefulWidget {
  const SimplifiedBookingScreen({Key? key}) : super(key: key);

  @override
  State<SimplifiedBookingScreen> createState() => _SimplifiedBookingScreenState();
}

class _SimplifiedBookingScreenState extends State<SimplifiedBookingScreen> {
  GoogleMapController? _mapController;
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  final BookingFlowController _bookingController = Get.put(BookingFlowController());
  final ApiRepository _api = ApiRepository();
  
  String? _selectedServiceId;
  String _paymentMethod = 'cash';
  bool _showServices = false;
  bool _isLoadingServices = false;
  List<ServiceModel> _services = [];
  
  LocationLatLng? _pickupLocation;
  LocationLatLng? _dropoffLocation;
  String _pickupAddress = '';
  String _dropoffAddress = '';

  @override
  void initState() {
    super.initState();
    _loadServices();
    _setupLocationListeners();
  }

  void _setupLocationListeners() {
    // Listen to booking controller location changes
    ever(_bookingController.sourceLocation, (LocationLatLng? location) {
      if (location != null) {
        setState(() {
          _pickupLocation = location;
          _pickupAddress = _bookingController.sourceAddress.value;
          _pickupController.text = _pickupAddress;
        });
      }
    });
    
    ever(_bookingController.destinationLocation, (LocationLatLng? location) {
      if (location != null) {
        setState(() {
          _dropoffLocation = location;
          _dropoffAddress = _bookingController.destinationAddress.value;
          _dropoffController.text = _dropoffAddress;
          if (!_showServices) {
            setState(() => _showServices = true);
          }
        });
      }
    });
  }

  Future<void> _loadServices() async {
    setState(() => _isLoadingServices = true);
    try {
      final services = await _api.getServices();
      setState(() {
        _services = services.where((s) => s.enable == true && s.intercityType != true).toList();
        _isLoadingServices = false;
      });
    } catch (e) {
      setState(() => _isLoadingServices = false);
      ShowToastDialog.showToast('Failed to load services: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(37.7749, -122.4194),
              zoom: 14,
            ),
            onMapCreated: (controller) => _mapController = controller,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),
          
          // Top search bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.menu),
                                onPressed: () => Get.back(),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _pickupController,
                                  decoration: const InputDecoration(
                                    hintText: 'Pickup location',
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.my_location, color: Colors.green),
                                  ),
                                  onTap: () => _showLocationSearch(true),
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          Row(
                            children: [
                              const SizedBox(width: 48),
                              Expanded(
                                child: TextField(
                                  controller: _dropoffController,
                                  decoration: const InputDecoration(
                                    hintText: 'Where to?',
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.location_on, color: Colors.red),
                                  ),
                                  onTap: () => _showLocationSearch(false),
                                  onChanged: (value) {
                                    if (value.isNotEmpty && !_showServices) {
                                      setState(() => _showServices = true);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom sheet with services
          if (_showServices)
            DraggableScrollableSheet(
              initialChildSize: 0.5,
              minChildSize: 0.3,
              maxChildSize: 0.8,
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: _isLoadingServices
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.all(20),
                          children: [
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Choose a ride',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (_services.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(20),
                                child: Text('No services available'),
                              )
                            else
                              ..._services.map((service) => _buildServiceCard(service)).toList(),
                            const Divider(height: 32),
                            const Text(
                              'Payment',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildPaymentSelector(),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _selectedServiceId != null ? _confirmBooking : null,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _selectedServiceId != null
                                    ? 'CONFIRM ${_services.firstWhere((s) => s.id == _selectedServiceId).title?.first.title ?? "RIDE"}'
                                    : 'SELECT A RIDE',
                              ),
                            ),
                          ],
                        ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(ServiceModel service) {
    final isSelected = _selectedServiceId == service.id;
    final serviceName = service.title?.isNotEmpty == true
        ? service.title!.first.title ?? 'Standard'
        : 'Standard';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? const BorderSide(color: Colors.blue, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedServiceId = service.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.directions_car, size: 32, color: Colors.blue),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${service.kmCharge ?? "0"} per km',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${service.basicFare ?? "0"}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentSelector() {
    return Row(
      children: [
        Expanded(
          child: _paymentChip('cash', '💵 Cash'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _paymentChip('card', '💳 Card'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _paymentChip('wallet', '👛 Wallet'),
        ),
      ],
    );
  }

  Widget _paymentChip(String value, String label) {
    final isSelected = _paymentMethod == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _paymentMethod = value);
      },
    );
  }

  void _showLocationSearch(bool isPickup) async {
    try {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PlacePicker(
            apiKey: Constant.mapAPIKey,
            initialPosition: LatLng(
              _pickupLocation?.latitude ?? 37.7749,
              _pickupLocation?.longitude ?? -122.4194,
            ),
            onPlacePicked: (result) {
              final location = LocationLatLng(
                latitude: result.geometry!.location.lat,
                longitude: result.geometry!.location.lng,
              );
              final address = result.formattedAddress ?? '';
              
              if (isPickup) {
                _bookingController.setSourceLocation(location, address);
              } else {
                _bookingController.setDestinationLocation(location, address);
              }
              
              Navigator.pop(context);
            },
          ),
        ),
      );
    } catch (e) {
      ShowToastDialog.showToast('Error selecting location: $e');
    }
  }

  Future<void> _confirmBooking() async {
    if (_selectedServiceId == null) {
      ShowToastDialog.showToast('Please select a service');
      return;
    }

    if (_pickupLocation == null || _dropoffLocation == null) {
      ShowToastDialog.showToast('Please select pickup and dropoff locations');
      return;
    }

    try {
      ShowToastDialog.showLoader('Creating your ride...');
      
      // Set booking controller values
      _bookingController.selectedService.value = _services.firstWhere(
        (s) => s.id == _selectedServiceId,
      );
      _bookingController.selectedPaymentMethod.value = _paymentMethod;
      
      // Calculate distance and fare (will be done automatically when creating order)
      
      // Create order
      final orderData = await _bookingController.createOrder();
      
      ShowToastDialog.closeLoader();
      
      if (orderData != null && orderData['id'] != null) {
        // Convert to OrderModel
        final orderModel = OrderModel.fromJson(orderData);
        
        // Navigate to ride confirmation screen
        Get.to(
          () => RideConfirmationScreen(orderModel: orderModel),
        );
      } else {
        ShowToastDialog.showToast('Failed to create order');
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast('Error creating booking: $e');
    }
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }
}
