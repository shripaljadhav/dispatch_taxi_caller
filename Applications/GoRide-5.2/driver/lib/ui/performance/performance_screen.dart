import 'package:driver/constant/constant.dart';
import 'package:driver/controller/performance_controller.dart';
import 'package:driver/model/api/performance_api_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class PerformanceScreen extends StatelessWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<PerformanceController>(
      init: PerformanceController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Text(
              'Performance'.tr,
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
          ),
          body: controller.isLoading.value
              ? Constant.loader(context)
              : controller.performanceData.value == null
                  ? Center(
                      child: Text(
                        'No performance data available'.tr,
                        style: GoogleFonts.poppins(color: Colors.grey[600]),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.background,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(25),
                          topRight: Radius.circular(25),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Key Metrics Cards
                            _buildMetricCard(
                              context,
                              'Total Rides'.tr,
                              controller.performanceData.value?.metrics.totalRides.toString() ?? '0',
                              Icons.directions_car,
                              Colors.blue,
                            ),
                            const SizedBox(height: 12),
                            _buildMetricCard(
                              context,
                              'Completed Rides'.tr,
                              controller.performanceData.value?.metrics.completedRides.toString() ?? '0',
                              Icons.check_circle,
                              Colors.green,
                            ),
                            const SizedBox(height: 12),
                            _buildMetricCard(
                              context,
                              'Cancelled Rides'.tr,
                              controller.performanceData.value?.metrics.cancelledRides.toString() ?? '0',
                              Icons.cancel,
                              Colors.red,
                            ),
                            const SizedBox(height: 12),
                            _buildProgressCard(
                              context,
                              'Completion Rate'.tr,
                              controller.performanceData.value?.metrics.completionRate ?? 0.0,
                              Colors.green,
                            ),
                            const SizedBox(height: 12),
                            _buildProgressCard(
                              context,
                              'Average Rating'.tr,
                              controller.performanceData.value?.metrics.averageRating ?? 0.0,
                              Colors.orange,
                              maxValue: 5.0,
                              showStars: true,
                            ),
                            const SizedBox(height: 12),
                            _buildMetricCard(
                              context,
                              'Driver Earnings'.tr,
                              Constant.amountShow(
                                amount: controller.performanceData.value?.metrics.driverEarnings.toString() ?? '0',
                              ),
                              Icons.attach_money,
                              AppColors.primary,
                            ),
                            const SizedBox(height: 24),
                            
                            // Badges Section
                            if (controller.performanceData.value?.badges != null &&
                                controller.performanceData.value!.badges!.isNotEmpty)
                              _buildBadgesSection(
                                context,
                                controller.performanceData.value!.badges!,
                              ),
                            
                            const SizedBox(height: 12),
                            _buildMetricCard(
                              context,
                              'Avg Earnings/Ride'.tr,
                              Constant.amountShow(
                                amount: controller.performanceData.value?.metrics.averageEarningsPerRide.toString() ?? '0',
                              ),
                              Icons.trending_up,
                              Colors.purple,
                            ),
                          ],
                        ),
                      ),
                    ),
        );
      },
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
        ),
        trailing: Text(
          value,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    String label,
    double value,
    Color color, {
    double maxValue = 100.0,
    bool showStars = false,
  }) {
    final percentage = (value / maxValue * 100).clamp(0.0, 100.0);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  showStars
                      ? '${value.toStringAsFixed(1)} / $maxValue'
                      : '${percentage.toStringAsFixed(1)}%',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildBadgesSection(BuildContext context, List<dynamic> badges) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium, color: AppColors.primary, size: 24),
              const SizedBox(width: 8),
              Text(
                'Achievements & Badges',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: badges.map((badge) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getBadgeIcon(badge['type'] ?? ''),
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      badge['name'] ?? 'Badge',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  
  IconData _getBadgeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'milestone':
        return Icons.star;
      case 'quality':
        return Icons.emoji_events;
      case 'reliability':
        return Icons.shield;
      default:
        return Icons.workspace_premium;
    }
  }
}

