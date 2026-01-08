import 'dart:developer';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/analytics_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnalyticsController extends GetxController {
  final ApiService _apiService = ApiService.instance;

  Rx<CustomerAnalyticsModel?> analyticsData = Rx<CustomerAnalyticsModel?>(null);
  RxBool isLoading = false.obs;
  RxString selectedPeriod = '30'.obs; // '7', '30', '90', '365', 'all'

  @override
  void onInit() {
    super.onInit();
    loadAnalytics();
  }

  /// Load analytics data from API
  Future<void> loadAnalytics({String? period}) async {
    try {
      isLoading.value = true;
      final periodValue = period ?? selectedPeriod.value;
      
      // Calculate date range based on period
      DateTime endDate = DateTime.now();
      DateTime startDate;
      
      switch (periodValue) {
        case '7':
          startDate = endDate.subtract(const Duration(days: 7));
          break;
        case '30':
          startDate = endDate.subtract(const Duration(days: 30));
          break;
        case '90':
          startDate = endDate.subtract(const Duration(days: 90));
          break;
        case '365':
          startDate = endDate.subtract(const Duration(days: 365));
          break;
        case 'all':
        default:
          startDate = DateTime(2020, 1, 1); // Very old date for "all time"
          break;
      }

      final queryParams = <String, String>{
        'start_date': startDate.toIso8601String().split('T')[0],
        'end_date': endDate.toIso8601String().split('T')[0],
      };

      final response = await _apiService.get<CustomerAnalyticsModel>(
        '/mobile/customer/analytics',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          return CustomerAnalyticsModel.fromJson(data as Map<String, dynamic>);
        },
      );

      if (response.success && response.data != null) {
        analyticsData.value = response.data;
        selectedPeriod.value = periodValue;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to load analytics');
        analyticsData.value = null;
      }
    } catch (e) {
      log('Error loading analytics: $e');
      ShowToastDialog.showToast('Failed to load analytics');
      analyticsData.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Change period filter
  void changePeriod(String period) {
    loadAnalytics(period: period);
  }

  String getPeriodLabel(String period) {
    switch (period) {
      case '7':
        return 'Last 7 Days';
      case '30':
        return 'Last 30 Days';
      case '90':
        return 'Last 90 Days';
      case '365':
        return 'Last Year';
      case 'all':
        return 'All Time';
      default:
        return 'Last 30 Days';
    }
  }
  
  /// Export analytics report as PDF/text
  Future<void> exportReport() async {
    try {
      ShowToastDialog.showLoader('Generating report...');
      
      // Generate report text
      final report = StringBuffer();
      report.writeln('Ride Analytics Report');
      report.writeln('Period: ${getPeriodLabel(selectedPeriod.value)}');
      report.writeln('Generated: ${DateTime.now().toString().split('.')[0]}');
      report.writeln('');
      
      if (analyticsData.value?.summary != null) {
        final summary = analyticsData.value!.summary!;
        report.writeln('SUMMARY:');
        report.writeln('Total Rides: ${summary.totalRides}');
        report.writeln('Completed Rides: ${summary.completedRides}');
        report.writeln('Total Spent: ${summary.totalSpent}');
        report.writeln('Average Fare: ${summary.averageFare}');
        if (summary.lifetimeValue != null) {
          report.writeln('Lifetime Value: ${summary.lifetimeValue}');
        }
        report.writeln('');
      }
      
      // Add frequent routes if available
      if (analyticsData.value?.frequentRoutes != null && analyticsData.value!.frequentRoutes!.isNotEmpty) {
        report.writeln('FREQUENT ROUTES:');
        for (var route in analyticsData.value!.frequentRoutes!) {
          report.writeln('${route['source']} → ${route['destination']}: ${route['count']} rides');
        }
        report.writeln('');
      }
      
      // Add savings tips
      report.writeln('SAVINGS TIPS:');
      if (analyticsData.value?.summary != null) {
        final avgFare = analyticsData.value!.summary!.averageFare;
        if (avgFare > 50) {
          report.writeln('• Consider using ride passes for frequent routes to save up to 20%');
        }
        if (analyticsData.value!.summary!.totalRides > 10) {
          report.writeln('• Book rides during off-peak hours to avoid surge pricing');
        }
        report.writeln('• Use wallet payments to get cashback rewards');
      }
      
      ShowToastDialog.closeLoader();
      
      // Share the report
      await _shareReport(report.toString());
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast('Failed to export report: $e');
    }
  }
  
  Future<void> _shareReport(String report) async {
    try {
      // Use share_plus package to share the report
      // For now, show in a dialog
      Get.dialog(
        AlertDialog(
          title: const Text('Analytics Report'),
          content: SingleChildScrollView(
            child: Text(report),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      ShowToastDialog.showToast('Failed to share report');
    }
  }
}

