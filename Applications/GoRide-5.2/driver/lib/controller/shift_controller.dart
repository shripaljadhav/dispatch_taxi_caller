import 'dart:async';
import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/services/api_service.dart';
import 'package:get/get.dart';

class ShiftController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isShiftActive = false.obs;
  RxBool isOnBreak = false.obs;
  RxString currentShiftId = ''.obs;
  RxString breakStartTime = ''.obs;
  RxString shiftStartTime = ''.obs;
  RxList<Map<String, dynamic>> shiftHistory = <Map<String, dynamic>>[].obs;
  
  // Shift statistics
  RxInt currentRides = 0.obs;
  RxDouble currentEarnings = 0.0.obs;
  RxInt durationMinutes = 0.obs;
  RxInt workingMinutes = 0.obs;
  RxInt totalBreakMinutes = 0.obs;
  
  // Timer for real-time updates
  Timer? _shiftTimer;

  @override
  void onInit() {
    super.onInit();
    checkCurrentShift();
    loadShiftHistory();
  }

  /// Check if there's an active shift
  Future<void> checkCurrentShift() async {
    try {
      final apiService = ApiService.instance;
      final response = await apiService.get<Map<String, dynamic>>(
        '/mobile/driver/shift/current',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final data = response.data!;
        isShiftActive.value = data['is_active'] ?? false;
        isOnBreak.value = data['is_on_break'] ?? false;
        currentShiftId.value = data['id']?.toString() ?? '';
        shiftStartTime.value = data['start_time']?.toString() ?? data['started_at']?.toString() ?? '';
        breakStartTime.value = data['break_start']?.toString() ?? data['break_started_at']?.toString() ?? '';
        
        // Update statistics
        currentRides.value = data['current_rides'] ?? 0;
        currentEarnings.value = (data['current_earnings'] ?? 0.0).toDouble();
        durationMinutes.value = data['duration_minutes'] ?? 0;
        workingMinutes.value = data['working_minutes'] ?? 0;
        totalBreakMinutes.value = data['total_break_minutes'] ?? 0;
        
        // Start timer if shift is active
        if (isShiftActive.value) {
          _startShiftTimer();
        } else {
          _stopShiftTimer();
        }
      }
    } catch (e) {
      log('Error checking current shift: $e');
    }
  }

  /// Start a new shift
  Future<bool> startShift() async {
    try {
      isLoading.value = true;
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/shift/start',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast('Shift started'.tr);
        await checkCurrentShift();
        _startShiftTimer();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to start shift'.tr);
        return false;
      }
    } catch (e) {
      log('Error starting shift: $e');
      ShowToastDialog.showToast('Failed to start shift'.tr);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// End current shift
  Future<bool> endShift() async {
    try {
      isLoading.value = true;
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/shift/end',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast('Shift ended'.tr);
        isShiftActive.value = false;
        isOnBreak.value = false;
        _stopShiftTimer();
        // Reset statistics
        currentRides.value = 0;
        currentEarnings.value = 0.0;
        durationMinutes.value = 0;
        workingMinutes.value = 0;
        totalBreakMinutes.value = 0;
        await loadShiftHistory();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to end shift'.tr);
        return false;
      }
    } catch (e) {
      log('Error ending shift: $e');
      ShowToastDialog.showToast('Failed to end shift'.tr);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Start break
  Future<bool> startBreak() async {
    try {
      isLoading.value = true;
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/shift/break/start',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast('Break started'.tr);
        await checkCurrentShift();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to start break'.tr);
        return false;
      }
    } catch (e) {
      log('Error starting break: $e');
      ShowToastDialog.showToast('Failed to start break'.tr);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// End break
  Future<bool> endBreak() async {
    try {
      isLoading.value = true;
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/shift/break/end',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast('Break ended'.tr);
        await checkCurrentShift();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to end break'.tr);
        return false;
      }
    } catch (e) {
      log('Error ending break: $e');
      ShowToastDialog.showToast('Failed to end break'.tr);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Load shift history
  Future<void> loadShiftHistory() async {
    try {
      final apiService = ApiService.instance;
      final response = await apiService.get<List<Map<String, dynamic>>>(
        '/mobile/driver/shift/shifts',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((item) => item as Map<String, dynamic>).toList();
          }
          return <Map<String, dynamic>>[];
        },
      );

      if (response.success && response.data != null) {
        shiftHistory.value = response.data!;
      }
    } catch (e) {
      log('Error loading shift history: $e');
    }
  }

  /// Start shift timer for real-time updates
  void _startShiftTimer() {
    _stopShiftTimer(); // Stop any existing timer
    _shiftTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (isShiftActive.value) {
        checkCurrentShift();
      } else {
        _stopShiftTimer();
      }
    });
  }

  /// Stop shift timer
  void _stopShiftTimer() {
    _shiftTimer?.cancel();
    _shiftTimer = null;
  }

  @override
  void onClose() {
    _stopShiftTimer();
    super.onClose();
  }

  /// Format duration as HH:MM:SS
  String formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  /// Get formatted shift duration
  String getFormattedDuration() {
    if (!isShiftActive.value || shiftStartTime.value.isEmpty) {
      return '00:00';
    }
    try {
      final start = DateTime.parse(shiftStartTime.value);
      final now = DateTime.now();
      final diff = now.difference(start);
      final totalMinutes = diff.inMinutes - totalBreakMinutes.value;
      return formatDuration(totalMinutes);
    } catch (e) {
      return '00:00';
    }
  }
}

