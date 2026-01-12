import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'dart:math' as math;

/// Animated Ride Tracker Widget for Driver App
/// 
/// Shows animated route from driver to pickup/dropoff with smooth transitions
class DriverAnimatedRideTracker extends StatefulWidget {
  final LatLng currentPosition;
  final LatLng destinationLocation;
  final String destinationLabel;
  final Function(LatLng) onPositionUpdate;

  const DriverAnimatedRideTracker({
    Key? key,
    required this.currentPosition,
    required this.destinationLocation,
    required this.destinationLabel,
    required this.onPositionUpdate,
  }) : super(key: key);

  @override
  State<DriverAnimatedRideTracker> createState() =>
      _DriverAnimatedRideTrackerState();
}

class _DriverAnimatedRideTrackerState extends State<DriverAnimatedRideTracker>
    with SingleTickerProviderStateMixin {
  GoogleMapController? _mapController;
  late AnimationController _pulseController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  Set<Circle> _circles = {};

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _setupMarkers();
    _drawRoute();
    _setupPulseAnimation();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DriverAnimatedRideTracker oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentPosition != widget.currentPosition ||
        oldWidget.destinationLocation != widget.destinationLocation) {
      _setupMarkers();
      _drawRoute();
      _setupPulseAnimation();
      _updateCamera();
    }
  }

  void _setupMarkers() {
    _markers = {
      // Current position (driver)
      Marker(
        markerId: const MarkerId('current'),
        position: widget.currentPosition,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        anchor: const Offset(0.5, 0.5),
        infoWindow: const InfoWindow(title: 'You'),
      ),

      // Destination
      Marker(
        markerId: const MarkerId('destination'),
        position: widget.destinationLocation,
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(title: widget.destinationLabel),
      ),
    };
  }

  void _drawRoute() {
    _polylines = {
      Polyline(
        polylineId: const PolylineId('route'),
        points: [widget.currentPosition, widget.destinationLocation],
        color: Colors.blue,
        width: 5,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        geodesic: true,
      ),
    };
  }

  void _setupPulseAnimation() {
    _circles = {
      Circle(
        circleId: const CircleId('destination_pulse'),
        center: widget.destinationLocation,
        radius: 50,
        fillColor: Colors.orange.withOpacity(0.2),
        strokeColor: Colors.orange,
        strokeWidth: 2,
      ),
    };

    // Add animated pulse effect
    _pulseController.addListener(() {
      setState(() {
        _circles = {
          Circle(
            circleId: const CircleId('destination_pulse'),
            center: widget.destinationLocation,
            radius: 50 + (_pulseController.value * 20),
            fillColor:
                Colors.orange.withOpacity(0.2 - (_pulseController.value * 0.1)),
            strokeColor: Colors.orange,
            strokeWidth: 2,
          ),
        };
      });
    });
  }

  void _updateCamera() {
    if (_mapController == null) return;

    // Calculate bounds
    double minLat = math.min(
        widget.currentPosition.latitude, widget.destinationLocation.latitude);
    double maxLat = math.max(
        widget.currentPosition.latitude, widget.destinationLocation.latitude);
    double minLng = math.min(widget.currentPosition.longitude,
        widget.destinationLocation.longitude);
    double maxLng = math.max(widget.currentPosition.longitude,
        widget.destinationLocation.longitude);

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: widget.currentPosition,
        zoom: 14,
      ),
      markers: _markers,
      polylines: _polylines,
      circles: _circles,
      onMapCreated: (controller) {
        _mapController = controller;
        Future.delayed(const Duration(milliseconds: 500), _updateCamera);
      },
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
    );
  }
}



