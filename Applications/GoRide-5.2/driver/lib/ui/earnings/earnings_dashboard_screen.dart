import 'package:driver/constant/constant.dart';
import 'package:driver/controller/earnings_controller.dart';
import 'package:driver/model/api/earnings_api_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/ui/dashboard_screen.dart';
import 'package:driver/ui/insights/peak_hours_insights_screen.dart';
import 'package:driver/ui/insights/demand_heatmap_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class EarningsDashboardScreen extends StatelessWidget {
  const EarningsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<EarningsController>(
      init: EarningsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Text(
              'Earnings'.tr,
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Get.back();
                } else {
                  // If no previous route, navigate to dashboard
                  Get.offAll(() => const DashBoardScreen());
                }
              },
              tooltip: 'Back'.tr,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.map, color: Colors.white),
                tooltip: 'Demand Heatmap',
                onPressed: () {
                  Get.to(() => const DemandHeatmapScreen());
                },
              ),
              IconButton(
                icon: const Icon(Icons.insights, color: Colors.white),
                tooltip: 'Peak Hours Insights',
                onPressed: () {
                  Get.to(() => const PeakHoursInsightsScreen());
                },
              ),
            ],
          ),
          body: controller.isLoading.value
              ? Constant.loader(context)
              : controller.earningsData.value == null
                  ? Center(
                      child: Text(
                        'No earnings data available'.tr,
                        style: GoogleFonts.poppins(color: Colors.grey[600]),
                      ),
                    )
                  : Column(
                      children: [
                        // Period Filter Tabs
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          color: Colors.white.withOpacity(0.1),
                          child: Row(
                            children: [
                              _buildPeriodChip(context, controller, 'day', 'Today'.tr),
                              const SizedBox(width: 8),
                              _buildPeriodChip(context, controller, 'week', 'Week'.tr),
                              const SizedBox(width: 8),
                              _buildPeriodChip(context, controller, 'month', 'Month'.tr),
                              const SizedBox(width: 8),
                              _buildPeriodChip(context, controller, 'year', 'Year'.tr),
                            ],
                          ),
                        ),
                        // Earnings Content
                        Expanded(
                          child: Container(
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
                                  // Summary Card
                                  _buildSummaryCard(context, controller.earningsData.value!.summary),
                                  const SizedBox(height: 16),
                                  // Breakdown by Service
                                  if (controller.earningsData.value!.breakdown.byService.isNotEmpty) ...[
                                    Text(
                                      'By Service'.tr,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ...controller.earningsData.value!.breakdown.byService.map(
                                          (service) => _buildServiceCard(context, service),
                                        ),
                                    const SizedBox(height: 16),
                                  ],
                                  // Pending Earnings
                                  _buildPendingCard(
                                    context,
                                    controller.earningsData.value!.pending,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }

  Widget _buildPeriodChip(
    BuildContext context,
    EarningsController controller,
    String period,
    String label,
  ) {
    final isSelected = controller.selectedPeriod.value == period;
    return InkWell(
      onTap: () => controller.changePeriod(period),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? AppColors.primary : Colors.white,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, EarningsSummary summary) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Net Earnings'.tr,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              Constant.amountShow(amount: summary.netEarnings.toString()),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 32,
                color: AppColors.primary,
              ),
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryItem(
                  context,
                  'Total Earnings'.tr,
                  Constant.amountShow(amount: summary.totalEarnings.toString()),
                ),
                _buildSummaryItem(
                  context,
                  'Commission'.tr,
                  Constant.amountShow(amount: summary.totalCommission.toString()),
                  isNegative: true,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryItem(
                  context,
                  'Driver Earnings'.tr,
                  Constant.amountShow(amount: summary.driverEarnings.toString()),
                ),
                _buildSummaryItem(
                  context,
                  'Tips'.tr,
                  Constant.amountShow(amount: summary.tips.toString()),
                ),
              ],
            ),
            if (summary.bonuses > 0 || summary.deductions > 0) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (summary.bonuses > 0)
                    _buildSummaryItem(
                      context,
                      'Bonuses'.tr,
                      Constant.amountShow(amount: summary.bonuses.toString()),
                    ),
                  if (summary.deductions > 0)
                    _buildSummaryItem(
                      context,
                      'Deductions'.tr,
                      Constant.amountShow(amount: summary.deductions.toString()),
                      isNegative: true,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value, {
    bool isNegative = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isNegative ? Colors.red : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard(BuildContext context, ServiceEarnings service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        title: Text(
          service.serviceName ?? 'Unknown Service'.tr,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${service.rides} ${service.rides == 1 ? 'ride' : 'rides'}'.tr,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Constant.amountShow(amount: service.driverEarnings.toString()),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: AppColors.primary,
              ),
            ),
            Text(
              'Commission: ${Constant.amountShow(amount: service.commission.toString())}',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingCard(BuildContext context, PendingEarnings pending) {
    if (pending.pendingPayout <= 0) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      color: Colors.orange.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.orange, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.pending, color: Colors.orange, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pending Payout'.tr,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Constant.amountShow(amount: pending.pendingPayout.toString()),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: Colors.orange,
                    ),
                  ),
                  if (pending.pendingOrders > 0)
                    Text(
                      '${pending.pendingOrders} ${pending.pendingOrders == 1 ? 'order' : 'orders'} pending'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

