import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _analytics = {};

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.instance.get('/mobile/customer/analytics');
      if (response.success && response.data != null) {
        setState(() {
          _analytics = response.data as Map<String, dynamic>? ?? {};
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Ride Analytics')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAnalytics,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildOverviewCards(),
                  const SizedBox(height: 24),
                  _buildSpendingSection(),
                  const SizedBox(height: 24),
                  _buildInsightsSection(),
                  const SizedBox(height: 24),
                  _buildEnvironmentalSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildOverviewCards() {
    final totalRides = _analytics['total_rides'] ?? 0;
    final totalSpent = _analytics['total_spent'] ?? 0.0;
    final avgFare = _analytics['average_fare'] ?? 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildStatCard('Total Rides', '$totalRides', Icons.local_taxi, Colors.blue)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('Total Spent', '\$${totalSpent.toStringAsFixed(0)}', Icons.payments, Colors.green)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildStatCard('Avg Fare', '\$${avgFare.toStringAsFixed(2)}', Icons.show_chart, Colors.orange)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('This Month', '${_analytics['rides_this_month'] ?? 0}', Icons.calendar_today, Colors.purple)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Spending Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSpendingRow('Base Fares', _analytics['base_fares'] ?? 0.0),
                _buildSpendingRow('Distance Charges', _analytics['distance_charges'] ?? 0.0),
                _buildSpendingRow('Time Charges', _analytics['time_charges'] ?? 0.0),
                _buildSpendingRow('Surge Charges', _analytics['surge_charges'] ?? 0.0),
                _buildSpendingRow('Tips Given', _analytics['tips_given'] ?? 0.0),
                const Divider(),
                _buildSpendingRow('Total', _analytics['total_spent'] ?? 0.0, isBold: true),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpendingRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text('\$${amount.toStringAsFixed(2)}', style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildInsightsSection() {
    final favoriteRoute = _analytics['favorite_route'] ?? 'N/A';
    final peakHour = _analytics['peak_hour'] ?? 'N/A';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInsightRow(Icons.route, 'Favorite Route', favoriteRoute),
                const Divider(),
                _buildInsightRow(Icons.access_time, 'Peak Hour', peakHour),
                const Divider(),
                _buildInsightRow(Icons.trending_up, 'Savings', 'You saved \$${(_analytics['savings'] ?? 0.0).toStringAsFixed(2)} with promos'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnvironmentalSection() {
    final carbonFootprint = _analytics['carbon_footprint_kg'] ?? 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Environmental Impact', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.eco, color: Colors.green.shade700, size: 48),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${carbonFootprint.toStringAsFixed(1)} kg CO₂', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green.shade900)),
                      Text('Total carbon footprint from your rides', style: TextStyle(color: Colors.green.shade700)),
                      const SizedBox(height: 8),
                      Text('🌱 Consider carpooling to reduce emissions!', style: TextStyle(fontSize: 12, color: Colors.green.shade600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
