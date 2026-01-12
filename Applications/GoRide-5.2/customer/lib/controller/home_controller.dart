// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/dash_board_controller.dart';
import 'package:customer/controller/saved_addresses_controller.dart';
import 'package:customer/model/airport_model.dart';
import 'package:customer/model/banner_model.dart';
import 'package:customer/model/contact_model.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/favorite_location_model.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/payment_model.dart';
import 'package:customer/model/scheduled_ride_model.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/model/tax_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/model/zone_model.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/auth_service.dart';
import 'package:customer/services/websocket_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/utils/Preferences.dart';
import 'package:customer/utils/nominatim_helper.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:customer/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:osm_nominatim/osm_nominatim.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeController extends GetxController {
  // API Repository (replaces FireStoreUtils)
  final ApiRepository _api = ApiRepository();
  final WebSocketService _ws = WebSocketService();

  DashBoardController dashboardController = Get.put(DashBoardController());

  Rx<TextEditingController> sourceLocationController =
      TextEditingController().obs;
  Rx<TextEditingController> destinationLocationController =
      TextEditingController().obs;
  Rx<TextEditingController> offerYourRateController =
      TextEditingController().obs;
  Rx<ServiceModel> selectedType = ServiceModel().obs;

  Rx<LocationLatLng> sourceLocationLAtLng = LocationLatLng().obs;
  Rx<LocationLatLng> destinationLocationLAtLng = LocationLatLng().obs;

  RxString currentLocation = "".obs;
  RxBool isLoading = true.obs;
  RxList<ServiceModel> serviceList = <ServiceModel>[].obs;
  RxList bannerList = <BannerModel>[].obs;
  RxList<ZoneModel> zoneList = <ZoneModel>[].obs;
  Rx<ZoneModel> selectedZone = ZoneModel().obs;
  Rx<UserModel> userModel = UserModel().obs;
  RxList<FavoriteLocationModel> savedAddresses = <FavoriteLocationModel>[].obs;
  RxList<ScheduledRideModel> upcomingRides = <ScheduledRideModel>[].obs;
  RxList<Map<String, dynamic>> recentDestinations =
      <Map<String, dynamic>>[].obs;
  RxBool isAcSelected = false.obs;
  // Nearby drivers for map display
  RxList<DriverUserModel> nearbyDrivers = <DriverUserModel>[].obs;
  RxBool isLoadingDrivers = false.obs;
  RxDouble extraDistance = 0.0.obs;

  // Driver marker icon (car icon)
  BitmapDescriptor? driverCarIcon;

  // Firebase stream subscriptions for real-time driver location updates
  final Map<String, StreamSubscription> _driverLocationSubscriptions = {};
  // Multi-stop/waypoint functionality
  RxList<Map<String, dynamic>> stops = <Map<String, dynamic>>[].obs;
  final PageController pageController =
      PageController(viewportFraction: 0.96, keepPage: true);

  var colors = [
    AppColors.serviceColor1,
    AppColors.serviceColor2,
    AppColors.serviceColor3,
  ];

  String? startNightTime;
  String? endNightTime;
  DateTime startNightTimeString = DateTime.now();
  DateTime endNightTimeString = DateTime.now();

  @override
  void onInit() {
    super.onInit();
    // Initialize with loading message
    currentLocation.value = "Getting your location...".tr;
  }

  @override
  void onReady() {
    super.onReady();
    // Load car icon for driver markers
    _loadDriverCarIcon();
    // Fetch location when controller is ready
    getLocation();
    getServiceType();
    getPaymentData();
    getContact();
    // Start fetching nearby drivers after location is available
    Future.delayed(const Duration(seconds: 3), () {
      fetchNearbyDrivers();
      // Refresh driver locations every 30 seconds (API polling)
      Timer.periodic(const Duration(seconds: 30), (_) {
        fetchNearbyDrivers();
      });
    });
  }

  @override
  void onClose() {
    // Cancel all Firebase stream subscriptions
    for (var subscription in _driverLocationSubscriptions.values) {
      subscription.cancel();
    }
    _driverLocationSubscriptions.clear();
    super.onClose();
  }

  /// Load car icon for driver markers
  Future<void> _loadDriverCarIcon() async {
    try {
      if (Constant.selectedMapType != 'osm') {
        final Uint8List carIconBytes =
            await Constant().getBytesFromAsset('assets/images/ic_cab.png', 60);
        driverCarIcon = BitmapDescriptor.fromBytes(carIconBytes);
        debugPrint('✅ [HomeController] Driver car icon loaded');
      }
    } catch (e) {
      debugPrint('❌ [HomeController] Error loading driver car icon: $e');
    }
  }

  /// Setup Firebase real-time stream for driver location updates
  void _setupDriverLocationStreams() {
    // Cancel existing subscriptions
    for (var subscription in _driverLocationSubscriptions.values) {
      subscription.cancel();
    }
    _driverLocationSubscriptions.clear();

    debugPrint(
        '📍 [HomeController] Setting up Firebase streams for ${nearbyDrivers.length} drivers');

    // Setup stream for each nearby driver
    for (var driver in nearbyDrivers) {
      if (driver.id != null && driver.id!.isNotEmpty) {
        final driverId = driver.id!;

        // Skip if already subscribed
        if (_driverLocationSubscriptions.containsKey(driverId)) {
          debugPrint(
              '⏭️ [HomeController] Already subscribed to driver: $driverId');
          continue;
        }

        debugPrint(
            '🔌 [HomeController] Setting up stream for driver: $driverId');

        // Subscribe to WebSocket for real-time driver location updates
        final subscription =
            _ws.subscribe('driver_location_$driverId').listen((message) {
          if (message['type'] == 'driver_location_update') {
            try {
              final latitude = message['latitude'] as double?;
              final longitude = message['longitude'] as double?;
              final rotation = (message['rotation'] as num?)?.toDouble() ?? 0.0;

              debugPrint(
                  '📡 [HomeController] WebSocket update for driver $driverId: lat=$latitude, lng=$longitude');

              if (latitude != null && longitude != null) {
                // Find and update driver in nearbyDrivers list
                final index = nearbyDrivers.indexWhere((d) => d.id == driverId);
                if (index != -1) {
                  final updatedDriver = nearbyDrivers[index];
                  updatedDriver.location = LocationLatLng(
                    latitude: latitude,
                    longitude: longitude,
                  );
                  updatedDriver.rotation = rotation;

                  // Update the list to trigger UI rebuild
                  nearbyDrivers[index] = updatedDriver;
                  nearbyDrivers.refresh();

                  debugPrint(
                      '🔄 [HomeController] Updated driver location: $driverId -> (${updatedDriver.location!.latitude}, ${updatedDriver.location!.longitude})');
                } else {
                  debugPrint(
                      '⚠️ [HomeController] Driver $driverId not found in nearbyDrivers list');
                }
              } else {
                debugPrint(
                    '⚠️ [HomeController] Driver $driverId location data is null or incomplete');
              }
            } catch (e, stackTrace) {
              debugPrint(
                  '❌ [HomeController] Error processing driver location update: $e');
              debugPrint('❌ [HomeController] Stack trace: $stackTrace');
            }
          } else {
            debugPrint(
                '⚠️ [HomeController] Snapshot does not exist for driver: $driverId');
          }
        }, onError: (error) {
          debugPrint(
              '❌ [HomeController] Firebase stream error for driver $driverId: $error');
        });

        _driverLocationSubscriptions[driverId] = subscription;
        debugPrint(
            '✅ [HomeController] Stream subscribed for driver: $driverId');
      } else {
        debugPrint('⚠️ [HomeController] Driver has no id: ${driver.id}');
      }
    }

    debugPrint(
        '✅ [HomeController] Setup ${_driverLocationSubscriptions.length} driver location streams');
  }

  /// Fetch nearby active drivers for map display
  Future<void> fetchNearbyDrivers() async {
    if (Constant.currentLocation == null ||
        serviceList.isEmpty ||
        zoneList.isEmpty) {
      return;
    }

    try {
      isLoadingDrivers.value = true;

      // Use API to fetch nearby drivers
      final apiService = ApiService.instance;
      final queryParams = <String, String>{
        'latitude': Constant.currentLocation!.latitude.toString(),
        'longitude': Constant.currentLocation!.longitude.toString(),
        // radius is determined by backend from tenant/global settings
        if (serviceList.isNotEmpty && serviceList.first.id != null)
          'service_id': serviceList.first.id!,
        if (zoneList.isNotEmpty && zoneList.first.id != null)
          'zone_id': zoneList.first.id!,
      };

      debugPrint(
          '📍 [HomeController] Fetching nearby drivers from API: $queryParams');

      // Check if token exists before making request
      var token = await apiService.getToken();
      if (token == null || token.isEmpty) {
        debugPrint(
            '⚠️ [HomeController] No authentication token found. Attempting to refresh token...');

        // Try to refresh token using Firebase
        try {
          final authService = AuthService.instance;
          final refreshed =
              await authService.refreshToken(userType: 'customer');
          if (refreshed) {
            token = await apiService.getToken();
            debugPrint('✅ [HomeController] Token refreshed successfully');
          } else {
            debugPrint(
                '❌ [HomeController] Failed to refresh token. User may need to login again.');
            nearbyDrivers.value = [];
            return;
          }
        } catch (e) {
          debugPrint('❌ [HomeController] Error refreshing token: $e');
          nearbyDrivers.value = [];
          return;
        }
      }
      debugPrint(
          '🔑 [HomeController] Token found (length: ${token?.length ?? 0}), proceeding with authenticated request');

      final response = await apiService.get<List<dynamic>>(
        '/mobile/customer/nearby-drivers',
        queryParams: queryParams,
        requireAuth: true, // Requires authentication (user must be logged in)
        parser: (data) {
          if (data is List) {
            return data;
          }
          return [];
        },
      );

      if (response.success && response.data != null) {
        // Convert API response to DriverUserModel
        nearbyDrivers.value = (response.data as List).map((driverData) {
          // Extract location from current_latitude/current_longitude (API format)
          // or from nested location object (if present)
          Map<String, dynamic>? locationData;
          if (driverData['current_latitude'] != null && driverData['current_longitude'] != null) {
            // API returns current_latitude and current_longitude directly
            locationData = {
              'latitude': driverData['current_latitude']?.toString(),
              'longitude': driverData['current_longitude']?.toString(),
            };
          } else if (driverData['location'] != null) {
            // Fallback: nested location object
            locationData = {
              'latitude': driverData['location']['latitude']?.toString(),
              'longitude': driverData['location']['longitude']?.toString(),
            };
          }
          
          return DriverUserModel.fromJson({
            'id': driverData['id']?.toString(),
            'firebase_id': driverData['firebase_id']?.toString(),
            'fullName': driverData['full_name']?.toString(),
            'phoneNumber': driverData['phone_number']?.toString(),
            'countryCode': driverData['country_code']?.toString(),
            'email': driverData['email']?.toString(),
            'profilePic': driverData['profile_pic']?.toString() ?? '',
            'isOnline': driverData['is_online'] == 1 || driverData['is_online'] == true,
            'serviceId': driverData['service_id']?.toString(),
            'rotation': driverData['rotation']?.toString() ?? 
                       driverData['bearing']?.toString() ?? 
                       '0.0',
            'location': locationData,
            'vehicleInformation': driverData['vehicle'] != null
                ? {
                    'vehicleNumber': driverData['vehicle']
                            ['registration_number']
                        ?.toString(),
                    'vehicleTypeId': driverData['vehicle']['vehicle_type']
                            ?['id']
                        ?.toString(),
                    'seats': driverData['vehicle']['vehicle_type']?['seats']
                            ?.toString() ??
                        '0',
                  }
                : null,
            'distance_km': driverData['distance_km']?.toString(),
          });
        }).where((driver) {
          return driver.isOnline == true &&
              driver.location != null &&
              driver.location!.latitude != null &&
              driver.location!.longitude != null;
        }).toList();

        debugPrint(
            '📍 [HomeController] Found ${nearbyDrivers.length} nearby drivers from API');

        // Setup Firebase real-time streams for driver location updates
        _setupDriverLocationStreams();
      } else {
        debugPrint(
            '⚠️ [HomeController] API returned no drivers: ${response.message}');
        nearbyDrivers.value = [];
        // Cancel streams if no drivers
        for (var subscription in _driverLocationSubscriptions.values) {
          subscription.cancel();
        }
        _driverLocationSubscriptions.clear();
      }
    } catch (e) {
      debugPrint('❌ [HomeController] Error fetching nearby drivers: $e');
      // API-only approach - no Firebase fallback
      nearbyDrivers.value = [];
      // Cancel streams on error
      for (var subscription in _driverLocationSubscriptions.values) {
        subscription.cancel();
      }
      _driverLocationSubscriptions.clear();
    } finally {
      isLoadingDrivers.value = false;
    }
  }

  Future<void> getLocation() async {
    try {
      debugPrint('📍 [HomeController] getLocation: Starting location request');

      // Set initial loading message
      if (currentLocation.value.isEmpty) {
        currentLocation.value = "Getting your location...".tr;
        update();
      }

      Constant.currentLocation = await Utils.getCurrentLocation();
      debugPrint(
          '📍 [HomeController] getLocation: Location obtained: ${Constant.currentLocation?.latitude}, ${Constant.currentLocation?.longitude}');

      if (Constant.currentLocation == null) {
        debugPrint(
            '📍 [HomeController] getLocation: Location is null, returning');
        currentLocation.value = "Unable to get location".tr;
        update();
        return;
      }

      debugPrint(
          '📍 [HomeController] getLocation: Selected map type: ${Constant.selectedMapType}');

      if (Constant.selectedMapType == 'google') {
        debugPrint(
            '📍 [HomeController] getLocation: Using Google Maps for reverse geocoding');
        try {
          List<Placemark> placeMarks = await placemarkFromCoordinates(
            Constant.currentLocation!.latitude,
            Constant.currentLocation!.longitude,
          );
          debugPrint(
              '📍 [HomeController] getLocation: Placemarks received: ${placeMarks.length}');
          if (placeMarks.isNotEmpty) {
            Constant.country = placeMarks.first.country ?? '';
            Constant.city = placeMarks.first.locality ?? '';
            currentLocation.value =
                "${placeMarks.first.name ?? ''}, ${placeMarks.first.subLocality ?? ''}, ${placeMarks.first.locality ?? ''}, ${placeMarks.first.administrativeArea ?? ''}, ${placeMarks.first.postalCode ?? ''}, ${placeMarks.first.country ?? ''}";
            // Also set the source location controller
            sourceLocationController.value.text = currentLocation.value;
            sourceLocationLAtLng.value = LocationLatLng(
              latitude: Constant.currentLocation!.latitude,
              longitude: Constant.currentLocation!.longitude,
            );
            debugPrint(
                '📍 [HomeController] getLocation: Address resolved: ${currentLocation.value}');
          } else {
            debugPrint(
                '📍 [HomeController] getLocation: No placemarks found, using coordinates');
            currentLocation.value =
                "${Constant.currentLocation!.latitude}, ${Constant.currentLocation!.longitude}";
            sourceLocationController.value.text = currentLocation.value;
            sourceLocationLAtLng.value = LocationLatLng(
              latitude: Constant.currentLocation!.latitude,
              longitude: Constant.currentLocation!.longitude,
            );
          }
        } catch (geocodeError) {
          debugPrint(
              '📍 [HomeController] getLocation: Geocoding error: $geocodeError');
          // Fallback to coordinates if geocoding fails
          currentLocation.value =
              "${Constant.currentLocation!.latitude}, ${Constant.currentLocation!.longitude}";
          sourceLocationController.value.text = currentLocation.value;
          sourceLocationLAtLng.value = LocationLatLng(
            latitude: Constant.currentLocation!.latitude,
            longitude: Constant.currentLocation!.longitude,
          );
          Constant.country = '';
          Constant.city = '';
        }
      } else {
        debugPrint(
            '📍 [HomeController] getLocation: Using Nominatim for reverse geocoding');
        // Show loading message while getting address
        currentLocation.value = "Getting your address...";
        update();

        try {
          // Try Nominatim with retry
          Place? place;
          int retries = 2;
          for (int i = 0; i < retries; i++) {
            try {
              place = await NominatimHelper.reverseSearch(
                lat: Constant.currentLocation!.latitude,
                lon: Constant.currentLocation!.longitude,
                zoom: 14,
                addressDetails: true,
                extraTags: true,
                nameDetails: true,
              );
              if (place != null &&
                  place.displayName != null &&
                  place.displayName!.isNotEmpty) {
                break; // Success, exit retry loop
              }
            } catch (e) {
              debugPrint(
                  '📍 [HomeController] getLocation: Nominatim attempt ${i + 1} failed: $e');
              if (i < retries - 1) {
                await Future.delayed(
                    Duration(milliseconds: 500)); // Wait before retry
              }
            }
          }

          if (place != null &&
              place.displayName != null &&
              place.displayName!.isNotEmpty) {
            debugPrint(
                '📍 [HomeController] getLocation: Nominatim place received: ${place.displayName}');
            currentLocation.value = place.displayName!;
            sourceLocationController.value.text = currentLocation.value;
            sourceLocationLAtLng.value = LocationLatLng(
              latitude: Constant.currentLocation!.latitude,
              longitude: Constant.currentLocation!.longitude,
            );
            Constant.country = place.address?['country'] ?? '';
            Constant.city = place.address?['city'] ?? '';
            debugPrint(
                '📍 [HomeController] getLocation: Address resolved: ${currentLocation.value}');
          } else {
            // Try Google Geocoding as fallback
            debugPrint(
                '📍 [HomeController] getLocation: Nominatim failed, trying Google Geocoding...');
            try {
              List<Placemark> placeMarks = await placemarkFromCoordinates(
                Constant.currentLocation!.latitude,
                Constant.currentLocation!.longitude,
              );
              if (placeMarks.isNotEmpty) {
                Constant.country = placeMarks.first.country ?? '';
                Constant.city = placeMarks.first.locality ?? '';
                currentLocation.value =
                    "${placeMarks.first.name ?? ''}, ${placeMarks.first.subLocality ?? ''}, ${placeMarks.first.locality ?? ''}, ${placeMarks.first.administrativeArea ?? ''}, ${placeMarks.first.postalCode ?? ''}, ${placeMarks.first.country ?? ''}";
                sourceLocationController.value.text = currentLocation.value;
                sourceLocationLAtLng.value = LocationLatLng(
                  latitude: Constant.currentLocation!.latitude,
                  longitude: Constant.currentLocation!.longitude,
                );
                debugPrint(
                    '📍 [HomeController] getLocation: Google Geocoding address resolved: ${currentLocation.value}');
              } else {
                throw Exception('No placemarks found');
              }
            } catch (googleError) {
              debugPrint(
                  '📍 [HomeController] getLocation: Google Geocoding also failed: $googleError');
              // Last resort: show a formatted address string
              currentLocation.value =
                  "Location: ${Constant.currentLocation!.latitude.toStringAsFixed(4)}, ${Constant.currentLocation!.longitude.toStringAsFixed(4)}";
              sourceLocationController.value.text = currentLocation.value;
              sourceLocationLAtLng.value = LocationLatLng(
                latitude: Constant.currentLocation!.latitude,
                longitude: Constant.currentLocation!.longitude,
              );
              Constant.country = '';
              Constant.city = '';
            }
          }
        } catch (nominatimError) {
          debugPrint(
              '📍 [HomeController] getLocation: All geocoding methods failed: $nominatimError');
          // Try Google Geocoding as fallback
          try {
            List<Placemark> placeMarks = await placemarkFromCoordinates(
              Constant.currentLocation!.latitude,
              Constant.currentLocation!.longitude,
            );
            if (placeMarks.isNotEmpty) {
              Constant.country = placeMarks.first.country ?? '';
              Constant.city = placeMarks.first.locality ?? '';
              currentLocation.value =
                  "${placeMarks.first.name ?? ''}, ${placeMarks.first.subLocality ?? ''}, ${placeMarks.first.locality ?? ''}, ${placeMarks.first.administrativeArea ?? ''}, ${placeMarks.first.postalCode ?? ''}, ${placeMarks.first.country ?? ''}";
              sourceLocationController.value.text = currentLocation.value;
              sourceLocationLAtLng.value = LocationLatLng(
                latitude: Constant.currentLocation!.latitude,
                longitude: Constant.currentLocation!.longitude,
              );
              debugPrint(
                  '📍 [HomeController] getLocation: Google Geocoding fallback successful: ${currentLocation.value}');
            } else {
              throw Exception('No placemarks found');
            }
          } catch (googleError) {
            debugPrint(
                '📍 [HomeController] getLocation: Google Geocoding fallback also failed: $googleError');
            // Last resort: show a formatted address string
            currentLocation.value =
                "Location: ${Constant.currentLocation!.latitude.toStringAsFixed(4)}, ${Constant.currentLocation!.longitude.toStringAsFixed(4)}";
            sourceLocationController.value.text = currentLocation.value;
            sourceLocationLAtLng.value = LocationLatLng(
              latitude: Constant.currentLocation!.latitude,
              longitude: Constant.currentLocation!.longitude,
            );
            Constant.country = '';
            Constant.city = '';
          }
        }
      }

      // Update UI after location is set
      update();
      debugPrint(
          '📍 [HomeController] getLocation: Location process completed successfully');
      debugPrint(
          '📍 [HomeController] getLocation: Current location value: ${currentLocation.value}');
    } catch (e, stackTrace) {
      debugPrint('📍 [HomeController] getLocation: Error occurred: $e');
      debugPrint('📍 [HomeController] getLocation: Stack trace: $stackTrace');

      // Set a default location string if we have coordinates
      if (Constant.currentLocation != null) {
        debugPrint(
            '📍 [HomeController] getLocation: Setting fallback location with coordinates');
        currentLocation.value =
            "${Constant.currentLocation!.latitude}, ${Constant.currentLocation!.longitude}";
        sourceLocationController.value.text = currentLocation.value;
        sourceLocationLAtLng.value = LocationLatLng(
          latitude: Constant.currentLocation!.latitude,
          longitude: Constant.currentLocation!.longitude,
        );
        update();
      } else {
        debugPrint(
            '📍 [HomeController] getLocation: No location coordinates available');
      }

      // Only show error toast for permission issues, not for geocoding failures
      if (e.toString().contains('permanently denied') ||
          e.toString().contains('disabled') ||
          e.toString().contains('denied')) {
        ShowToastDialog.showToast(
          e.toString().contains('permanently denied')
              ? "Location permission is permanently denied. Please enable it from app settings."
              : e.toString().contains('disabled')
                  ? "Location services are disabled. Please enable location services in your device settings."
                  : "Location permission is denied. Please grant location permission to use this feature.",
          duration: const Duration(seconds: 4),
        );
      } else {
        // For geocoding errors, just log - don't show error to user
        debugPrint(
            '📍 [HomeController] getLocation: Address lookup failed, but location coordinates are available. Map should work.');
      }
    }
  }

  getServiceType() async {
    debugPrint(
        '🔄 [HomeController] Starting getServiceType - Loading all data...');

    // Load services from API
    try {
      debugPrint('📡 [HomeController] Calling API: getServices');
      List<ServiceModel> services = await _api.getServices();
      debugPrint(
          '📡 [HomeController] API Response - Services: ${services.length} items');
      serviceList.value = services;
      if (serviceList.isNotEmpty) {
        selectedType.value = serviceList.first;
        debugPrint(
            '✅ [HomeController] Services loaded: ${services.length} services');
        debugPrint(
            '✅ [HomeController] First service: ${Constant.localizationTitle(selectedType.value.title)} (ID: ${selectedType.value.id})');
      } else {
        debugPrint(
            '❌ [HomeController] No services found from API or Firebase!');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [HomeController] Error loading services: $e');
      debugPrint('❌ [HomeController] Stack trace: $stackTrace');
      serviceList.value = [];
    }

    try {
      debugPrint('📡 [HomeController] Loading banners...');
      final banners = await ApiRepository().getBanners();
      bannerList.value = banners;
      debugPrint(
          '✅ [HomeController] Banners loaded: ${bannerList.length} items');
    } catch (e) {
      debugPrint('❌ [HomeController] Exception loading banners: $e');
      bannerList.value = [];
    }

    try {
      debugPrint('📡 [HomeController] Calling API: getTaxList');
      final response =
          await ApiService.instance.get('/taxes', requireAuth: false);
      if (response.success && response.data != null) {
        final data = response.data is List
            ? response.data
            : (response.data as Map)['data'];
        Constant.taxList =
            (data as List).map((item) => TaxModel.fromJson(item)).toList();
        debugPrint(
            '✅ [HomeController] Tax list loaded: ${Constant.taxList?.length} items');
      } else {
        debugPrint('⚠️ [HomeController] Tax list is empty');
      }
    } catch (e) {
      debugPrint('❌ [HomeController] Exception loading tax list: $e');
    }

    try {
      debugPrint('📡 [HomeController] Calling API: getAirports');
      final response =
          await ApiService.instance.get('/airports', requireAuth: false);
      if (response.success && response.data != null) {
        final data = response.data is List
            ? response.data
            : (response.data as Map)['data'];
        Constant.airaPortList =
            (data as List).map((item) => AriPortModel.fromJson(item)).toList();
        debugPrint(
            '✅ [HomeController] Airports loaded: ${Constant.airaPortList?.length ?? 0} items');
      } else {
        debugPrint('⚠️ [HomeController] Airports list is null');
      }
    } catch (e) {
      debugPrint('❌ [HomeController] Exception loading airports: $e');
    }

    // Load saved addresses
    debugPrint('📡 [HomeController] Loading saved addresses...');
    await loadSavedAddresses();

    // Load upcoming scheduled rides
    debugPrint('📡 [HomeController] Loading scheduled rides...');
    await loadUpcomingScheduledRides();

    // Load recent destinations
    debugPrint('📡 [HomeController] Loading recent destinations...');
    await loadRecentDestinations();

    try {
      String token = await NotificationService.getToken();
      debugPrint('📡 [HomeController] FCM Token: ${token.substring(0, 20)}...');

      // Load user profile from API
      debugPrint('📡 [HomeController] Calling API: getCurrentUser');
      UserModel? profile = await _api.getCurrentUser();
      debugPrint(
          '✅ [HomeController] Profile loaded from API: ${profile != null ? "Found" : "Not found"}');
      if (profile != null) {
        userModel.value = profile;
        userModel.value.fcmToken = token;
        debugPrint('📡 [HomeController] Updating user with FCM token...');
        await _api.updateProfile({'fcm_token': token});
        debugPrint('✅ [HomeController] User profile updated via API');
      } else {
        debugPrint('❌ [HomeController] User profile not found!');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [HomeController] Error loading user profile: $e');
      debugPrint('❌ [HomeController] Stack trace: $stackTrace');
    }

    isLoading.value = false;
    debugPrint('✅ [HomeController] getServiceType completed');
  }

  /// Load saved addresses from API
  Future<void> loadSavedAddresses() async {
    try {
      debugPrint('📡 [HomeController] Loading saved addresses from API...');
      final savedAddressesController = Get.put(SavedAddressesController());
      await savedAddressesController.loadFavorites();
      savedAddresses.value = savedAddressesController.favoriteLocations;
      debugPrint(
          '✅ [HomeController] Saved addresses loaded: ${savedAddresses.value.length} items');
    } catch (e, stackTrace) {
      debugPrint('❌ [HomeController] Error loading saved addresses: $e');
      debugPrint('❌ [HomeController] Stack trace: $stackTrace');
      savedAddresses.value = [];
    }
  }

  /// Select saved address as source or destination
  void selectSavedAddress(FavoriteLocationModel address,
      {bool isSource = true}) {
    if (isSource) {
      // Create new controller to trigger UI update
      final newController = TextEditingController(text: address.address ?? '');
      sourceLocationController.value = newController;
      sourceLocationLAtLng.value = LocationLatLng(
        latitude: address.latitude ?? 0.0,
        longitude: address.longitude ?? 0.0,
      );
    } else {
      // Create new controller to trigger UI update
      final newController = TextEditingController(text: address.address ?? '');
      destinationLocationController.value = newController;
      destinationLocationLAtLng.value = LocationLatLng(
        latitude: address.latitude ?? 0.0,
        longitude: address.longitude ?? 0.0,
      );
    }
    calculateDurationAndDistance();
    calculateAmount();
  }

  RxString duration = "".obs;
  RxString distance = "".obs;
  RxString amount = "".obs;
  RxString acCharge = "".obs;
  RxString nonAcCharge = "".obs;
  RxString basicFare = "".obs;
  RxString basicFareCharge = "".obs;
  RxString nightCharge = "".obs;
  RxDouble totalAmount = 0.0.obs;
  RxDouble totalNightFare = 0.0.obs;
  RxBool isAcNonAc = false.obs;
  DateTime currentTime = DateTime.now();
  DateTime currentDate = DateTime.now();

  double convertToMinutes(String duration) {
    double durationValue = 0.0;

    try {
      final RegExp hoursRegex = RegExp(r"(\d+)\s*hour");
      final RegExp minutesRegex = RegExp(r"(\d+)\s*min");

      final Match? hoursMatch = hoursRegex.firstMatch(duration);
      if (hoursMatch != null) {
        int hours = int.parse(hoursMatch.group(1)!.trim());
        durationValue += hours * 60;
      }

      final Match? minutesMatch = minutesRegex.firstMatch(duration);
      if (minutesMatch != null) {
        int minutes = int.parse(minutesMatch.group(1)!.trim());
        durationValue += minutes;
      }
    } catch (e) {
      print("Exception: $e");
      throw FormatException("Invalid duration format: $duration");
    }

    return durationValue;
  }

  calculateDurationAndDistance() async {
    if (Constant.selectedMapType == 'osm') {
      if (sourceLocationLAtLng.value.latitude != null &&
          destinationLocationLAtLng.value.latitude != null) {
        ShowToastDialog.showLoader("Please wait");
        await Constant.getDurationOsmDistance(
                LatLng(sourceLocationLAtLng.value.latitude!,
                    sourceLocationLAtLng.value.longitude!),
                LatLng(destinationLocationLAtLng.value.latitude!,
                    destinationLocationLAtLng.value.longitude!))
            .then((value) {
          if (value != {} && value.isNotEmpty) {
            int hours = value['routes'].first['duration'] ~/ 3600;
            int minutes =
                ((value['routes'].first['duration'] % 3600) / 60).round();
            duration.value = '$hours hours $minutes minutes'.trim();
            if (Constant.distanceType == "Km") {
              distance.value =
                  (value['routes'].first['distance'] / 1000).toString();
            } else {
              distance.value =
                  (value['routes'].first['distance'] / 1609.34).toString();
            }
          }
          update();
        });
      }
      ShowToastDialog.closeLoader();
    } else {
      if (sourceLocationLAtLng.value.latitude != null &&
          destinationLocationLAtLng.value.latitude != null) {
        ShowToastDialog.showLoader("Please wait");
        await Constant.getDurationDistance(
                LatLng(sourceLocationLAtLng.value.latitude!,
                    sourceLocationLAtLng.value.longitude!),
                LatLng(destinationLocationLAtLng.value.latitude!,
                    destinationLocationLAtLng.value.longitude!))
            .then((value) {
          if (value != null) {
            duration.value =
                value.rows!.first.elements!.first.duration!.text.toString();
            print("duration :: 00 :: ${duration.value}");
            if (Constant.distanceType == "Km") {
              distance.value =
                  (value.rows!.first.elements!.first.distance!.value!.toInt() /
                          1000)
                      .toString();
            } else {
              distance.value =
                  (value.rows!.first.elements!.first.distance!.value!.toInt() /
                          1609.34)
                      .toString();
            }
          }
          update();
        });
        ShowToastDialog.closeLoader();
      }
    }
  }

  calculateAmount() async {
    // Check if selectedType is valid before accessing properties
    if (selectedType.value.id == null || selectedType.value.id!.isEmpty) {
      debugPrint(
          '⚠️ [HomeController] calculateAmount: No service selected, skipping calculation');
      return;
    }

    acCharge.value = selectedType.value.acCharge.toString();
    nonAcCharge.value = selectedType.value.nonAcCharge.toString();
    basicFare.value = selectedType.value.basicFare.toString();
    basicFareCharge.value = selectedType.value.basicFareCharge.toString();
    isAcNonAc.value = selectedType.value.isAcNonAc ?? false;
    String formatTime(String? time) {
      if (time == null || !time.contains(":")) {
        return "00:00";
      }
      List<String> parts = time.split(':');
      if (parts.length != 2) return "00:00";
      return "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
    }

    startNightTime = formatTime(selectedType.value.startNightTime);
    endNightTime = formatTime(selectedType.value.endNightTime);

    List<String> startParts = startNightTime!.split(':');
    List<String> endParts = endNightTime!.split(':');

    startNightTimeString = DateTime(currentDate.year, currentDate.month,
        currentDate.day, int.parse(startParts[0]), int.parse(startParts[1]));
    endNightTimeString = DateTime(currentDate.year, currentDate.month,
        currentDate.day, int.parse(endParts[0]), int.parse(endParts[1]));

    nightCharge.value = selectedType.value.nightCharge.toString();
    if (sourceLocationLAtLng.value.latitude != null &&
        destinationLocationLAtLng.value.latitude != null) {
      double durationValueInMinutes = convertToMinutes(duration.toString());

      // Safely parse distance and fare values to avoid FormatException
      double distanceValue = double.tryParse(distance.value) ?? 0.0;
      double basicFareValue = double.tryParse(basicFare.value) ?? 0.0;
      double basicFareChargeValue =
          double.tryParse(basicFareCharge.value.toString()) ?? 0.0;
      double perMinuteCharge =
          double.tryParse(selectedType.value.perMinuteCharge.toString()) ?? 0.0;

      if (distanceValue <= basicFareValue) {
        double durationInMinutes =
            double.tryParse(durationValueInMinutes.toString()) ?? 0.0;
        double total =
            basicFareChargeValue + (durationInMinutes * perMinuteCharge);
        amount.value =
            total.toStringAsFixed(Constant.currencyModel!.decimalDigits!);

        totalNightFare.value = total;
        if (currentTime.isAfter(startNightTimeString) &&
            currentTime.isBefore(endNightTimeString)) {
          double nightChargeValue =
              double.tryParse(nightCharge.value.toString()) ?? 1.0;
          amount.value =
              (totalNightFare.value * nightChargeValue).toStringAsFixed(2);
        }
      } else {
        double extraDist = distanceValue - basicFareValue;
        extraDistance.value = extraDist;
        double nonAcChargeValue =
            double.tryParse(nonAcCharge.value.toString()) ?? 0.0;
        double acChargeValue =
            double.tryParse(acCharge.value.toString()) ?? 0.0;
        double perKmCharge = isAcNonAc.value == true
            ? isAcSelected.value == false
                ? nonAcChargeValue
                : acChargeValue
            : double.tryParse(selectedType.value.kmCharge.toString()) ?? 0.0;
        double durationInMinutes =
            double.tryParse(durationValueInMinutes.toString()) ?? 0.0;
        totalAmount.value = (perKmCharge * extraDist) +
            (durationInMinutes * perMinuteCharge) +
            basicFareChargeValue;

        totalNightFare.value = totalAmount.value;
        amount.value = totalNightFare.value.toStringAsFixed(2);

        if (currentTime.isAfter(startNightTimeString) &&
            currentTime.isBefore(endNightTimeString)) {
          amount.value = (totalNightFare.value *
                  double.parse(nightCharge.value.toString()))
              .toStringAsFixed(2);
        }
      }
      offerYourRateController.value.text = amount.value;
    }
    update();
  }

  Rx<PaymentModel> paymentModel = PaymentModel().obs;

  RxString selectedPaymentMethod = "".obs;

  RxList airPortList = <AriPortModel>[].obs;

  getPaymentData() async {
    try {
      // Load payment methods from API
      final response =
          await ApiService.instance.get('/payment-methods', requireAuth: false);
      if (response.success && response.data != null) {
        paymentModel.value =
            PaymentModel.fromJson(response.data as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('❌ [HomeController] Error loading payment data: $e');
    }

    try {
      // Load zones from API
      final zones = await _api.getZones();
      zoneList.value = zones;
    } catch (e) {
      debugPrint('❌ [HomeController] Error loading zones: $e');
    }
  }

  RxList<ContactModel> contactList = <ContactModel>[].obs;
  Rx<ContactModel> selectedTakingRide =
      ContactModel(fullName: "Myself", contactNumber: "").obs;
  Rx<AriPortModel> selectedAirPort = AriPortModel().obs;

  setContact() {
    print(jsonEncode(contactList));
    Preferences.setString(
        Preferences.contactList,
        json.encode(contactList
            .map<Map<String, dynamic>>((music) => music.toJson())
            .toList()));
    getContact();
  }

  getContact() {
    String contactListJson = Preferences.getString(Preferences.contactList);

    if (contactListJson.isNotEmpty) {
      print("---->");
      contactList.clear();
      contactList.value = (json.decode(contactListJson) as List<dynamic>)
          .map<ContactModel>((item) => ContactModel.fromJson(item))
          .toList();
    }
  }

  /// Load upcoming scheduled rides
  Future<void> loadUpcomingScheduledRides() async {
    try {
      final apiService = ApiService.instance;
      final response = await apiService.get<List<dynamic>>(
        '/mobile/rides/scheduled',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data
                .map((item) =>
                    ScheduledRideModel.fromJson(item as Map<String, dynamic>))
                .toList();
          }
          return <ScheduledRideModel>[];
        },
      );

      if (response.success && response.data != null) {
        // Filter for upcoming rides only
        upcomingRides.value = (response.data! as List)
            .map((item) =>
                ScheduledRideModel.fromJson(item as Map<String, dynamic>))
            .where((ride) => ride.isUpcoming)
            .take(5)
            .toList();
      } else {
        upcomingRides.value = [];
      }
    } catch (e) {
      upcomingRides.value = [];
    }
  }

  /// Load recent destinations from API
  Future<void> loadRecentDestinations() async {
    try {
      debugPrint(
          '📡 [HomeController] Calling API: /mobile/orders/recent-destinations');
      // Check if token exists before making request
      final apiService = ApiService.instance;
      final token = await apiService.getToken();
      if (token == null) {
        debugPrint(
            '⚠️ [HomeController] No JWT token found - user may need to login again');
        debugPrint('⚠️ [HomeController] Falling back to local storage');
        await loadRecentDestinationsFromLocal();
        return;
      }
      debugPrint(
          '✅ [HomeController] JWT token found (length: ${token.length})');

      // Try API first
      final response = await apiService.get<List<dynamic>>(
        '/mobile/orders/recent-destinations',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((item) => item as Map<String, dynamic>).toList();
          }
          return <Map<String, dynamic>>[];
        },
      );

      debugPrint(
          '📡 [HomeController] API Response - Success: ${response.success}, Data: ${response.data?.length ?? 0} items');
      if (response.success && response.data != null) {
        recentDestinations.value = (response.data! as List)
            .map((item) => item as Map<String, dynamic>)
            .take(10)
            .toList();
        debugPrint(
            '✅ [HomeController] Recent destinations loaded from API: ${recentDestinations.value.length} items');
      } else {
        debugPrint(
            '⚠️ [HomeController] API failed or returned null, loading from local storage');
        // Fallback: Load from local storage (SharedPreferences)
        await loadRecentDestinationsFromLocal();
      }
    } catch (e, stackTrace) {
      debugPrint(
          '❌ [HomeController] Error loading recent destinations from API: $e');
      debugPrint('❌ [HomeController] Stack trace: $stackTrace');
      // Fallback to local storage
      await loadRecentDestinationsFromLocal();
    }
  }

  /// Load recent destinations from local storage
  Future<void> loadRecentDestinationsFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recentJson = prefs.getString('recent_destinations');
      if (recentJson != null) {
        final List<dynamic> recent = json.decode(recentJson);
        recentDestinations.value = recent
            .map((item) => item as Map<String, dynamic>)
            .take(10)
            .toList();
      }
    } catch (e) {
      recentDestinations.value = [];
    }
  }

  /// Save stops to order after creation (waypoint functionality)
  Future<void> saveStopsToOrder(String orderId) async {
    if (stops.isEmpty) {
      debugPrint('📍 [HomeController] No stops to save');
      return;
    }

    try {
      debugPrint(
          '📡 [HomeController] Saving ${stops.length} stops to order $orderId');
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

      if (response.success) {
        debugPrint('✅ [HomeController] Stops saved successfully to order');
      } else {
        debugPrint(
            '❌ [HomeController] Failed to save stops: ${response.message}');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [HomeController] Error saving stops to order: $e');
      debugPrint('❌ [HomeController] Stack trace: $stackTrace');
    }
  }

  /// Save destination to recent destinations
  Future<void> saveRecentDestination(
      String address, double latitude, double longitude) async {
    try {
      final destination = {
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().toIso8601String(),
      };

      // Add to list (remove duplicates)
      recentDestinations.removeWhere((item) =>
          (item['address'] == address) ||
          ((item['latitude'] - latitude).abs() < 0.0001 &&
              (item['longitude'] - longitude).abs() < 0.0001));

      recentDestinations.insert(0, destination);
      recentDestinations.value = recentDestinations.take(20).toList();

      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'recent_destinations', json.encode(recentDestinations.toList()));
    } catch (e) {
      // Silently fail
    }
  }
}
