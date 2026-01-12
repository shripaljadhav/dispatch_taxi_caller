import 'package:driver/services/api_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DemandHeatmapScreen extends StatefulWidget {
  const DemandHeatmapScreen({super.key});

  @override
  State<DemandHeatmapScreen> createState() => _DemandHeatmapScreenState();
}

class _DemandHeatmapScreenState extends State<DemandHeatmapScreen> {
  final ApiService _apiService = ApiService.instance;
  bool _isLoading = true;
  Map<String, dynamic>? _heatmapData;
  GoogleMapController? _mapController;
  Set<Circle> _heatCircles = {};
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _loadHeatmapData();
  }

  Future<void> _loadHeatmapData() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get<Map<String, dynamic>>('/mobile/driver/demand-heatmap');
      if (response.success && response.data != null) {
        setState(() {
          _heatmapData = response.data;
          _buildHeatCircles();
        });
      } else {
        Get.snackbar('Error', 'Failed to load heatmap data');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load heatmap: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _buildHeatCircles() {
    if (_heatmapData == null || _heatmapData!['zones'] == null) return;

    final zones = _heatmapData!['zones'] as List;
    _heatCircles.clear();

    // Find max demand for color scaling
    int maxDemand = 0;
    for (var zone in zones) {
      final demand = (zone['demand_count'] as num?)?.toInt() ?? 0;
      if (demand > maxDemand) maxDemand = demand;
    }

    for (var zone in zones) {
      final lat = (zone['latitude'] as num?)?.toDouble();
      final lng = (zone['longitude'] as num?)?.toDouble();
      final demand = (zone['demand_count'] as num?)?.toInt() ?? 0;

      if (lat == null || lng == null) continue;

      // Calculate color intensity (red = high, blue = low)
      final intensity = maxDemand > 0 ? (demand / maxDemand).clamp(0.0, 1.0) : 0.0;
      final color = Color.lerp(
        Colors.blue,
        Colors.red,
        intensity,
      )!;

      _heatCircles.add(
        Circle(
          circleId: CircleId('heat_${zones.indexOf(zone)}'),
          center: LatLng(lat, lng),
          radius: 500, // 500 meters radius
          fillColor: color.withOpacity(0.3),
          strokeColor: color.withOpacity(0.6),
          strokeWidth: 2,
        ),
      );

      // Add marker for high demand zones
      if (demand > 0) {
        _markers.add(
          Marker(
            markerId: MarkerId('marker_${zones.indexOf(zone)}'),
            position: LatLng(lat, lng),
            infoWindow: InfoWindow(
              title: 'Demand Zone',
              snippet: '$demand rides',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
          tooltip: 'Back'.tr,
        ),
        backgroundColor: AppColors.primary,
        title: Text(
          'Demand Heatmap',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHeatmapData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _heatmapData == null
              ? Center(
                  child: Text(
                    'No heatmap data available',
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                )
              : Column(
                  children: [
                    // Legend
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.white,
                      child: Row(
                        children: [
                          Text(
                            'Demand Level: ',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 8),
                          _buildLegendItem(Colors.blue, 'Low'),
                          const SizedBox(width: 16),
                          _buildLegendItem(Colors.orange, 'Medium'),
                          const SizedBox(width: 16),
                          _buildLegendItem(Colors.red, 'High'),
                        ],
                      ),
                    ),
                    // Map
                    Expanded(
                      child: GoogleMap(
                        initialCameraPosition: const CameraPosition(
                          target: LatLng(20.9153, -100.7439), // Default location
                          zoom: 12,
                        ),
                        onMapCreated: (GoogleMapController controller) {
                          _mapController = controller;
                        },
                        circles: _heatCircles,
                        markers: _markers,
                        mapType: MapType.normal,
                        myLocationEnabled: true,
                      ),
                    ),
                    // Summary
                    if (_heatmapData!['summary'] != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        color: Colors.white,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Summary',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildSummaryItem(
                                  'High Demand Zones',
                                  '${_heatmapData!['summary']['high_demand_zones'] ?? 0}',
                                  Colors.red,
                                ),
                                _buildSummaryItem(
                                  'Medium Demand',
                                  '${_heatmapData!['summary']['medium_demand_zones'] ?? 0}',
                                  Colors.orange,
                                ),
                                _buildSummaryItem(
                                  'Low Demand',
                                  '${_heatmapData!['summary']['low_demand_zones'] ?? 0}',
                                  Colors.blue,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            border: Border.all(color: color),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 12)),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}









