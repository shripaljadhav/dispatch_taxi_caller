import 'dart:developer';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class SecuritySettingsController extends GetxController {
  final ApiService _apiService = ApiService.instance;

  RxBool isLoading = false.obs;
  RxBool twoFactorEnabled = false.obs;
  RxBool rideOtpEnabled = true.obs;
  RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  /// Load security settings from API
  Future<void> loadSettings() async {
    try {
      isLoading.value = true;
      
      // Try to get customer profile which includes 2FA settings
      // Note: This will be enhanced when customer profile endpoint includes these fields
      // For now, we use default values and update them when user toggles
      
      // Default values are set in the controller initialization
      // They will be updated when user toggles settings
    } catch (e) {
      log('Error loading security settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggle two-factor authentication
  Future<void> toggleTwoFactor(bool value) async {
    try {
      isSaving.value = true;
      twoFactorEnabled.value = value;

      final response = await _apiService.put<Map<String, dynamic>>(
        '/mobile/settings/2fa',
        body: {
          'two_factor_enabled': value,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast(
          value ? '2FA enabled successfully'.tr : '2FA disabled successfully'.tr,
        );
      } else {
        // Revert on failure
        twoFactorEnabled.value = !value;
        ShowToastDialog.showToast(response.message ?? 'Failed to update 2FA settings');
      }
    } catch (e) {
      log('Error toggling 2FA: $e');
      // Revert on error
      twoFactorEnabled.value = !value;
      ShowToastDialog.showToast('Failed to update 2FA settings');
    } finally {
      isSaving.value = false;
    }
  }

  /// Toggle ride OTP verification
  Future<void> toggleRideOtp(bool value) async {
    try {
      isSaving.value = true;
      rideOtpEnabled.value = value;

      final response = await _apiService.put<Map<String, dynamic>>(
        '/mobile/settings/2fa',
        body: {
          'ride_otp_enabled': value,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast(
          value ? 'Ride OTP enabled successfully'.tr : 'Ride OTP disabled successfully'.tr,
        );
      } else {
        // Revert on failure
        rideOtpEnabled.value = !value;
        ShowToastDialog.showToast(response.message ?? 'Failed to update ride OTP settings');
      }
    } catch (e) {
      log('Error toggling ride OTP: $e');
      // Revert on error
      rideOtpEnabled.value = !value;
      ShowToastDialog.showToast('Failed to update ride OTP settings');
    } finally {
      isSaving.value = false;
    }
  }
}

