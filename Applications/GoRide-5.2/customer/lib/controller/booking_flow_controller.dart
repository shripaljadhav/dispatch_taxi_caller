import 'dart:convert';
import 'dart:developer';
import 'dart:math' as math;
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/model/zone_model.dart';
import 'package:customer/model/coupon_model.dart';
import 'package:customer/model/payment_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/api_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

/// Streamlined booking flow controller
/// Handles the complete booking process with step-by-step validation
class BookingFlowController extends GetxController {
  // API Repository (replaces FireStoreUtils)
  final ApiRepository _api = ApiRepository();
  
  // Step tracking
  RxInt currentStep = 0.obs; // 0: Location, 1: Service, 2: Payment, 3: Confirm

  // Location data
  Rx<LocationLatLng?> sourceLocation = Rx<LocationLatLng?>(null);
  Rx<LocationLatLng?> destinationLocation = Rx<LocationLatLng?>(null);
  RxString sourceAddress = ''.obs;
  RxString destinationAddress = ''.obs;

  // Service selection
  Rx<ServiceModel?> selectedService = Rx<ServiceModel?>(null);
  RxList<ServiceModel> availableServices = <ServiceModel>[].obs;

  // Zone data
  Rx<ZoneModel?> selectedZone = Rx<ZoneModel?>(null);
  RxList<ZoneModel> availableZones = <ZoneModel>[].obs;

  // Fare calculation
  RxDouble distance = 0.0.obs; // in km
  RxInt duration = 0.obs; // in seconds
  RxString distanceType = 'km'.obs;
  RxString estimatedFare = '0.00'.obs;
  RxBool isCalculatingFare = false.obs;

  // AC/Non-AC selection
  RxBool isAcSelected = false.obs;
  RxBool showAcOption = false.obs;

  // Payment
  RxString selectedPaymentMethod = ''.obs;
  Rx<PaymentModel> paymentModel = PaymentModel().obs;
  
  // Coupon
  final Rx<TextEditingController> couponCodeController = TextEditingController().obs;
  RxString appliedCouponCode = ''.obs;
  RxDouble couponDiscount = 0.0.obs;
  Rx<CouponModel?> appliedCoupon = Rx<CouponModel?>(null);

  // Additional options
  RxBool isScheduled = false.obs;
  Rx<DateTime?> scheduledDateTime = Rx<DateTime?>(null);
  RxInt passengerCount = 1.obs;
  
  // Corporate Account
  RxBool isCorporateAccount = false.obs;
  RxString corporateAccountName = 'Personal'.obs;
  
  // Fare breakdown
  RxDouble baseFare = 0.0.obs;
  RxDouble distanceCharge = 0.0.obs;
  RxDouble durationCharge = 0.0.obs;
  
  /// Update fare breakdown when fare is calculated
  void updateFareBreakdown(Map<String, dynamic>? fareData) {
    if (fareData != null) {
      baseFare.value = (fareData['base_fare'] ?? 0.0).toDouble();
      distanceCharge.value = (fareData['distance_charge'] ?? 0.0).toDouble();
      durationCharge.value = (fareData['duration_charge'] ?? 0.0).toDouble();
    }
  }
  RxString notes = ''.obs;
  
  // Ride for Someone Else
  RxBool isBookedForSomeoneElse = false.obs;
  final Rx<TextEditingController> bookedForNameController = TextEditingController().obs;
  final Rx<TextEditingController> bookedForPhoneController = TextEditingController().obs;
  
  String get bookedForName => bookedForNameController.value.text;
  String get bookedForPhone => bookedForPhoneController.value.text;

  // Multi-stop rides
  RxList<Map<String, dynamic>> stops = <Map<String, dynamic>>[].obs; // List of intermediate stops

  // Loading states
  RxBool isCreatingOrder = false.obs;
  RxBool isLoadingServices = false.obs;
  RxBool isLoadingZones = false.obs;
  
  // Track last created order to prevent duplicates
  RxString lastCreatedOrderId = ''.obs;
  DateTime? lastOrderCreatedAt;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
    // Auto-set pickup location to current location
    setCurrentLocationAsPickup();
  }

  /// Auto-set pickup location to current location
  Future<void> setCurrentLocationAsPickup() async {
    try {
      if (Constant.currentLocation != null) {
        final location = LocationLatLng(
          latitude: Constant.currentLocation!.latitude,
          longitude: Constant.currentLocation!.longitude,
        );
        
        // Get address from current location
        String address = '';
        try {
          if (Constant.selectedMapType == 'google') {
            final placemarks = await placemarkFromCoordinates(
              Constant.currentLocation!.latitude,
              Constant.currentLocation!.longitude,
            );
            if (placemarks.isNotEmpty) {
              final place = placemarks.first;
              address = "${place.name ?? ''}, ${place.subLocality ?? ''}, ${place.locality ?? ''}, ${place.administrativeArea ?? ''}";
            }
          }
        } catch (e) {
          log('Error getting address: $e');
          address = "${Constant.currentLocation!.latitude}, ${Constant.currentLocation!.longitude}";
        }
        
        if (address.isEmpty) {
          address = "${Constant.currentLocation!.latitude}, ${Constant.currentLocation!.longitude}";
        }
        
        setSourceLocation(location, address);
      }
    } catch (e) {
      log('Error setting current location as pickup: $e');
    }
  }

  /// Load services and zones on init
  Future<void> loadInitialData() async {
    await Future.wait([
      loadServices(),
      loadZones(),
      getPaymentData(),
    ]);
  }
  
  /// Load payment methods from API
  Future<void> getPaymentData() async {
    try {
      final paymentData = await _api.getPaymentSettings();
      if (paymentData != null) {
        paymentModel.value = paymentData;
        // Set default payment method if none selected
        if (selectedPaymentMethod.value.isEmpty) {
          if (paymentData.cash?.enable == true) {
            selectedPaymentMethod.value = paymentData.cash!.name ?? 'Cash';
          } else if (paymentData.wallet?.enable == true) {
            selectedPaymentMethod.value = paymentData.wallet!.name ?? 'Wallet';
          } else if (paymentData.strip?.enable == true) {
            selectedPaymentMethod.value = paymentData.strip!.name ?? 'Card';
          }
        }
      }
    } catch (e) {
      log('Error loading payment data: $e');
    }
  }

  /// Load available services
  Future<void> loadServices() async {
    try {
      isLoadingServices.value = true;
      final services = await _api.getServices();
      if (services.isNotEmpty) {
        availableServices.value = services;
        // Auto-select first service if only one available
        if (services.length == 1) {
          selectedService.value = services.first;
        }
      }
    } catch (e) {
      log('Error loading services: $e');
      ShowToastDialog.showToast('Failed to load services');
    } finally {
      isLoadingServices.value = false;
    }
  }

  /// Load available zones
  Future<void> loadZones() async {
    try {
      isLoadingZones.value = true;
      final zones = await _api.getZones();
      if (zones.isNotEmpty) {
        availableZones.value = zones;
      }
    } catch (e) {
      log('Error loading zones: $e');
    } finally {
      isLoadingZones.value = false;
    }
  }

  /// Set source location
  void setSourceLocation(LocationLatLng location, String address) {
    sourceLocation.value = location;
    sourceAddress.value = address;
    // Calculate distance if destination is also set
    if (destinationLocation.value != null) {
      if (stops.isNotEmpty) {
        recalculateRouteWithStops();
      } else {
        calculateDistanceAndDuration();
      }
      // Don't auto-advance, let user click Next button
    }
  }

  /// Set destination location
  void setDestinationLocation(LocationLatLng location, String address) {
    destinationLocation.value = location;
    destinationAddress.value = address;
    // Calculate distance if source is also set
    if (sourceLocation.value != null) {
      if (stops.isNotEmpty) {
        recalculateRouteWithStops();
      } else {
        calculateDistanceAndDuration();
      }
      // Don't auto-advance, let user click Next button
    }
  }

  /// Calculate distance and duration between source and destination
  Future<void> calculateDistanceAndDuration() async {
    if (sourceLocation.value == null || destinationLocation.value == null) {
      return;
    }

    try {
      isCalculatingFare.value = true;

      final sourceLat = sourceLocation.value!.latitude!;
      final sourceLng = sourceLocation.value!.longitude!;
      final destLat = destinationLocation.value!.latitude!;
      final destLng = destinationLocation.value!.longitude!;

      // Use Google Maps Distance Matrix API or OSRM
      final distanceResult = await _calculateDistance(
        sourceLat,
        sourceLng,
        destLat,
        destLng,
      );

      distance.value = distanceResult['distance'] ?? 0.0;
      duration.value = distanceResult['duration'] ?? 0;

      // Find zone for source location
      _findZoneForLocation(sourceLat, sourceLng);

      // Calculate fare if service is selected
      if (selectedService.value != null) {
        await calculateFare();
      }
    } catch (e) {
      log('Error calculating distance: $e');
      ShowToastDialog.showToast('Failed to calculate distance');
    } finally {
      isCalculatingFare.value = false;
    }
  }

  /// Calculate distance using Google Maps or OSRM
  Future<Map<String, dynamic>> _calculateDistance(
    double sourceLat,
    double sourceLng,
    double destLat,
    double destLng,
  ) async {
    // Try Google Maps Distance Matrix API first
    try {
      if (Constant.mapAPIKey.isNotEmpty) {
        final url =
            'https://maps.googleapis.com/maps/api/distancematrix/json?origins=$sourceLat,$sourceLng&destinations=$destLat,$destLng&key=${Constant.mapAPIKey}';
        final response = await http.get(Uri.parse(url));

        if (response.statusCode == 200) {
          final body = json.decode(response.body);
          if (body['status'] == 'OK') {
            final element = body['rows'][0]['elements'][0];
            if (element['status'] == 'OK') {
              final distanceInMeters = element['distance']['value'];
              final durationInSeconds = element['duration']['value'];

              return {
                'distance': distanceInMeters / 1000.0, // Convert to km
                'duration': durationInSeconds,
              };
            }
          }
        }
      }
    } catch (e) {
      log('Google Maps API error: $e');
    }

    // Fallback to Haversine formula
    return _haversineDistance(sourceLat, sourceLng, destLat, destLng);
  }

  /// Haversine distance calculation (fallback)
  Map<String, dynamic> _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // km

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.asin(math.sqrt(a));
    final distance = earthRadius * c;

    // Estimate duration (assuming average speed of 30 km/h)
    final estimatedDuration = (distance / 30 * 3600).toInt();

    return {
      'distance': distance,
      'duration': estimatedDuration,
    };
  }

  double _toRadians(double degrees) => degrees * (math.pi / 180);

  /// Save stops to order after creation
  Future<void> saveStopsToOrder(String orderId) async {
    try {
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/rides/$orderId/stops',
        body: {
          'stops': stops.asMap().entries.map((entry) {
            final index = entry.key;
            final stop = entry.value;
            return {
              'latitude': stop['latitude'],
              'longitude': stop['longitude'],
              'address': stop['address'],
              'sequence': index + 1, // Sequence starts from 1
            };
          }).toList(),
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (!response.success) {
        log('Failed to save stops to order: ${response.message}');
      }
    } catch (e) {
      log('Error saving stops to order: $e');
    }
  }

  /// Find zone for a given location with fallback logic
  void _findZoneForLocation(double latitude, double longitude) {
    // 1. Try polygon matching (exact match)
    for (var zone in availableZones) {
      if (zone.area != null && zone.area!.isNotEmpty) {
        // Check if point is in polygon
        final isInZone = Constant.isPointInPolygon(
          LatLng(latitude, longitude),
          zone.area!,
        );
        if (isInZone) {
          selectedZone.value = zone;
          log('✅ Zone found by polygon match: ${zone.id}');
          return;
        }
      }
    }
    
    // 2. Fallback: Find nearest zone by distance (if zones have center coordinates)
    if (availableZones.isNotEmpty) {
      ZoneModel? nearestZone;
      double minDistance = double.infinity;
      
      for (var zone in availableZones) {
        if (zone.latitude != null && zone.longitude != null) {
          final distance = _calculateHaversineDistance(
            latitude,
            longitude,
            zone.latitude!,
            zone.longitude!,
          );
          if (distance < minDistance) {
            minDistance = distance;
            nearestZone = zone;
          }
        }
      }
      
      if (nearestZone != null && minDistance < 50.0) {
        // Only use nearest zone if within 50km
        selectedZone.value = nearestZone;
        log('✅ Zone found by nearest distance: ${nearestZone.id} (${minDistance.toStringAsFixed(2)}km)');
        return;
      }
    }
    
    // 3. Fallback: Use service's default zone (if service has zone_id)
    // Note: Service model might not have zone_id, skip for now
    
    // 4. Final fallback: Use first available published zone
    if (availableZones.isNotEmpty) {
      final firstZone = availableZones.firstWhere(
        (z) => z.publish == true,
        orElse: () => availableZones.first,
      );
      selectedZone.value = firstZone;
      log('⚠️ Using fallback zone: ${firstZone.id} (no polygon/distance match found)');
      return;
    }
    
    // 5. No zones available - leave null (will be handled by backend)
    log('⚠️ No zones available for location: ($latitude, $longitude)');
  }
  
  /// Calculate Haversine distance between two points (in km)
  double _calculateHaversineDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth radius in kilometers
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }

  /// Select service
  void selectService(ServiceModel service) {
    selectedService.value = service;
    showAcOption.value = service.isAcNonAc == true;
    isAcSelected.value = false; // Reset AC selection
    calculateFare();
    // Don't auto-advance, let user click Next button
  }

  /// Add a stop to the route
  Future<void> addStop(LocationLatLng location, String address) async {
    stops.add({
      'latitude': location.latitude,
      'longitude': location.longitude,
      'address': address,
    });
    await recalculateRouteWithStops();
  }

  /// Remove a stop from the route
  Future<void> removeStop(int index) async {
    if (index >= 0 && index < stops.length) {
      stops.removeAt(index);
      await recalculateRouteWithStops();
    }
  }

  /// Reorder stops (move stop from oldIndex to newIndex)
  Future<void> reorderStop(int oldIndex, int newIndex) async {
    if (oldIndex >= 0 && oldIndex < stops.length && newIndex >= 0 && newIndex < stops.length) {
      final stop = stops.removeAt(oldIndex);
      stops.insert(newIndex, stop);
      await recalculateRouteWithStops();
    }
  }

  /// Recalculate route including all stops
  Future<void> recalculateRouteWithStops() async {
    if (sourceLocation.value == null || destinationLocation.value == null) {
      return;
    }

    try {
      double totalDistance = 0.0;
      int totalDuration = 0;

      // Calculate distance from source to first stop (or destination if no stops)
      LocationLatLng? currentLocation = sourceLocation.value;
      
      for (var stop in stops) {
        final stopLocation = LocationLatLng(
          latitude: stop['latitude'] as double,
          longitude: stop['longitude'] as double,
        );
        final routeData = await _calculateDistance(
          currentLocation!.latitude!,
          currentLocation.longitude!,
          stopLocation.latitude!,
          stopLocation.longitude!,
        );
        totalDistance += routeData['distance'] as double;
        totalDuration += routeData['duration'] as int;
        currentLocation = stopLocation;
      }

      // Calculate distance from last stop (or source) to destination
      if (currentLocation != null) {
        final routeData = await _calculateDistance(
          currentLocation.latitude!,
          currentLocation.longitude!,
          destinationLocation.value!.latitude!,
          destinationLocation.value!.longitude!,
        );
        totalDistance += routeData['distance'] as double;
        totalDuration += routeData['duration'] as int;
      }

      distance.value = totalDistance;
      duration.value = totalDuration;
      await calculateFare();
    } catch (e) {
      log('Error recalculating route with stops: $e');
    }
  }

  /// Calculate fare based on selected service and distance
  Future<void> calculateFare() async {
    if (selectedService.value == null || distance.value <= 0) {
      return;
    }

    try {
      final service = selectedService.value!;
      double fare = 0.0;

      // Basic fare
      final basicFare = double.tryParse(service.basicFareCharge ?? '0') ?? 0.0;
      final basicDistance = double.tryParse(service.basicFare ?? '0') ?? 0.0;
      final perKmCharge = double.tryParse(service.kmCharge ?? '0') ?? 0.0;
      final perMinuteCharge = double.tryParse(service.perMinuteCharge ?? '0') ?? 0.0;

      // Calculate fare
      if (distance.value <= basicDistance) {
        fare = basicFare;
      } else {
        final extraDistance = distance.value - basicDistance;
        fare = basicFare + (extraDistance * perKmCharge);
      }

      // Add time-based charge
      final minutes = duration.value / 60.0;
      fare += minutes * perMinuteCharge;

      // Add AC/Non-AC charges
      if (showAcOption.value && isAcSelected.value) {
        final acCharge = double.tryParse(service.acCharge ?? '0') ?? 0.0;
        fare += acCharge;
      } else if (showAcOption.value && !isAcSelected.value) {
        final nonAcCharge = double.tryParse(service.nonAcCharge ?? '0') ?? 0.0;
        fare += nonAcCharge;
      }

      // Apply taxes
      if (Constant.taxList != null && Constant.taxList!.isNotEmpty) {
        double taxAmount = 0.0;
        for (var tax in Constant.taxList!) {
          if (tax.enable == true) {
            final taxValue = double.tryParse(tax.tax ?? '0') ?? 0.0;
            if (tax.type == 'percentage') {
              taxAmount += fare * (taxValue / 100);
            } else {
              taxAmount += taxValue;
            }
          }
        }
        fare += taxAmount;
      }

      // Apply coupon discount if any
      fare -= couponDiscount.value;
      if (fare < 0) fare = 0.0;
      
      estimatedFare.value = fare.toStringAsFixed(2);
      
      // Update fare breakdown
      updateFareBreakdown({
        'base_fare': basicFare,
        'distance_charge': distance.value > basicDistance ? (distance.value - basicDistance) * perKmCharge : 0.0,
        'duration_charge': minutes * perMinuteCharge,
      });
    } catch (e) {
      log('Error calculating fare: $e');
      estimatedFare.value = '0.00';
      updateFareBreakdown(null);
    }
  }

  /// Select payment method
  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
    // Don't auto-advance, let user continue manually
  }

  /// Toggle AC selection
  void toggleAcSelection() {
    isAcSelected.value = !isAcSelected.value;
    calculateFare();
  }

  /// Toggle scheduled ride
  void toggleScheduledRide() {
    isScheduled.value = !isScheduled.value;
    if (!isScheduled.value) {
      scheduledDateTime.value = null;
    }
  }

  /// Set scheduled date/time
  void setScheduledDateTime(DateTime dateTime) {
    scheduledDateTime.value = dateTime;
    isScheduled.value = true;
  }

  /// Navigate to next step
  void nextStep() {
    if (currentStep.value < 2) {
      currentStep.value++;
    }
  }

  /// Navigate to previous step
  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  /// Go to specific step
  void goToStep(int step) {
    if (step >= 0 && step <= 2) {
      currentStep.value = step;
    }
  }
  
  /// Apply coupon code
  Future<void> applyCouponCode() async {
    final code = couponCodeController.value.text.trim();
    if (code.isEmpty) {
      ShowToastDialog.showToast('Please enter a coupon code');
      return;
    }
    
    try {
      ShowToastDialog.showLoader('Validating coupon...');
      final coupon = await _api.validateCoupon(code);
      ShowToastDialog.closeLoader();
      
      if (coupon != null && coupon.enable == true) {
        // Calculate discount based on coupon type
        double discount = 0.0;
        if (coupon.type == 'fix') {
          // Fixed amount discount
          discount = double.tryParse(coupon.amount ?? '0') ?? 0.0;
        } else if (coupon.type == 'percentage') {
          // Percentage discount
          final percentage = double.tryParse(coupon.amount ?? '0') ?? 0.0;
          discount = (double.tryParse(estimatedFare.value) ?? 0.0) * (percentage / 100);
        }
        
        couponDiscount.value = discount;
        appliedCouponCode.value = code;
        ShowToastDialog.showToast('Coupon applied successfully');
        calculateFare(); // Recalculate fare with discount
      } else {
        ShowToastDialog.showToast('Invalid or expired coupon code');
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      log('Error applying coupon: $e');
      ShowToastDialog.showToast('Invalid coupon code');
    }
  }

  /// Validate current step
  bool validateCurrentStep() {
    switch (currentStep.value) {
      case 0: // Location
        return sourceLocation.value != null && destinationLocation.value != null;
      case 1: // Service
        return selectedService.value != null;
      case 2: // Confirm
        return selectedPaymentMethod.value.isNotEmpty;
      default:
        return false;
    }
  }

  /// Create order
  Future<Map<String, dynamic>?> createOrder() async {
    if (!validateCurrentStep()) {
      ShowToastDialog.showToast('Please complete all required fields');
      return null;
    }

    if (sourceLocation.value == null ||
        destinationLocation.value == null ||
        selectedService.value == null ||
        selectedPaymentMethod.value.isEmpty) {
      ShowToastDialog.showToast('Please complete all required fields');
      return null;
    }

    try {
      isCreatingOrder.value = true;
      ShowToastDialog.showLoader('Creating order...');

      // Get MySQL customer ID from user profile (not Firebase UID)
      UserModel? currentUser = await _api.getCurrentUser();
      final customerId = currentUser?.id;
      if (customerId == null || customerId.isEmpty) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Please login to continue');
        isCreatingOrder.value = false;
        return null;
      }

      // Validate service selection
      if (selectedService.value == null || selectedService.value!.id == null || selectedService.value!.id!.isEmpty) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Please select a service');
        isCreatingOrder.value = false;
        return null;
      }

      // Note: lastOrderCreatedAt is now set in the UI before calling createOrder()
      // This prevents rapid duplicate clicks

      // Normalize payment type to lowercase (backend expects: cash, card, wallet, upi, other)
      String normalizedPaymentType = selectedPaymentMethod.value.toLowerCase().trim();
      if (normalizedPaymentType == 'cash') {
        normalizedPaymentType = 'cash';
      } else if (normalizedPaymentType.contains('card')) {
        normalizedPaymentType = 'card';
      } else if (normalizedPaymentType == 'wallet') {
        normalizedPaymentType = 'wallet';
      } else if (normalizedPaymentType == 'upi') {
        normalizedPaymentType = 'upi';
      } else {
        normalizedPaymentType = 'other'; // Default fallback
      }

      // Check wallet balance if payment type is wallet
      if (normalizedPaymentType == 'wallet') {
        final walletBalance = double.tryParse(currentUser?.walletAmount ?? '0') ?? 0.0;
        final fareAmount = double.tryParse(estimatedFare.value) ?? 0.0;
        
        if (walletBalance < fareAmount) {
          ShowToastDialog.closeLoader();
          isCreatingOrder.value = false;
          ShowToastDialog.showToast(
            'Insufficient wallet balance. Your wallet balance (₹${walletBalance.toStringAsFixed(2)}) is less than the ride fare (₹${fareAmount.toStringAsFixed(2)}). Please add money to your wallet or choose another payment method.'
          );
          return null;
        }
      }

      // Create order data map for API
      final orderDataMap = {
        'customer_id': customerId, // MySQL customer ID
        'service_id': selectedService.value!.id!,
        if (selectedZone.value?.id != null) 'zone_id': selectedZone.value!.id!,
        'source_latitude': sourceLocation.value!.latitude!,
        'source_longitude': sourceLocation.value!.longitude!,
        'source_address': sourceAddress.value, // Backend requires 'source_address'
        'source_location_name': sourceAddress.value, // Also include for compatibility
        'destination_latitude': destinationLocation.value!.latitude!,
        'destination_longitude': destinationLocation.value!.longitude!,
        'destination_address': destinationAddress.value, // Backend requires 'destination_address'
        'destination_location_name': destinationAddress.value, // Also include for compatibility
        'distance': distance.value,
        'duration': duration.value,
        'distance_type': distanceType.value,
        'offer_rate': double.tryParse(estimatedFare.value) ?? 0.0,
        'final_rate': double.tryParse(estimatedFare.value) ?? 0.0,
        if (showAcOption.value) 'is_ac_selected': isAcSelected.value,
        if (showAcOption.value)
          'ac_non_ac_charges': isAcSelected.value
              ? double.tryParse(selectedService.value!.acCharge ?? '0') ?? 0.0
              : double.tryParse(selectedService.value!.nonAcCharge ?? '0') ?? 0.0,
        'payment_type': normalizedPaymentType, // Normalized to lowercase
        'payment_status': 'pending',
        'status': 'Ride Placed',
        if (isScheduled.value && scheduledDateTime.value != null)
          'scheduled_at': scheduledDateTime.value!.toIso8601String(),
        'is_scheduled': isScheduled.value,
        if (isBookedForSomeoneElse.value && bookedForName.isNotEmpty)
          'booked_for': {
            'name': bookedForName,
            'phone': bookedForPhone,
          },
        if (stops.isNotEmpty)
          'stops': stops.map((stop) => {
            'latitude': stop['latitude'],
            'longitude': stop['longitude'],
            'address': stop['address'],
          }).toList(),
      };

      final createdOrder = await _api.createOrder(orderDataMap);

      ShowToastDialog.closeLoader();
      isCreatingOrder.value = false;

      if (createdOrder != null && createdOrder.id != null) {
        // Track the created order ID to prevent duplicates
        lastCreatedOrderId.value = createdOrder.id.toString();
        ShowToastDialog.showToast('Order created successfully');
        
        // Convert OrderModel to Map for compatibility
        return {
          'id': createdOrder.id,
          'order_id': createdOrder.id, // Use id as order_id
          'status': createdOrder.status,
          'customer_id': createdOrder.userId, // Use userId as customer_id
          'driver_id': createdOrder.driverId,
          'source_latitude': createdOrder.sourceLocationLAtLng?.latitude?.toString(),
          'source_longitude': createdOrder.sourceLocationLAtLng?.longitude?.toString(),
          'destination_latitude': createdOrder.destinationLocationLAtLng?.latitude?.toString(),
          'destination_longitude': createdOrder.destinationLocationLAtLng?.longitude?.toString(),
          // Add other fields as needed
        };
      } else {
        ShowToastDialog.showToast('Failed to create order');
        lastOrderCreatedAt = null; // Reset on failure
        return null;
      }
    } on ApiException catch (e) {
      // Handle API errors (including wallet balance errors from backend)
      ShowToastDialog.closeLoader();
      isCreatingOrder.value = false;
      
      // Check if it's a wallet balance error (422 status)
      if (e.statusCode == 422 && e.message.toLowerCase().contains('wallet')) {
        ShowToastDialog.showToast(e.message);
      } else {
        ShowToastDialog.showToast('Failed to create order: ${e.message}');
      }
      
      lastOrderCreatedAt = null; // Reset on failure
      return null;
    } catch (e) {
      log('Error creating order: $e');
      ShowToastDialog.closeLoader();
      isCreatingOrder.value = false;
      ShowToastDialog.showToast('Failed to create order: ${e.toString()}');
      lastOrderCreatedAt = null; // Reset on failure
      return null;
    }
  }

  /// Reset booking flow
  void reset() {
    currentStep.value = 0;
    sourceLocation.value = null;
    destinationLocation.value = null;
    sourceAddress.value = '';
    destinationAddress.value = '';
    selectedService.value = null;
    selectedZone.value = null;
    distance.value = 0.0;
    duration.value = 0;
    estimatedFare.value = '0.00';
    isAcSelected.value = false;
    showAcOption.value = false;
    selectedPaymentMethod.value = '';
    isScheduled.value = false;
    scheduledDateTime.value = null;
    notes.value = '';
  }
}

