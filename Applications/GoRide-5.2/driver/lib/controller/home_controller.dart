// import removed - not needed
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/controller/dash_board_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/order/location_lat_lng.dart';
import 'package:driver/model/order/positions.dart';
import 'package:driver/ui/home_screens/accepted_orders.dart';
import 'package:driver/ui/home_screens/active_order_screen.dart';
import 'package:driver/ui/home_screens/new_orders_screen.dart';
import 'package:driver/ui/order_screen/order_screen.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/websocket_service.dart';
import 'package:driver/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'dart:async';

class HomeController extends GetxController {
  // API Repository (replaces FireStoreUtils and GeoFlutterFire)
  final ApiRepository _api = ApiRepository();
  final WebSocketService _ws = WebSocketService();
  StreamSubscription? _wsSubscription;
  Timer? _locationUpdateTimer;
  
  RxInt selectedIndex = 0.obs;
  // Removed widgetOptions - now using TabBarView in HomeScreen
  DashBoardController dashboardController = Get.put(DashBoardController());

  void onItemTapped(int index) {
    selectedIndex.value = index;
  }

  @override
  void onInit() {
    super.onInit();
    // Set loading to false initially to prevent continuous loader
    isLoading.value = false;
    getDriver();
    getActiveRide();
  }

  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  RxBool isLoading = true.obs;

  getDriver() async {
    // Load driver profile from API
    final driver = await _api.getCurrentDriver();
    if (driver != null) {
      driverModel.value = driver;
    }
    
    // Subscribe to WebSocket for real-time profile updates
    _wsSubscription?.cancel();
    _wsSubscription = _ws.subscribe('driver_profile').listen((message) {
      if (message['type'] == 'profile_update') {
        // Reload driver profile
        _api.getCurrentDriver().then((driver) {
          if (driver != null) driverModel.value = driver;
        });
      }
    });
    
    updateCurrentLocation();
  }

  RxInt isActiveValue = 0.obs;
  Timer? _activeRidePollingTimer;
  StreamSubscription? _activeRideSubscription;

  getActiveRide() {
    // Use API polling instead of Firebase
    _fetchActiveRideCount();
    
    // Poll every 15 seconds for active ride count (reduced frequency to avoid timeouts)
    _activeRidePollingTimer?.cancel();
    _activeRidePollingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _fetchActiveRideCount();
    });
  }
  
  Future<void> _fetchActiveRideCount() async {
    try {
      final apiService = ApiService.instance;
      final driverId = await apiService.getUserId();
      
      if (driverId == null || driverId.isEmpty) {
        isActiveValue.value = 0;
        return;
      }
      
      final response = await apiService.get<List<dynamic>>(
        '/orders',
        queryParams: {
          'driver_id': driverId,
          'status': 'Driver Accepted,Driver Arrived,Ride Started,${Constant.rideInProgress},${Constant.rideActive}',
        },
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data;
          }
          return [];
        },
      );
      
      if (response.success && response.data != null) {
        isActiveValue.value = response.data!.length;
      } else {
        isActiveValue.value = 0;
      }
    } catch (e) {
      // Handle timeouts and network errors gracefully - don't log them
      if (e is ApiException) {
        final statusCode = e.statusCode;
        
        // For timeouts (408) and network errors (0), keep current value silently
        if (statusCode == 408 || statusCode == 0) {
          return; // Keep current value, silent retry - no logging
        }
        
        // Only log other errors (4xx, 5xx) that might indicate a real problem
        // But skip 408 and 0 which are expected network issues
        if (statusCode != 408 && statusCode != 0) {
          debugPrint('⚠️ [HomeController] Error fetching active ride count: $e');
        }
      } else {
        // For non-ApiException errors, log them
        debugPrint('⚠️ [HomeController] Unexpected error fetching active ride count: $e');
      }
      // Keep current value on any errors to avoid flickering
    }
  }
  
  Location location = Location();
  
  // Throttle API calls to avoid too many requests (update MySQL every 5 seconds max)
  DateTime? _lastApiUpdate;
  static const Duration _apiUpdateInterval = Duration(seconds: 5);
  Timer? _apiUpdateTimer;
  
  /// Update location via API (MySQL) with throttling and WebSocket broadcasting
  Future<void> _updateLocationToBoth(
    double latitude,
    double longitude,
    double? heading,
  ) async {
    // Check if driver is online
    if (driverModel.value.isOnline != true) {
      return;
    }
    
    // Update local model immediately
    driverModel.value.location = LocationLatLng(latitude: latitude, longitude: longitude);
    driverModel.value.rotation = heading ?? 0.0;
    
    // 2. Update MySQL via API (throttled to avoid too many requests)
    final now = DateTime.now();
    if (_lastApiUpdate == null || now.difference(_lastApiUpdate!) >= _apiUpdateInterval) {
      _lastApiUpdate = now;
      _updateLocationToAPI(latitude, longitude, heading);
    } else {
      // Schedule update if timer not already set
      if (_apiUpdateTimer == null || !_apiUpdateTimer!.isActive) {
        final remainingTime = _apiUpdateInterval - now.difference(_lastApiUpdate!);
        _apiUpdateTimer = Timer(remainingTime, () {
          _updateLocationToAPI(latitude, longitude, heading);
        });
      }
    }
  }
  
  /// Update location to MySQL via API (non-blocking, fire-and-forget)
  Future<void> _updateLocationToAPI(double latitude, double longitude, double? heading) async {
    try {
      final apiService = ApiService.instance;
      final body = <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        if (heading != null) 'rotation': heading,
      };
      
      // Fire-and-forget: Don't await, let it run in background
      apiService.put<Map<String, dynamic>>(
        '/mobile/driver/location',
        body: body,
        requireAuth: true,
      ).catchError((error) {
        // Silently handle errors - location updates shouldn't block the app
        debugPrint('⚠️ [HomeController] Failed to update location to API: $error');
        // Return a default response to satisfy catchError type requirement
        return ApiResponse<Map<String, dynamic>>(
          success: false,
          message: error.toString(),
          data: null,
        );
      });
    } catch (e) {
      debugPrint('⚠️ [HomeController] Error updating location to API: $e');
    }
  }

  updateCurrentLocation() async {
    PermissionStatus permissionStatus = await location.hasPermission();
    if (permissionStatus == PermissionStatus.granted) {
      try {
        await location.enableBackgroundMode(enable: true);
      } catch (e) {
        // Background permission denied – keep running without background mode
        debugPrint("Background location not enabled: $e");
      }
          // Battery optimization: Use balanced accuracy and increase interval when not actively navigating
          final isActive = driverModel.value.isOnline == true;
          location.changeSettings(
            accuracy: isActive ? LocationAccuracy.high : LocationAccuracy.balanced,
            distanceFilter: double.parse(Constant.driverLocationUpdate.toString()),
            interval: isActive ? 3000 : 10000, // 3s when active, 10s when idle
          );
      location.onLocationChanged.listen((locationData) {
        Constant.currentLocation = LocationLatLng(latitude: locationData.latitude, longitude: locationData.longitude);
        // Update to both Firebase (real-time) and MySQL (via API, throttled)
        _updateLocationToBoth(
          locationData.latitude ?? 0.0,
          locationData.longitude ?? 0.0,
          locationData.heading,
        );
      });
    } else {
      location.requestPermission().then((permissionStatus) {
        if (permissionStatus == PermissionStatus.granted) {
          try {
            location.enableBackgroundMode(enable: true);
          } catch (e) {
            debugPrint("Background location not enabled after request: $e");
          }
          // Battery optimization: Use balanced accuracy and increase interval when not actively navigating
          final isActive = driverModel.value.isOnline == true;
          location.changeSettings(
            accuracy: isActive ? LocationAccuracy.high : LocationAccuracy.balanced,
            distanceFilter: double.parse(Constant.driverLocationUpdate.toString()),
            interval: isActive ? 3000 : 10000, // 3s when active, 10s when idle
          );
          location.onLocationChanged.listen((locationData) async {
            Constant.currentLocation = LocationLatLng(latitude: locationData.latitude, longitude: locationData.longitude);
            // Update to both Firebase (real-time) and MySQL (via API, throttled)
            _updateLocationToBoth(
              locationData.latitude ?? 0.0,
              locationData.longitude ?? 0.0,
              locationData.heading,
            );
          });
        }
      });
    }
    isLoading.value = false;
    update();
  }
  
  @override
  void onClose() {
    _activeRidePollingTimer?.cancel();
    _activeRideSubscription?.cancel();
    _apiUpdateTimer?.cancel();
    _locationUpdateTimer?.cancel();
    _wsSubscription?.cancel();
    _ws.disconnect();
    super.onClose();
  }

}
