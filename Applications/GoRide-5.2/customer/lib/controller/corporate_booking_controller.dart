import 'dart:developer';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/corporate_booking_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:get/get.dart';

class CorporateBookingController extends GetxController {
  final ApiService _apiService = ApiService.instance;

  RxBool hasCorporateAccess = false.obs;
  RxList<CorporateDepartmentModel> departments = <CorporateDepartmentModel>[].obs;
  Rx<CorporateDepartmentModel?> selectedDepartment = Rx<CorporateDepartmentModel?>(null);
  RxBool isLoading = false.obs;
  RxList<CorporateBookingModel> bookings = <CorporateBookingModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    checkCorporateAccess();
  }

  /// Check if customer has corporate access
  Future<void> checkCorporateAccess() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get<Map<String, dynamic>>(
        '/mobile/corporate/check',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        hasCorporateAccess.value = response.data!['has_corporate_access'] == true || response.data!['has_access'] == true;
        if (hasCorporateAccess.value) {
          await loadDepartments();
          await loadBookings();
        }
      }
    } catch (e) {
      log('Error checking corporate access: $e');
      ShowToastDialog.showToast('Failed to check corporate access');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load corporate departments
  Future<void> loadDepartments() async {
    try {
      final response = await _apiService.get<List<CorporateDepartmentModel>>(
        '/mobile/corporate/departments',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((e) => CorporateDepartmentModel.fromJson(e as Map<String, dynamic>)).toList();
          }
          return <CorporateDepartmentModel>[];
        },
      );

      if (response.success && response.data != null) {
        departments.value = response.data!;
      }
    } catch (e) {
      log('Error loading departments: $e');
      ShowToastDialog.showToast('Failed to load departments');
    }
  }

  /// Create corporate booking
  Future<CorporateBookingModel?> createBooking({
    required String orderId,
    required int departmentId,
  }) async {
    try {
      ShowToastDialog.showLoader('Creating corporate booking...');
      final response = await _apiService.post<CorporateBookingModel>(
        '/mobile/corporate/bookings',
        body: {
          'order_id': orderId,
          'department_id': departmentId,
        },
        requireAuth: true,
        parser: (data) => CorporateBookingModel.fromJson(data as Map<String, dynamic>),
      );

      ShowToastDialog.closeLoader();

      if (response.success && response.data != null) {
        ShowToastDialog.showToast('Corporate booking created. Waiting for approval.');
        await loadBookings();
        return response.data;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to create corporate booking');
        return null;
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      log('Error creating corporate booking: $e');
      ShowToastDialog.showToast('Failed to create corporate booking');
      return null;
    }
  }

  /// Get approval status for a booking
  Future<void> getApprovalStatus(String bookingId) async {
    try {
      final response = await _apiService.get<CorporateBookingModel>(
        '/mobile/corporate/bookings/$bookingId/approval',
        requireAuth: true,
        parser: (data) => CorporateBookingModel.fromJson(data as Map<String, dynamic>),
      );

      if (response.success && response.data != null) {
        // Update local booking
        final index = bookings.indexWhere((b) => b.id == response.data!.id);
        if (index != -1) {
          bookings[index] = response.data!;
        }
      }
    } catch (e) {
      log('Error getting approval status: $e');
    }
  }

  /// Load corporate bookings
  Future<void> loadBookings() async {
    try {
      final response = await _apiService.get<List<CorporateBookingModel>>(
        '/mobile/corporate/bookings',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((e) => CorporateBookingModel.fromJson(e as Map<String, dynamic>)).toList();
          }
          return <CorporateBookingModel>[];
        },
      );

      if (response.success && response.data != null) {
        bookings.value = response.data!;
      }
    } catch (e) {
      log('Error loading bookings: $e');
    }
  }

  /// Select department
  void selectDepartment(CorporateDepartmentModel? department) {
    selectedDepartment.value = department;
  }
}

