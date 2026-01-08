import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:driver/services/api_service.dart';

class HeatMapScreen extends StatefulWidget {
  const HeatMapScreen({Key? key}) : super(key: key);

  @override
  State<HeatMapScreen> createState() => _HeatMapScreenState();
}

class _HeatMapScreenState extends State<HeatMapScreen> {
  GoogleMapController? _mapController;
  List<dynamic> _hotspots = [];
  Set<Circle> _circles = {};
  bool _isLoading = true;
  LatLng _currentPosition = const LatLng(37.7749, -122.4194);

  @override
  void initState() {
    super.initState();
    _loadHeatMap();
  }

  Future<void> _loadHeatMap() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.instance.get<Map<String, dynamic>>('/mobile/driver/heatmap');
      if (response.success && response.data != null) {
        final data = response.data!;
        setState(() {
          _hotspots = data['hotspots'] ?? [];
          _isLoading = false;
        });
        _updateCircles();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar('Error', 'Failed to load heat map');
    }
  }

  void _updateCircles() {
    _circles.clear();
    for (var spot in _hotspots) {
      final lat = double.tryParse(spot['latitude'].toString()) ?? 0;
      final lng = double.tryParse(spot['longitude'].toString()) ?? 0;
      final demand = int.tryParse(spot['demand_score'].toString()) ?? 0;
      
      _circles.add(Circle(
        circleId: CircleId(spot['zone_id'].toString()),
        center: LatLng(lat, lng),
        radius: 500,
        fillColor: _getHeatColor(demand).withOpacity(0.3),
        strokeColor: _getHeatColor(demand),
        strokeWidth: 2,
      ));
    }
    setState(() {});
  }

  Color _getHeatColor(int demand) {
    if (demand >= 80) return Colors.red;
    if (demand >= 60) return Colors.orange;
    if (demand >= 40) return Colors.yellow.shade700;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demand Heat Map'),
        actions: [
          IconButton(onPressed: _loadHeatMap, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _currentPosition, zoom: 12),
            circles: _circles,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            onMapCreated: (controller) => _mapController = controller,
          ),
          if (_isLoading)
            Container(color: Colors.black26, child: const Center(child: CircularProgressIndicator())),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Demand Legend', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    _buildLegendItem(Colors.red, 'Very High (80-100%)', 'Multiple rides available'),
                    _buildLegendItem(Colors.orange, 'High (60-80%)', 'Good demand'),
                    _buildLegendItem(Colors.yellow.shade700, 'Medium (40-60%)', 'Moderate demand'),
                    _buildLegendItem(Colors.green, 'Low (0-40%)', 'Few rides'),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: Colors.orange),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Head to red zones for more ride requests!', style: TextStyle(fontSize: 13, color: Colors.grey.shade800))),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(width: 24, height: 24, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


