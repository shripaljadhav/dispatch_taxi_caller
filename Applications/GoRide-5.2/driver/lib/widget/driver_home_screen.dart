import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import '../services/api_repository.dart';
import '../model/order_model.dart';
import 'new_ride_bottom_sheet.dart';

/// Redesigned Driver Home Screen - Ola/Uber Style
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({Key? key}) : super(key: key);

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  GoogleMapController? _mapController;
  bool _isOnline = false;
  Timer? _nearbyOrdersTimer;
  List<OrderModel> _nearbyOrders = [];
  bool _isLoading = false;
  
  // Stats
  double _todayEarnings = 0.0;
  int _todayTrips = 0;
  double _rating = 4.8;
  
  @override
  void initState() {
    super.initState();
    _loadDriverStats();
    _startListeningForOrders();
  }

  void _loadDriverStats() async {
    // TODO: Load from API
    setState(() {
      _todayEarnings = 540.0;
      _todayTrips = 8;
      _rating = 4.8;
    });
  }

  void _startListeningForOrders() {
    _nearbyOrdersTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        if (_isOnline) {
          _fetchNearbyOrders();
        }
      },
    );
  }

  Future<void> _fetchNearbyOrders() async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);
    
    try {
      final currentLocation = await _getCurrentLocation();
      final api = ApiRepository();
      final orders = await api.getNearbyOrders(
        latitude: currentLocation.latitude,
        longitude: currentLocation.longitude,
        serviceId: 0, // TODO: Get actual service ID
      );
      
      // Check for new orders
      for (final order in orders) {
        if (!_nearbyOrders.any((o) => o.id == order.id)) {
          _showNewRideNotification(order);
        }
      }
      
      setState(() {
        _nearbyOrders = orders;
      });
    } catch (e) {
      print('Error fetching nearby orders: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showNewRideNotification(OrderModel order) {
    showNewRideBottomSheet(
      context: context,
      order: order,
      onAccept: _acceptOrder,
      onReject: _rejectOrder,
    );
  }

  Future<void> _acceptOrder(OrderModel order) async {
    final currentLocation = await _getCurrentLocation();
    final api = ApiRepository();
    await api.acceptOrder(
      orderId: order.id.toString(),
      driverLatitude: currentLocation.latitude,
      driverLongitude: currentLocation.longitude,
    );
  }

  Future<void> _rejectOrder(OrderModel order) async {
    final api = ApiRepository();
    await api.rejectOrder(orderId: order.id.toString());
  }

  Future<LatLng> _getCurrentLocation() async {
    // TODO: Get actual location
    return const LatLng(18.664432, 73.8880295);
  }

  void _toggleOnlineStatus() async {
    setState(() {
      _isOnline = !_isOnline;
    });

    if (_isOnline) {
      _fetchNearbyOrders();
      _showSnackBar('You are now online', Colors.green);
    } else {
      _showSnackBar('You are now offline', Colors.orange);
    }
    
    // Update status on server
    final api = ApiRepository();
    await api.updateOnlineStatus(_isOnline);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _nearbyOrdersTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map
          GoogleMap(
            onMapCreated: (controller) => _mapController = controller,
            initialCameraPosition: const CameraPosition(
              target: LatLng(18.664432, 73.8880295),
              zoom: 15,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Top Stats Card
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildStatsCard(),
                  const Spacer(),
                  _buildBottomControls(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Online/Offline Toggle
          Row(
            children: [
              Expanded(
                child: Text(
                  _isOnline ? 'You\'re Online' : 'You\'re Offline',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _isOnline ? Colors.green : Colors.grey,
                  ),
                ),
              ),
              Switch(
                value: _isOnline,
                onChanged: (value) => _toggleOnlineStatus(),
                activeColor: Colors.green,
              ),
            ],
          ),
          
          if (_isOnline) ...[
            const Divider(height: 24),
            
            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.account_balance_wallet,
                    label: 'Today\'s Earnings',
                    value: '₹${_todayEarnings.toStringAsFixed(0)}',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.directions_car,
                    label: 'Trips',
                    value: '$_todayTrips',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.star,
                    label: 'Rating',
                    value: _rating.toStringAsFixed(1),
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(
          icon: Icons.menu,
          label: 'Menu',
          onTap: () {
            Scaffold.of(context).openDrawer();
          },
        ),
        _buildActionButton(
          icon: Icons.my_location,
          label: 'Center',
          onTap: () async {
            final location = await _getCurrentLocation();
            _mapController?.animateCamera(
              CameraUpdate.newLatLngZoom(location, 15),
            );
          },
        ),
        _buildActionButton(
          icon: Icons.history,
          label: 'History',
          onTap: () {
            Navigator.pushNamed(context, '/ride-history');
          },
        ),
        _buildActionButton(
          icon: Icons.person,
          label: 'Profile',
          onTap: () {
            Navigator.pushNamed(context, '/profile');
          },
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


