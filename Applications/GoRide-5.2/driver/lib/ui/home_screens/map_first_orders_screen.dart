import 'package:driver/constant/constant.dart';
import 'package:driver/controller/home_controller.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'dart:math' as math;

/// Map-first interface showing nearby ride requests as map pins
/// Bottom sheet displays request list
class MapFirstOrdersScreen extends StatefulWidget {
  const MapFirstOrdersScreen({super.key});

  @override
  State<MapFirstOrdersScreen> createState() => _MapFirstOrdersScreenState();
}

class _MapFirstOrdersScreenState extends State<MapFirstOrdersScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final HomeController _homeController = Get.find<HomeController>();
  StreamSubscription? _ordersSubscription;
  List<OrderModel> _nearbyOrders = [];

  @override
  void initState() {
    super.initState();
    _loadNearbyOrders();
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }

  void _loadNearbyOrders() {
    if (_homeController.driverModel.value.isOnline == false) return;

    // Use API polling instead of Firebase stream
    final api = ApiRepository();
    Timer.periodic(const Duration(seconds: 5), (timer) async {
      if (_homeController.driverModel.value.isOnline == false) {
        timer.cancel();
        return;
      }
      
      try {
        final orders = await api.getNearbyOrders(
          latitude: Constant.currentLocation?.latitude ?? 0.0,
          longitude: Constant.currentLocation?.longitude ?? 0.0,
          serviceId: 0, // Default service ID, can be updated based on selected service
        );
        if (mounted) {
          setState(() {
            _nearbyOrders = orders;
            _updateMarkers(orders);
          });
        }
      } catch (e) {
        debugPrint('Error loading nearby orders: $e');
      }
    });
  }

  void _updateMarkers(List<OrderModel> orders) {
    _markers.clear();
    
    // Simple clustering: Group nearby markers (within 100m) to reduce marker count
    final processedOrders = <OrderModel>[];
    
    for (var order in orders) {
      if (order.sourceLocationLAtLng?.latitude != null &&
          order.sourceLocationLAtLng?.longitude != null) {
        // Check if this order is close to any already processed order
        bool isNearby = false;
        for (var processed in processedOrders) {
          if (processed.sourceLocationLAtLng?.latitude != null &&
              processed.sourceLocationLAtLng?.longitude != null) {
            final distance = _calculateDistance(
              order.sourceLocationLAtLng!.latitude!,
              order.sourceLocationLAtLng!.longitude!,
              processed.sourceLocationLAtLng!.latitude!,
              processed.sourceLocationLAtLng!.longitude!,
            );
            if (distance < 0.1) { // 100 meters
              isNearby = true;
              break;
            }
          }
        }
        
        if (!isNearby) {
          processedOrders.add(order);
        }
      }
    }
    
    // Create markers for processed orders
    for (var order in processedOrders) {
      if (order.sourceLocationLAtLng?.latitude != null &&
          order.sourceLocationLAtLng?.longitude != null) {
        final markerId = MarkerId(order.id ?? 'order_${processedOrders.indexOf(order)}');
        final marker = Marker(
          markerId: markerId,
          position: LatLng(
            order.sourceLocationLAtLng!.latitude!,
            order.sourceLocationLAtLng!.longitude!,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Ride Request',
            snippet: '${Constant.amountShow(amount: order.offerRate ?? '0')} • ${order.distance ?? '0'} ${order.distanceType ?? Constant.distanceType}',
          ),
          onTap: () {
            _showOrderDetails(order);
          },
        );
        _markers.add(marker);
      }
    }

    // Update map bounds to show all markers
    if (_mapController != null && _markers.isNotEmpty) {
      _fitMarkers();
    }
  }
  
  // Calculate distance between two coordinates in kilometers (Haversine formula)
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }
  
  double _toRadians(double degrees) => degrees * (math.pi / 180.0);

  Future<void> _fitMarkers() async {
    if (_markers.isEmpty || _mapController == null) return;

    LatLngBounds bounds = _createBounds();
    await _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  LatLngBounds _createBounds() {
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;

    for (var marker in _markers) {
      final lat = marker.position.latitude;
      final lng = marker.position.longitude;
      minLat = minLat < lat ? minLat : lat;
      maxLat = maxLat > lat ? maxLat : lat;
      minLng = minLng < lng ? minLng : lng;
      maxLng = maxLng > lng ? maxLng : lng;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  void _showOrderDetails(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _OrderDetailsBottomSheet(order: order),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_homeController.driverModel.value.isOnline == false) {
      return Center(
        child: Text(
          "You are offline. Go online to see nearby orders.".tr,
          style: GoogleFonts.poppins(),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Stack(
      children: [
        // Full-screen map
        GoogleMap(
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          mapType: MapType.normal,
          zoomControlsEnabled: false,
          markers: _markers,
          onMapCreated: (GoogleMapController controller) {
            _mapController = controller;
            if (_markers.isNotEmpty) {
              _fitMarkers();
            }
          },
          initialCameraPosition: CameraPosition(
            target: LatLng(
              Constant.currentLocation?.latitude ?? 0.0,
              Constant.currentLocation?.longitude ?? 0.0,
            ),
            zoom: 13,
          ),
        ),
        
        // Bottom sheet with orders list
        DraggableScrollableSheet(
          initialChildSize: 0.3,
          minChildSize: 0.2,
          maxChildSize: 0.7,
          builder: (context, scrollController) {
            return Container(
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
              child: Column(
                children: [
                  // Drag handle
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Nearby Ride Requests (${_nearbyOrders.length})'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _nearbyOrders.isEmpty
                        ? Center(
                            child: Text(
                              'No nearby requests'.tr,
                              style: GoogleFonts.poppins(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: _nearbyOrders.length,
                            itemBuilder: (context, index) {
                              final order = _nearbyOrders[index];
                              return _buildOrderCard(order);
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.location_on, color: AppColors.primary),
        ),
        title: Text(
          Constant.amountShow(amount: order.offerRate ?? '0'),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${order.distance ?? '0'} ${order.distanceType ?? Constant.distanceType}',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            if (order.sourceLocationName != null)
              Text(
                order.sourceLocationName!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.arrow_forward_ios, size: 16),
          onPressed: () => _showOrderDetails(order),
        ),
        onTap: () {
          // Center map on this order
          if (order.sourceLocationLAtLng?.latitude != null &&
              order.sourceLocationLAtLng?.longitude != null) {
            _mapController?.animateCamera(
              CameraUpdate.newLatLng(
                LatLng(
                  order.sourceLocationLAtLng!.latitude!,
                  order.sourceLocationLAtLng!.longitude!,
                ),
              ),
            );
          }
          _showOrderDetails(order);
        },
      ),
    );
  }
}

/// Order details bottom sheet
class _OrderDetailsBottomSheet extends StatelessWidget {
  final OrderModel order;

  const _OrderDetailsBottomSheet({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ride Request Details'.tr,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Fare', Constant.amountShow(amount: order.offerRate ?? '0')),
          _buildDetailRow('Distance', '${order.distance ?? '0'} ${order.distanceType ?? Constant.distanceType}'),
          if (order.sourceLocationName != null)
            _buildDetailRow('Pickup', order.sourceLocationName!),
          if (order.destinationLocationName != null)
            _buildDetailRow('Destination', order.destinationLocationName!),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  child: Text('Close'.tr),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Get.back();
                    // Navigate to full order details screen
                    // Get.to(() => OrderDetailsScreen(order: order));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: Text('View Details'.tr),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
