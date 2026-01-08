import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/api/earnings_api_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:get/get.dart';

class EarningsController extends GetxController {
  Rx<EarningsApiModel?> earningsData = Rx<EarningsApiModel?>(null);
  RxBool isLoading = true.obs;
  RxString selectedPeriod = 'month'.obs; // 'day', 'week', 'month', 'year', 'all'
  bool _isLoading = false; // Flag to prevent multiple simultaneous calls
  bool _dayEarningsRequested = false; // Flag to track if day earnings have been requested

  @override
  void onInit() {
    super.onInit();
    loadEarnings();
  }

  /// Load earnings data from API
  Future<void> loadEarnings({String? period}) async {
    final actualPeriod = period ?? selectedPeriod.value;
    
    // Prevent multiple simultaneous calls
    if (_isLoading) {
      return;
    }
    
    // If requesting day earnings and already requested, skip
    if (actualPeriod == 'day' && _dayEarningsRequested && earningsData.value != null && selectedPeriod.value == 'day') {
      return;
    }
    
    try {
      _isLoading = true;
      isLoading.value = true;
      
      // Mark day earnings as requested if loading day period
      if (actualPeriod == 'day') {
        _dayEarningsRequested = true;
      }
      
      final apiService = ApiService.instance;
      final queryParams = <String, String>{
        'period': actualPeriod,
      };

      final response = await apiService.get<EarningsApiModel>(
        '/mobile/driver/earnings',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          return EarningsApiModel.fromJson(data as Map<String, dynamic>);
        },
      );

      if (response.success && response.data != null) {
        earningsData.value = response.data;
        // Update selected period if a specific period was requested
        if (period != null) {
          selectedPeriod.value = period;
        }
      } else {
        earningsData.value = null;
      }
    } catch (e) {
      log('Error loading earnings: $e');
      ShowToastDialog.showToast('Failed to load earnings');
      earningsData.value = null;
    } finally {
      isLoading.value = false;
      _isLoading = false;
    }
  }

  /// Change period filter
  void changePeriod(String period) {
    selectedPeriod.value = period;
    loadEarnings(period: period);
  }

  /// Get today's earnings summary
  EarningsSummary? getTodayEarnings() {
    if (earningsData.value?.summary != null && selectedPeriod.value == 'day') {
      return earningsData.value!.summary;
    }
    return null;
  }
}

