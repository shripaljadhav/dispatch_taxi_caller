import 'dart:async';
import 'dart:math';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/intercity_order_model.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/websocket_service.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/single_intercity_order_polling_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LiveTrackingController extends GetxController {
  // API Repository and WebSocket (replaces FireStore)
  final ApiRepository _api = ApiRepository();
  final WebSocketService _ws = WebSocketService();
  StreamSubscription? _wsOrderSubscription;
  StreamSubscription? _wsDriverLocationSubscription;
  StreamSubscription? _intercityOrderSubscription;
  StreamSubscription? _driverLocationSubscription;
  
  GoogleMapController? mapController;

  @override
  void onInit() {
    // Connect to WebSocket
    _ws.connect();
    addMarkerSetup();
    if (Constant.selectedMapType == 'osm') {
      ShowToastDialog.showLoader("Please wait");
      mapOsmController = MapController(initPosition: GeoPoint(latitude: 20.9153, longitude: -100.7439), useExternalTracking: false); //OSM
    } else {
      getArgument();
    }

    super.onInit();
  }

  /// Poll order updates from API (every 3 seconds) + WebSocket for real-time
  void _pollOrderUpdates(String orderId) {
    _orderPollingTimer?.cancel();
    
    // Subscribe to WebSocket for real-time updates
    _wsOrderSubscription?.cancel();
    _wsOrderSubscription = _ws.subscribe('order_status_$orderId').listen((message) {
      if (message['type'] == 'order_status_update' && message['order'] != null) {
        try {
          final order = OrderModel.fromJson(message['order'] as Map<String, dynamic>);
          orderModel.value = order;
          
          if (order.status == Constant.rideComplete) {
            _orderPollingTimer?.cancel();
            _wsOrderSubscription?.cancel();
            Get.back();
          }
        } catch (e) {
          debugPrint('⚠️ [LiveTrackingController] Error parsing WebSocket order: $e');
        }
      }
    });
    
    // Fallback: Poll API every 3 seconds
    _orderPollingTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      try {
        final order = await _api.getOrderById(orderId);
        if (order != null) {
          orderModel.value = order;
          
          if (order.status == Constant.rideComplete) {
            _orderPollingTimer?.cancel();
            _wsOrderSubscription?.cancel();
            Get.back();
          }
        }
      } catch (e) {
        debugPrint('⚠️ [LiveTrackingController] Error polling order: $e');
      }
    });
  }
  
  /// Update polyline based on current order and driver status
  void _updatePolyline() {
    if (orderModel.value.id == null || driverUserModel.value.location == null) return;
    
    if (Constant.selectedMapType != 'osm') {
      if (orderModel.value.status == Constant.rideInProgress || 
          orderModel.value.status == Constant.rideStarted ||
          orderModel.value.status == 'Ride Started') {
        getPolyline(
            sourceLatitude: driverUserModel.value.location!.latitude,
            sourceLongitude: driverUserModel.value.location!.longitude,
            destinationLatitude: orderModel.value.destinationLocationLAtLng?.latitude ?? 0.0,
            destinationLongitude: orderModel.value.destinationLocationLAtLng?.longitude ?? 0.0);
      } else {
        getPolyline(
            sourceLatitude: driverUserModel.value.location!.latitude,
            sourceLongitude: driverUserModel.value.location!.longitude,
            destinationLatitude: orderModel.value.sourceLocationLAtLng?.latitude ?? 0.0,
            destinationLongitude: orderModel.value.sourceLocationLAtLng?.longitude ?? 0.0);
      }
    } else {
      if (orderModel.value.status == Constant.rideInProgress || 
          orderModel.value.status == Constant.rideStarted ||
          orderModel.value.status == 'Ride Started') {
        getOSMPolyline(
          GeoPoint(latitude: driverUserModel.value.location!.latitude!, longitude: driverUserModel.value.location!.longitude!),
          GeoPoint(latitude: orderModel.value.destinationLocationLAtLng?.latitude ?? 0.0, longitude: orderModel.value.destinationLocationLAtLng?.longitude ?? 0.0),
        );
        setOsmMarker(
          departure: GeoPoint(latitude: orderModel.value.sourceLocationLAtLng?.latitude ?? 0.0, longitude: orderModel.value.sourceLocationLAtLng?.longitude ?? 0.0),
          destination:
              GeoPoint(latitude: orderModel.value.destinationLocationLAtLng?.latitude ?? 0.0, longitude: orderModel.value.destinationLocationLAtLng?.longitude ?? 0.0),
        );
      } else {
        getOSMPolyline(
          GeoPoint(latitude: driverUserModel.value.location!.latitude!, longitude: driverUserModel.value.location!.longitude!),
          GeoPoint(latitude: orderModel.value.sourceLocationLAtLng?.latitude ?? 0.0, longitude: orderModel.value.sourceLocationLAtLng?.longitude ?? 0.0),
        );
        setOsmMarker(
          departure: GeoPoint(latitude: orderModel.value.sourceLocationLAtLng?.latitude ?? 0.0, longitude: orderModel.value.sourceLocationLAtLng?.longitude ?? 0.0),
          destination: GeoPoint(latitude: orderModel.value.destinationLocationLAtLng?.latitude ?? 0.0, longitude: orderModel.value.destinationLocationLAtLng?.longitude ?? 0.0),
        );
      }
    }
  }
  
  /// Update polyline for intercity orders
  void _updateIntercityPolyline() {
    if (intercityOrderModel.value.id == null || driverUserModel.value.location == null) return;
    
    if (Constant.selectedMapType != 'osm') {
      if (intercityOrderModel.value.status == Constant.rideInProgress) {
        getPolyline(
            sourceLatitude: driverUserModel.value.location!.latitude,
            sourceLongitude: driverUserModel.value.location!.longitude,
            destinationLatitude: intercityOrderModel.value.destinationLocationLAtLng?.latitude ?? 0.0,
            destinationLongitude: intercityOrderModel.value.destinationLocationLAtLng?.longitude ?? 0.0);
      } else {
        getPolyline(
            sourceLatitude: driverUserModel.value.location!.latitude,
            sourceLongitude: driverUserModel.value.location!.longitude,
            destinationLatitude: intercityOrderModel.value.sourceLocationLAtLng?.latitude ?? 0.0,
            destinationLongitude: intercityOrderModel.value.sourceLocationLAtLng?.longitude ?? 0.0);
      }
    } else {
      if (intercityOrderModel.value.status == Constant.rideInProgress) {
        getOSMPolyline(
          GeoPoint(latitude: driverUserModel.value.location!.latitude!, longitude: driverUserModel.value.location!.longitude!),
          GeoPoint(latitude: intercityOrderModel.value.destinationLocationLAtLng?.latitude ?? 0.0, longitude: intercityOrderModel.value.destinationLocationLAtLng?.longitude ?? 0.0),
        );
        setOsmMarker(
          departure: GeoPoint(latitude: intercityOrderModel.value.sourceLocationLAtLng?.latitude ?? 0.0, longitude: intercityOrderModel.value.sourceLocationLAtLng?.longitude ?? 0.0),
          destination:
              GeoPoint(latitude: intercityOrderModel.value.destinationLocationLAtLng?.latitude ?? 0.0, longitude: intercityOrderModel.value.destinationLocationLAtLng?.longitude ?? 0.0),
        );
      } else {
        getOSMPolyline(
          GeoPoint(latitude: driverUserModel.value.location!.latitude!, longitude: driverUserModel.value.location!.longitude!),
          GeoPoint(latitude: intercityOrderModel.value.sourceLocationLAtLng?.latitude ?? 0.0, longitude: intercityOrderModel.value.sourceLocationLAtLng?.longitude ?? 0.0),
        );
        setOsmMarker(
          departure: GeoPoint(latitude: intercityOrderModel.value.sourceLocationLAtLng?.latitude ?? 0.0, longitude: intercityOrderModel.value.sourceLocationLAtLng?.longitude ?? 0.0),
          destination:
              GeoPoint(latitude: intercityOrderModel.value.destinationLocationLAtLng?.latitude ?? 0.0, longitude: intercityOrderModel.value.destinationLocationLAtLng?.longitude ?? 0.0),
        );
      }
    }
  }

  @override
  void onClose() {
    _orderPollingTimer?.cancel();
    _driverLocationPollingTimer?.cancel();
    _wsOrderSubscription?.cancel();
    _wsDriverLocationSubscription?.cancel();
    _intercityOrderSubscription?.cancel();
    _ws.disconnect();
    ShowToastDialog.closeLoader();
    super.onClose();
  }

  Rx<DriverUserModel> driverUserModel = DriverUserModel().obs;
  Rx<OrderModel> orderModel = OrderModel().obs;
  Rx<InterCityOrderModel> intercityOrderModel = InterCityOrderModel().obs;

  RxBool isLoading = true.obs;
  RxString type = "".obs;
  RxString eta = "".obs; // Estimated time of arrival
  Timer? _orderPollingTimer;
  Timer? _driverLocationPollingTimer; // Timer for polling driver location (separate from WebSocket subscription)
  final ApiService _apiService = ApiService.instance;

  getArgument() async {
    print("=====argumentData====");
    dynamic argumentData = Get.arguments;
    print("=====argumentData====${argumentData}");
    if (argumentData != null) {
      type.value = argumentData['type'];

      if (type.value == "orderModel") {
        OrderModel argumentOrderModel = argumentData['orderModel'];
        orderModel.value = argumentOrderModel;

        // Use API polling + WebSocket for order updates
        _pollOrderUpdates(argumentOrderModel.id!);
        
        // WebSocket for driver location (real-time updates)
        _wsDriverLocationSubscription?.cancel();
        _wsDriverLocationSubscription = _ws.subscribe('driver_location_${argumentOrderModel.driverId}').listen((message) {
          if (message['type'] == 'driver_location_update') {
            try {
              // Update driver location from WebSocket
              final latitude = message['latitude'] as double?;
              final longitude = message['longitude'] as double?;
              final rotation = (message['rotation'] as num?)?.toDouble() ?? 
                              (message['bearing'] as num?)?.toDouble() ?? 
                              driverUserModel.value.rotation ?? 0.0;
              
              if (latitude != null && longitude != null) {
                // Calculate bearing if rotation not provided
                double? calculatedBearing;
                if (driverUserModel.value.location?.latitude != null && 
                    driverUserModel.value.location?.longitude != null) {
                  calculatedBearing = _calculateBearing(
                    driverUserModel.value.location!.latitude!,
                    driverUserModel.value.location!.longitude!,
                    latitude,
                    longitude,
                  );
                }
                
                // Update driver location and rotation
                driverUserModel.value.location?.latitude = latitude;
                driverUserModel.value.location?.longitude = longitude;
                driverUserModel.value.rotation = rotation != 0.0 ? rotation : (calculatedBearing ?? 0.0);
                
                // Update marker with smooth animation
                _updateDriverMarker(
                  latitude: latitude,
                  longitude: longitude,
                  rotation: driverUserModel.value.rotation ?? 0.0,
                );
                
                driverUserModel.refresh();
                _updatePolyline();
                
                debugPrint('🚗 [LiveTrackingController] Driver location updated: ($latitude, $longitude) rotation: ${driverUserModel.value.rotation}');
              }
            } catch (e) {
              debugPrint('⚠️ [LiveTrackingController] Error parsing driver location: $e');
            }
          }
        });
        
        // Fallback: Poll driver location every 5 seconds
        _driverLocationPollingTimer?.cancel();
        _driverLocationPollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
          if (argumentOrderModel.driverId != null) {
            try {
              final driver = await _api.getDriver(argumentOrderModel.driverId!);
              if (driver != null) {
                // Calculate bearing if driver moved
                double? calculatedBearing;
                if (driverUserModel.value.location?.latitude != null && 
                    driverUserModel.value.location?.longitude != null &&
                    driver.location?.latitude != null &&
                    driver.location?.longitude != null) {
                  calculatedBearing = _calculateBearing(
                    driverUserModel.value.location!.latitude!,
                    driverUserModel.value.location!.longitude!,
                    driver.location!.latitude!,
                    driver.location!.longitude!,
                  );
                }
                
                driverUserModel.value = driver;
                if (calculatedBearing != null && driver.rotation == null) {
                  driverUserModel.value.rotation = calculatedBearing;
                }
                
                // Update marker
                if (driver.location != null) {
                  _updateDriverMarker(
                    latitude: driver.location!.latitude!,
                    longitude: driver.location!.longitude!,
                    rotation: driverUserModel.value.rotation ?? 0.0,
                  );
                }
                
                _updatePolyline();
              }
            } catch (e) {
              debugPrint('⚠️ [LiveTrackingController] Error polling driver: $e');
            }
          }
        });
      } else {
        InterCityOrderModel argumentOrderModel = argumentData['interCityOrderModel'];
        intercityOrderModel.value = argumentOrderModel;
        
        // Use API polling for intercity order updates
        _intercityOrderSubscription = SingleIntercityOrderPollingService.instance
            .startPolling(orderId: argumentOrderModel.id!)
            .listen((orderModelStream) {
          if (orderModelStream != null) {
            intercityOrderModel.value = orderModelStream;
            
            // Use WebSocket/API for driver location updates
            if (orderModelStream.driverId != null && orderModelStream.driverId!.isNotEmpty) {
              // Use WebSocket for driver location updates
              _wsDriverLocationSubscription?.cancel();
              _wsDriverLocationSubscription = _ws.subscribe('driver_location_${orderModelStream.driverId}').listen((message) {
                if (message['type'] == 'driver_location_update') {
                  try {
                    final latitude = message['latitude'] as double?;
                    final longitude = message['longitude'] as double?;
                    final rotation = (message['rotation'] as num?)?.toDouble() ?? 
                                    (message['bearing'] as num?)?.toDouble() ?? 
                                    driverUserModel.value.rotation ?? 0.0;
                    
                    if (latitude != null && longitude != null) {
                      // Calculate bearing if rotation not provided
                      double? calculatedBearing;
                      if (driverUserModel.value.location?.latitude != null && 
                          driverUserModel.value.location?.longitude != null) {
                        calculatedBearing = _calculateBearing(
                          driverUserModel.value.location!.latitude!,
                          driverUserModel.value.location!.longitude!,
                          latitude,
                          longitude,
                        );
                      }
                      
                      driverUserModel.value.location?.latitude = latitude;
                      driverUserModel.value.location?.longitude = longitude;
                      driverUserModel.value.rotation = rotation != 0.0 ? rotation : (calculatedBearing ?? 0.0);
                      
                      // Update marker with smooth animation
                      _updateDriverMarker(
                        latitude: latitude,
                        longitude: longitude,
                        rotation: driverUserModel.value.rotation ?? 0.0,
                      );
                      
                      driverUserModel.refresh();
                      _updateIntercityPolyline();
                      
                      debugPrint('🚗 [LiveTrackingController] Intercity driver location updated: ($latitude, $longitude)');
                    }
                  } catch (e) {
                    debugPrint('⚠️ [LiveTrackingController] Error parsing driver location: $e');
                  }
                }
              });
            }

            if (intercityOrderModel.value.status == Constant.rideComplete) {
              Get.back();
            }
          }
        });
      }
    }
    isLoading.value = false;
    update();
  }

  BitmapDescriptor? departureIcon;
  BitmapDescriptor? destinationIcon;
  BitmapDescriptor? driverIcon;

  void getPolyline({required double? sourceLatitude, required double? sourceLongitude, required double? destinationLatitude, required double? destinationLongitude}) async {
    if (sourceLatitude != null && sourceLongitude != null && destinationLatitude != null && destinationLongitude != null) {
      List<LatLng> polylineCoordinates = [];
      PolylineRequest polylineRequest = PolylineRequest(
        origin: PointLatLng(sourceLatitude, sourceLongitude),
        destination: PointLatLng(destinationLatitude, destinationLongitude),
        mode: TravelMode.driving,
      );

      PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        request: polylineRequest,
        googleApiKey: Constant.mapAPIKey,
      );
      if (result.points.isNotEmpty) {
        for (var point in result.points) {
          polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        }
      } else {
        print(result.errorMessage.toString());
      }

      if (type.value == "orderModel") {
        addMarker(
            latitude: orderModel.value.sourceLocationLAtLng!.latitude,
            longitude: orderModel.value.sourceLocationLAtLng!.longitude,
            id: "Departure",
            descriptor: departureIcon!,
            rotation: 0.0);
        addMarker(
            latitude: orderModel.value.destinationLocationLAtLng!.latitude,
            longitude: orderModel.value.destinationLocationLAtLng!.longitude,
            id: "Destination",
            descriptor: destinationIcon!,
            rotation: 0.0);
        // Use _updateDriverMarker for smooth animation
        if (driverUserModel.value.location != null) {
          _updateDriverMarker(
            latitude: driverUserModel.value.location!.latitude!,
            longitude: driverUserModel.value.location!.longitude!,
            rotation: driverUserModel.value.rotation ?? 0.0,
          );
        }

        _addPolyLine(polylineCoordinates);
      } else {
        addMarker(
            latitude: intercityOrderModel.value.sourceLocationLAtLng!.latitude,
            longitude: intercityOrderModel.value.sourceLocationLAtLng!.longitude,
            id: "Departure",
            descriptor: departureIcon!,
            rotation: 0.0);
        addMarker(
            latitude: intercityOrderModel.value.destinationLocationLAtLng!.latitude,
            longitude: intercityOrderModel.value.destinationLocationLAtLng!.longitude,
            id: "Destination",
            descriptor: destinationIcon!,
            rotation: 0.0);
        // Use _updateDriverMarker for smooth animation
        if (driverUserModel.value.location != null) {
          _updateDriverMarker(
            latitude: driverUserModel.value.location!.latitude!,
            longitude: driverUserModel.value.location!.longitude!,
            rotation: driverUserModel.value.rotation ?? 0.0,
          );
        }

        _addPolyLine(polylineCoordinates);
      }
    }
  }

  RxMap<MarkerId, Marker> markers = <MarkerId, Marker>{}.obs;

  addMarker({required double? latitude, required double? longitude, required String id, required BitmapDescriptor descriptor, required double? rotation}) {
    MarkerId markerId = MarkerId(id);
    Marker marker = Marker(
      markerId: markerId, 
      icon: descriptor, 
      position: LatLng(latitude ?? 0.0, longitude ?? 0.0), 
      rotation: rotation ?? 0.0,
      anchor: const Offset(0.5, 0.5), // Center the icon
      flat: true, // Make marker flat (rotate with map)
      consumeTapEvents: true,
    );
    markers[markerId] = marker;
    markers.refresh(); // Trigger reactive update
  }
  
  /// Update driver marker with smooth animation
  void _updateDriverMarker({
    required double latitude,
    required double longitude,
    required double rotation,
  }) {
    if (driverIcon == null) return;
    
    MarkerId markerId = const MarkerId('Driver');
    Marker marker = Marker(
      markerId: markerId,
      icon: driverIcon!,
      position: LatLng(latitude, longitude),
      rotation: rotation,
      anchor: const Offset(0.5, 0.5), // Center the icon
      flat: true, // Make marker flat (rotate with map)
      consumeTapEvents: true,
      infoWindow: InfoWindow(
        title: driverUserModel.value.fullName ?? 'Driver',
        snippet: 'Tap for details',
      ),
    );
    
    markers[markerId] = marker;
    markers.refresh(); // Trigger reactive update for smooth animation
    
    // Optionally: Animate camera to follow driver (uncomment if needed)
    // _animateCameraToDriver(latitude, longitude);
  }
  
  /// Calculate bearing between two points
  double _calculateBearing(double lat1, double lon1, double lat2, double lon2) {
    final dLon = (lon2 - lon1) * (pi / 180);
    final lat1Rad = lat1 * (pi / 180);
    final lat2Rad = lat2 * (pi / 180);
    
    final y = sin(dLon) * cos(lat2Rad);
    final x = cos(lat1Rad) * sin(lat2Rad) - sin(lat1Rad) * cos(lat2Rad) * cos(dLon);
    
    final bearing = atan2(y, x);
    return (bearing * (180 / pi) + 360) % 360;
  }
  
  /// Animate camera to follow driver (optional)
  void _animateCameraToDriver(double latitude, double longitude) {
    if (mapController == null) return;
    
    mapController!.animateCamera(
      CameraUpdate.newLatLng(
        LatLng(latitude, longitude),
      ),
    );
  }

  addMarkerSetup() async {
    if (Constant.selectedMapType != 'osm') {
      final Uint8List departure = await Constant().getBytesFromAsset('assets/images/pickup.png', 100);
      final Uint8List destination = await Constant().getBytesFromAsset('assets/images/dropoff.png', 100);
      final Uint8List driver = await Constant().getBytesFromAsset('assets/images/ic_cab.png', 50);
      departureIcon = BitmapDescriptor.fromBytes(departure);
      destinationIcon = BitmapDescriptor.fromBytes(destination);
      driverIcon = BitmapDescriptor.fromBytes(driver);
    } else {
      departureOsmIcon = Image.asset("assets/images/pickup.png", width: 30, height: 30); //OSM
      destinationOsmIcon = Image.asset("assets/images/dropoff.png", width: 30, height: 30); //OSM
      driverOsmIcon = Image.asset("assets/images/ic_cab.png", width: 30, height: 30); //OSM
    }
  }

  RxMap<PolylineId, Polyline> polyLines = <PolylineId, Polyline>{}.obs;
  PolylinePoints polylinePoints = PolylinePoints();

  _addPolyLine(List<LatLng> polylineCoordinates) {
    PolylineId id = const PolylineId("poly");
    Polyline polyline = Polyline(
      polylineId: id,
      points: polylineCoordinates,
      consumeTapEvents: true,
      startCap: Cap.roundCap,
      width: 6,
    );
    polyLines[id] = polyline;
    updateCameraLocation(polylineCoordinates.first, polylineCoordinates.last, mapController);
  }

  Future<void> updateCameraLocation(
    LatLng source,
    LatLng destination,
    GoogleMapController? mapController,
  ) async {
    if (mapController == null) return;

    LatLngBounds bounds;

    if (source.latitude > destination.latitude && source.longitude > destination.longitude) {
      bounds = LatLngBounds(southwest: destination, northeast: source);
    } else if (source.longitude > destination.longitude) {
      bounds = LatLngBounds(southwest: LatLng(source.latitude, destination.longitude), northeast: LatLng(destination.latitude, source.longitude));
    } else if (source.latitude > destination.latitude) {
      bounds = LatLngBounds(southwest: LatLng(destination.latitude, source.longitude), northeast: LatLng(source.latitude, destination.longitude));
    } else {
      bounds = LatLngBounds(southwest: source, northeast: destination);
    }

    CameraUpdate cameraUpdate = CameraUpdate.newLatLngBounds(bounds, 10);

    return checkCameraLocation(cameraUpdate, mapController);
  }

  Future<void> checkCameraLocation(CameraUpdate cameraUpdate, GoogleMapController mapController) async {
    mapController.animateCamera(cameraUpdate);
    LatLngBounds l1 = await mapController.getVisibleRegion();
    LatLngBounds l2 = await mapController.getVisibleRegion();

    if (l1.southwest.latitude == -90 || l2.southwest.latitude == -90) {
      return checkCameraLocation(cameraUpdate, mapController);
    }
  }

  //OSM
  late MapController mapOsmController;
  Rx<RoadInfo> roadInfo = RoadInfo().obs;
  Map<String, GeoPoint> osmMarkers = <String, GeoPoint>{};
  Image? departureOsmIcon; //OSM
  Image? destinationOsmIcon; //OSM
  Image? driverOsmIcon;

  void getOSMPolyline(
    GeoPoint location,
    GeoPoint destinationlocation,
  ) async {
    try {
      // GeoPoint destinationLocation;
      // if (type.value == "orderModel") {
      //   if (orderModel.value.status == Constant.rideInProgress) {
      //     destinationLocation =
      //         GeoPoint(latitude: orderModel.value.destinationLocationLAtLng!.latitude ?? 0, longitude: orderModel.value.destinationLocationLAtLng!.longitude ?? 0);
      //   } else {
      //     destinationLocation = GeoPoint(latitude: orderModel.value.sourceLocationLAtLng!.latitude ?? 0, longitude: orderModel.value.sourceLocationLAtLng!.longitude ?? 0);
      //   }
      // } else {
      //   if (type.value == "orderModel") {
      //     destinationLocation =
      //         GeoPoint(latitude: intercityOrderModel.value.destinationLocationLAtLng!.latitude ?? 0, longitude: intercityOrderModel.value.destinationLocationLAtLng!.latitude ?? 0);
      //   } else {
      //     destinationLocation =
      //         GeoPoint(latitude: intercityOrderModel.value.sourceLocationLAtLng!.latitude ?? 0, longitude: intercityOrderModel.value.sourceLocationLAtLng!.latitude ?? 0);
      //   }
      // }
      print("======${location.latitude}==${location.longitude}");
      print("======${destinationlocation.latitude}==${destinationlocation.longitude}");

      if (destinationlocation != null) {
        await mapOsmController.removeLastRoad();
        roadInfo.value = await mapOsmController.drawRoad(
          location,
          destinationlocation,
          roadType: RoadType.car,
          roadOption: const RoadOption(
            roadWidth: 15,
            roadColor: AppColors.primary, //themeChange ? AppColors.darkModePrimary :
            zoomInto: false,
          ),
        );
        mapOsmController.moveTo(
          GeoPoint(latitude: location.latitude, longitude: location.longitude),
          animate: true,
        );
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> updateOSMCameraLocation({required GeoPoint source, required GeoPoint destination}) async {
    BoundingBox bounds;

    if (source.latitude > destination.latitude && source.longitude > destination.longitude) {
      bounds = BoundingBox(
        north: source.latitude,
        south: destination.latitude,
        east: source.longitude,
        west: destination.longitude,
      );
    } else if (source.longitude > destination.longitude) {
      bounds = BoundingBox(
        north: destination.latitude,
        south: source.latitude,
        east: source.longitude,
        west: destination.longitude,
      );
    } else if (source.latitude > destination.latitude) {
      bounds = BoundingBox(
        north: source.latitude,
        south: destination.latitude,
        east: destination.longitude,
        west: source.longitude,
      );
    } else {
      bounds = BoundingBox(
        north: destination.latitude,
        south: source.latitude,
        east: destination.longitude,
        west: source.longitude,
      );
    }

    await mapOsmController.zoomToBoundingBox(bounds, paddinInPixel: 100);
  }

  setOsmMarker({required GeoPoint departure, required GeoPoint destination}) async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (osmMarkers.containsKey('Driver')) {
        await mapOsmController.removeMarker(osmMarkers['Driver']!);
      }

      await mapOsmController
          .addMarker(GeoPoint(latitude: driverUserModel.value.location!.latitude!, longitude: driverUserModel.value.location!.longitude!),
              markerIcon: MarkerIcon(iconWidget: driverOsmIcon),
              angle: pi / 3,
              iconAnchor: IconAnchor(
                anchor: Anchor.top,
              ))
          .then((v) {
        osmMarkers['Driver'] = GeoPoint(latitude: driverUserModel.value.location!.latitude!, longitude: driverUserModel.value.location!.longitude!);
      });

      if (osmMarkers.containsKey('Source')) {
        await mapOsmController.removeMarker(osmMarkers['Source']!);
      }
      await mapOsmController
          .addMarker(departure,
              markerIcon: MarkerIcon(iconWidget: departureOsmIcon),
              angle: pi / 3,
              iconAnchor: IconAnchor(
                anchor: Anchor.top,
              ))
          .then((v) {
        osmMarkers['Source'] = departure;
      });

      if (osmMarkers.containsKey('Destination')) {
        await mapOsmController.removeMarker(osmMarkers['Destination']!);
      }

      await mapOsmController
          .addMarker(destination,
              markerIcon: MarkerIcon(iconWidget: destinationOsmIcon),
              angle: pi / 3,
              iconAnchor: IconAnchor(
                anchor: Anchor.top,
              ))
          .then((v) {
        osmMarkers['Destination'] = destination;
      });
    });
    // getOSMPolyline();
  }
}
