import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:math' as math;

/// Map Animation Utilities
/// 
/// Provides helper methods for smooth map animations and transitions
class MapAnimations {
  /// Animate camera to show specific bounds with padding
  static void animateToBounds(
    GoogleMapController controller,
    LatLngBounds bounds, {
    double padding = 100,
    Duration duration = const Duration(milliseconds: 800),
  }) {
    controller.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, padding),
    );
  }

  /// Animate camera to specific position with zoom
  static void animateToPosition(
    GoogleMapController controller,
    LatLng position, {
    double zoom = 15,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    controller.animateCamera(
      CameraUpdate.newLatLngZoom(position, zoom),
    );
  }

  /// Calculate bounds for multiple positions
  static LatLngBounds calculateBounds(List<LatLng> positions) {
    double? minLat, maxLat, minLng, maxLng;

    for (var pos in positions) {
      minLat = minLat == null ? pos.latitude : math.min(minLat, pos.latitude);
      maxLat = maxLat == null ? pos.latitude : math.max(maxLat, pos.latitude);
      minLng = minLng == null ? pos.longitude : math.min(minLng, pos.longitude);
      maxLng = maxLng == null ? pos.longitude : math.max(maxLng, pos.longitude);
    }

    return LatLngBounds(
      southwest: LatLng(minLat!, minLng!),
      northeast: LatLng(maxLat!, maxLng!),
    );
  }

  /// Calculate bearing between two points
  static double calculateBearing(LatLng from, LatLng to) {
    final lat1 = from.latitude * math.pi / 180;
    final lat2 = to.latitude * math.pi / 180;
    final dLng = (to.longitude - from.longitude) * math.pi / 180;

    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    final bearing = math.atan2(y, x) * 180 / math.pi;
    return (bearing + 360) % 360;
  }

  /// Calculate distance between two points (Haversine formula)
  static double calculateDistance(LatLng from, LatLng to) {
    const earthRadius = 6371; // km

    final dLat = (to.latitude - from.latitude) * math.pi / 180;
    final dLng = (to.longitude - from.longitude) * math.pi / 180;

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(from.latitude * math.pi / 180) *
            math.cos(to.latitude * math.pi / 180) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Interpolate between two LatLng positions
  static LatLng interpolate(LatLng from, LatLng to, double fraction) {
    final lat = from.latitude + (to.latitude - from.latitude) * fraction;
    final lng = from.longitude + (to.longitude - from.longitude) * fraction;
    return LatLng(lat, lng);
  }

  /// Create animated polyline with gradient colors
  static List<Polyline> createGradientPolyline({
    required String polylineId,
    required List<LatLng> points,
    required Color startColor,
    required Color endColor,
    int segments = 10,
    int width = 5,
  }) {
    List<Polyline> polylines = [];

    if (points.length < 2) return polylines;

    for (int i = 0; i < segments && i < points.length - 1; i++) {
      final fraction = i / (segments - 1);
      final color = Color.lerp(startColor, endColor, fraction)!;

      polylines.add(Polyline(
        polylineId: PolylineId('${polylineId}_$i'),
        points: [points[i], points[i + 1]],
        color: color,
        width: width,
      ));
    }

    return polylines;
  }

  /// Create pulsing circle animation
  static Circle createPulsingCircle({
    required String circleId,
    required LatLng center,
    required double baseRadius,
    required double pulseFraction, // 0.0 to 1.0
    required Color color,
  }) {
    final radius = baseRadius + (pulseFraction * baseRadius * 0.5);
    final opacity = 0.3 - (pulseFraction * 0.2);

    return Circle(
      circleId: CircleId(circleId),
      center: center,
      radius: radius,
      fillColor: color.withOpacity(opacity),
      strokeColor: color,
      strokeWidth: 2,
    );
  }

  /// Smooth zoom in animation
  static Future<void> smoothZoomIn(
    GoogleMapController controller, {
    double targetZoom = 18,
    int steps = 10,
  }) async {
    final currentZoom = await controller.getZoomLevel();
    final zoomStep = (targetZoom - currentZoom) / steps;

    for (int i = 0; i < steps; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
      await controller.animateCamera(
        CameraUpdate.zoomTo(currentZoom + (zoomStep * (i + 1))),
      );
    }
  }

  /// Smooth zoom out animation
  static Future<void> smoothZoomOut(
    GoogleMapController controller, {
    double targetZoom = 12,
    int steps = 10,
  }) async {
    final currentZoom = await controller.getZoomLevel();
    final zoomStep = (currentZoom - targetZoom) / steps;

    for (int i = 0; i < steps; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
      await controller.animateCamera(
        CameraUpdate.zoomTo(currentZoom - (zoomStep * (i + 1))),
      );
    }
  }

  /// Create marker with bounce animation
  static Marker createBouncingMarker({
    required String markerId,
    required LatLng position,
    required BitmapDescriptor icon,
    required double bounceFraction, // 0.0 to 1.0
    String? title,
  }) {
    // Simple vertical offset for bounce effect
    final offset = math.sin(bounceFraction * math.pi) * 0.0001;
    final adjustedPosition = LatLng(
      position.latitude + offset,
      position.longitude,
    );

    return Marker(
      markerId: MarkerId(markerId),
      position: adjustedPosition,
      icon: icon,
      infoWindow: InfoWindow(title: title),
      anchor: const Offset(0.5, 0.5),
    );
  }

  /// Animate route drawing progressively
  static List<LatLng> getProgressiveRoute(
    List<LatLng> fullRoute,
    double progress, // 0.0 to 1.0
  ) {
    if (fullRoute.isEmpty) return [];

    final targetIndex = (fullRoute.length * progress).round();
    return fullRoute.sublist(0, targetIndex.clamp(1, fullRoute.length));
  }
}

/// LatLng Tween for AnimationController
class LatLngTween extends Tween<LatLng> {
  LatLngTween({required LatLng begin, required LatLng end})
      : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) {
    return MapAnimations.interpolate(begin!, end!, t);
  }
}



