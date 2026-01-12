import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'dart:math' as math;

/// Animated Ride Tracker Widget
/// 
/// Integrates animations into map tracking for smooth driver movement
/// Addresses Gap: Map Animations - Integration into tracking
class AnimatedRideTracker extends StatefulWidget {
  final LatLng initialDriverPosition;
  final LatLng pickupLocation;
  final LatLng? dropoffLocation;
  final Function(LatLng) onDriverPositionUpdate;
  final String rideStatus;

  const AnimatedRideTracker({
    Key? key,
    required this.initialDriverPosition,
    required this.pickupLocation,
    this.dropoffLocation,
    required this.onDriverPositionUpdate,
    required this.rideStatus,
  }) : super(key: key);

  @override
  State<AnimatedRideTracker> createState() => _AnimatedRideTrackerState();
}

class _AnimatedRideTrackerState extends State<AnimatedRideTracker>
    with SingleTickerProviderStateMixin {
  GoogleMapController? _mapController;
  late AnimationController _markerAnimationController;
  Animation<double>? _markerRotationAnimation;
  Animation<LatLng>? _markerPositionAnimation;

  LatLng _currentDriverPosition = const LatLng(0, 0);
  double _driverBearing = 0.0;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  Timer? _positionUpdateTimer;

  @override
  void initState() {
    super.initState();
    _currentDriverPosition = widget.initialDriverPosition;

    _markerAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _setupMarkers();
    _drawRoute();
    _startPositionUpdates();
  }

  @override
  void dispose() {
    _markerAnimationController.dispose();
    _positionUpdateTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(AnimatedRideTracker oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialDriverPosition != widget.initialDriverPosition) {
      _animateDriverMovement(
        oldWidget.initialDriverPosition,
        widget.initialDriverPosition,
      );
    }

    if (oldWidget.rideStatus != widget.rideStatus) {
      _setupMarkers();
      _drawRoute();
    }
  }

  /// Animate driver movement from old to new position
  void _animateDriverMovement(LatLng from, LatLng to) {
    _markerPositionAnimation = LatLngTween(
      begin: from,
      end: to,
    ).animate(CurvedAnimation(
      parent: _markerAnimationController,
      curve: Curves.easeInOut,
    ));

    // Calculate bearing for car rotation
    final bearing = _calculateBearing(from, to);
    _markerRotationAnimation = Tween<double>(
      begin: _driverBearing,
      end: bearing,
    ).animate(CurvedAnimation(
      parent: _markerAnimationController,
      curve: Curves.easeInOut,
    ));

    _markerAnimationController.addListener(() {
      if (_markerPositionAnimation != null) {
        setState(() {
          _currentDriverPosition = _markerPositionAnimation!.value;
          _driverBearing = _markerRotationAnimation!.value;
        });
        _setupMarkers();

        // Update map camera to follow driver
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(_currentDriverPosition),
        );
      }
    });

    _markerAnimationController.forward(from: 0.0);
  }

  /// Calculate bearing between two points
  double _calculateBearing(LatLng from, LatLng to) {
    final lat1 = from.latitude * math.pi / 180;
    final lat2 = to.latitude * math.pi / 180;
    final dLng = (to.longitude - from.longitude) * math.pi / 180;

    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    final bearing = math.atan2(y, x) * 180 / math.pi;
    return (bearing + 360) % 360;
  }

  /// Setup markers for driver, pickup, and dropoff
  void _setupMarkers() {
    _markers = {
      // Driver marker (animated car icon)
      Marker(
        markerId: const MarkerId('driver'),
        position: _currentDriverPosition,
        rotation: _driverBearing,
        anchor: const Offset(0.5, 0.5),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: 'Driver'),
      ),

      // Pickup location marker
      Marker(
        markerId: const MarkerId('pickup'),
        position: widget.pickupLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'Pickup Location'),
      ),

      // Dropoff location marker (if available)
      if (widget.dropoffLocation != null)
        Marker(
          markerId: const MarkerId('dropoff'),
          position: widget.dropoffLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'Drop-off Location'),
        ),
    };
  }

  /// Draw route polyline
  void _drawRoute() {
    List<LatLng> routePoints = [];

    if (widget.rideStatus == 'Driver Assigned' ||
        widget.rideStatus == 'Driver Arrived') {
      // Draw route from driver to pickup
      routePoints = [_currentDriverPosition, widget.pickupLocation];
    } else if (widget.rideStatus == 'Ride Started') {
      // Draw route from driver to dropoff
      if (widget.dropoffLocation != null) {
        routePoints = [_currentDriverPosition, widget.dropoffLocation!];
      }
    }

    _polylines = {
      Polyline(
        polylineId: const PolylineId('route'),
        points: routePoints,
        color: Colors.blue,
        width: 5,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    };
  }

  /// Start periodic position updates (simulate live tracking)
  void _startPositionUpdates() {
    _positionUpdateTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        // In production, this would fetch real driver position from API
        // For now, we'll simulate small movements
        _simulateDriverMovement();
      },
    );
  }

  /// Simulate driver movement (for demo purposes)
  void _simulateDriverMovement() {
    // Generate small random movement
    final random = math.Random();
    final newLat = _currentDriverPosition.latitude + (random.nextDouble() - 0.5) * 0.001;
    final newLng = _currentDriverPosition.longitude + (random.nextDouble() - 0.5) * 0.001;

    final newPosition = LatLng(newLat, newLng);

    // Animate to new position
    _animateDriverMovement(_currentDriverPosition, newPosition);

    // Notify parent
    widget.onDriverPositionUpdate(newPosition);
  }

  /// Update camera bounds to show all markers
  void _fitBoundsToMarkers() {
    if (_mapController == null) return;

    LatLngBounds bounds;
    List<LatLng> positions = [_currentDriverPosition, widget.pickupLocation];
    if (widget.dropoffLocation != null) {
      positions.add(widget.dropoffLocation!);
    }

    // Calculate bounds
    double? minLat, maxLat, minLng, maxLng;
    for (var pos in positions) {
      minLat = minLat == null ? pos.latitude : math.min(minLat, pos.latitude);
      maxLat = maxLat == null ? pos.latitude : math.max(maxLat, pos.latitude);
      minLng = minLng == null ? pos.longitude : math.min(minLng, pos.longitude);
      maxLng = maxLng == null ? pos.longitude : math.max(maxLng, pos.longitude);
    }

    bounds = LatLngBounds(
      southwest: LatLng(minLat!, minLng!),
      northeast: LatLng(maxLat!, maxLng!),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _currentDriverPosition,
        zoom: 15,
      ),
      markers: _markers,
      polylines: _polylines,
      onMapCreated: (controller) {
        _mapController = controller;
        Future.delayed(const Duration(milliseconds: 500), () {
          _fitBoundsToMarkers();
        });
      },
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
    );
  }
}

/// LatLng Tween for smooth animation between coordinates
class LatLngTween extends Tween<LatLng> {
  LatLngTween({required LatLng begin, required LatLng end})
      : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) {
    final lat = begin!.latitude + (end!.latitude - begin!.latitude) * t;
    final lng = begin!.longitude + (end!.longitude - begin!.longitude) * t;
    return LatLng(lat, lng);
  }
}



