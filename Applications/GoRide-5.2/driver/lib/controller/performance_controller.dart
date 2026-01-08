import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/api/performance_api_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:get/get.dart';

class PerformanceController extends GetxController {
  Rx<PerformanceApiModel?> performanceData = Rx<PerformanceApiModel?>(null);
  RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadPerformance();
  }

  /// Load performance metrics from API
  Future<void> loadPerformance() async {
    try {
      isLoading.value = true;
      final apiService = ApiService.instance;

      final response = await apiService.get<PerformanceApiModel>(
        '/mobile/driver/performance',
        requireAuth: true,
        parser: (data) {
          return PerformanceApiModel.fromJson(data as Map<String, dynamic>);
        },
      );

      if (response.success && response.data != null) {
        performanceData.value = response.data;
      } else {
        performanceData.value = null;
      }
    } catch (e) {
      log('Error loading performance: $e');
      ShowToastDialog.showToast('Failed to load performance metrics');
      performanceData.value = null;
    } finally {
      isLoading.value = false;
    }
  }
}

