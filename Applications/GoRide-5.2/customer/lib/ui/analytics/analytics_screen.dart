import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:provider/provider.dart';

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
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'My Ride Analytics'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.background,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: RefreshIndicator(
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
        Text(
          'Overview'.tr,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildStatCard('Total Rides'.tr, '$totalRides', Icons.local_taxi, AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('Total Spent'.tr, '\$${totalSpent.toStringAsFixed(0)}', Icons.payments, Colors.green)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildStatCard('Avg Fare'.tr, '\$${avgFare.toStringAsFixed(2)}', Icons.show_chart, Colors.orange)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('This Month'.tr, '${_analytics['rides_this_month'] ?? 0}', Icons.calendar_today, AppColors.primary)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    final themeChange = Provider.of<DarkThemeProvider>(context, listen: false);
    return Container(
      decoration: BoxDecoration(
        color: themeChange.getThem() 
            ? AppColors.darkContainerBackground 
            : AppColors.containerBackground,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: themeChange.getThem() 
              ? AppColors.darkContainerBorder 
              : AppColors.containerBorder,
          width: 0.5,
        ),
        boxShadow: themeChange.getThem()
            ? null
            : [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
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
        ),
      ),
    );
  }

  Widget _buildSpendingSection() {
    final themeChange = Provider.of<DarkThemeProvider>(context, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending Breakdown'.tr,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: themeChange.getThem() 
                ? AppColors.darkContainerBackground 
                : AppColors.containerBackground,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: themeChange.getThem() 
                  ? AppColors.darkContainerBorder 
                  : AppColors.containerBorder,
              width: 0.5,
            ),
            boxShadow: themeChange.getThem()
                ? null
                : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSpendingRow('Base Fares'.tr, _analytics['base_fares'] ?? 0.0),
                _buildSpendingRow('Distance Charges'.tr, _analytics['distance_charges'] ?? 0.0),
                _buildSpendingRow('Time Charges'.tr, _analytics['time_charges'] ?? 0.0),
                _buildSpendingRow('Surge Charges'.tr, _analytics['surge_charges'] ?? 0.0),
                _buildSpendingRow('Tips Given'.tr, _analytics['tips_given'] ?? 0.0),
                const Divider(),
                _buildSpendingRow('Total'.tr, _analytics['total_spent'] ?? 0.0, isBold: true),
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
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsSection() {
    final themeChange = Provider.of<DarkThemeProvider>(context, listen: false);
    final favoriteRoute = _analytics['favorite_route'] ?? 'N/A';
    final peakHour = _analytics['peak_hour'] ?? 'N/A';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Insights'.tr,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: themeChange.getThem() 
                ? AppColors.darkContainerBackground 
                : AppColors.containerBackground,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: themeChange.getThem() 
                  ? AppColors.darkContainerBorder 
                  : AppColors.containerBorder,
              width: 0.5,
            ),
            boxShadow: themeChange.getThem()
                ? null
                : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInsightRow(Icons.route, 'Favorite Route'.tr, favoriteRoute),
                const Divider(),
                _buildInsightRow(Icons.access_time, 'Peak Hour'.tr, peakHour),
                const Divider(),
                _buildInsightRow(
                  Icons.trending_up,
                  'Savings'.tr,
                  'You saved \$${(_analytics['savings'] ?? 0.0).toStringAsFixed(2)} with promos'.tr,
                ),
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
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnvironmentalSection() {
    final themeChange = Provider.of<DarkThemeProvider>(context, listen: false);
    final carbonFootprint = _analytics['carbon_footprint_kg'] ?? 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Environmental Impact'.tr,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: Colors.green.shade200, width: 0.5),
          ),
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
                      Text(
                        '${carbonFootprint.toStringAsFixed(1)} kg CO₂',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade900,
                        ),
                      ),
                      Text(
                        'Total carbon footprint from your rides'.tr,
                        style: GoogleFonts.poppins(
                          color: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '🌱 Consider carpooling to reduce emissions!'.tr,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.green.shade600,
                        ),
                      ),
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
