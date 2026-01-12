import 'dart:async';
import 'dart:developer';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/api/driver_api_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Controller for managing driver profile state
/// Uses API only, no Firebase dependencies
class DriverProfileController extends GetxController {
  final ApiService _apiService = ApiService.instance;
  
  Rx<DriverUserModel?> driverProfile = Rx<DriverUserModel?>(null);
  RxBool isLoading = true.obs;
  RxBool isRefreshing = false.obs;
  // Separate observable for isOnline to ensure reactive updates
  RxBool isOnlineStatus = false.obs;
  
  Timer? _pollingTimer;
  static const Duration _pollingInterval = Duration(seconds: 10); // Poll every 10 seconds
  
  // Flag to prevent concurrent profile loads
  bool _isLoadingProfile = false;

  @override
  void onInit() {
    super.onInit();
    loadDriverProfile();
    // Start polling for profile updates
    _startPolling();
  }

  @override
  void onClose() {
    _stopPolling();
    super.onClose();
  }

  /// Load driver profile from API
  Future<void> loadDriverProfile({bool showLoading = true}) async {
    // Prevent concurrent loads
    if (_isLoadingProfile) {
      debugPrint('⏭️ [DriverProfileController] Profile load already in progress, skipping...');
      return;
    }
    
    try {
      _isLoadingProfile = true;
      
      if (showLoading) {
        isLoading.value = true;
      } else {
        isRefreshing.value = true;
      }

      final driverId = await _apiService.getUserId();
      if (driverId == null || driverId.isEmpty) {
        debugPrint('❌ [DriverProfileController] No driver ID found');
        driverProfile.value = null;
        return;
      }

      // Try mobile endpoint first, fallback to drivers endpoint if needed
      var response = await _apiService.get<Map<String, dynamic>>(
        '/mobile/driver/profile',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      // If mobile endpoint doesn't have reviews data, try the full driver endpoint
      if (response.success && response.data != null) {
        final mobileData = response.data!;
        // Check if reviewsCount/reviewsSum are missing
        if (!mobileData.containsKey('reviewsCount') && 
            !mobileData.containsKey('reviewsCount') &&
            !mobileData.containsKey('reviews_count') &&
            !mobileData.containsKey('reviews_sum')) {
          // Fetch from full driver endpoint to get reviews data
          final driverResponse = await _apiService.get<DriverUserModel?>(
            '/drivers/$driverId',
            requireAuth: true,
            parser: (data) {
              try {
                final apiModel = DriverApiModel.fromJson(data as Map<String, dynamic>);
                return apiModel.toDriverUserModel();
              } catch (e) {
                return null;
              }
            },
          );
          
          if (driverResponse.success && driverResponse.data != null) {
            // Merge reviews data from full endpoint into mobile endpoint data
            final fullDriver = driverResponse.data!;
            mobileData['reviewsCount'] = fullDriver.reviewsCount;
            mobileData['reviewsSum'] = fullDriver.reviewsSum;
          }
        }
        
        try {
          final driverModel = DriverUserModel.fromJson(mobileData);
          driverProfile.value = driverModel;
          // Sync isOnlineStatus with driverProfile
          isOnlineStatus.value = driverModel.isOnline == true;
          debugPrint('✅ [DriverProfileController] Driver profile loaded: ${driverModel.fullName}');
          debugPrint('🔵 [DriverProfileController] Rating: ${driverModel.reviewsCount != null && driverModel.reviewsCount != "0" ? (double.tryParse(driverModel.reviewsSum ?? "0")! / double.tryParse(driverModel.reviewsCount ?? "1")!) : "N/A"}');
          debugPrint('🔵 [DriverProfileController] isOnlineStatus synced: ${isOnlineStatus.value}');
        } catch (e) {
          log('Error parsing driver profile: $e');
          debugPrint('⚠️ [DriverProfileController] Failed to parse profile: $e');
          driverProfile.value = null;
          isOnlineStatus.value = false;
        }
      } else {
        debugPrint('⚠️ [DriverProfileController] Failed to load profile: ${response.message}');
        driverProfile.value = null;
        isOnlineStatus.value = false;
      }
    } catch (e) {
      log('❌ [DriverProfileController] Error loading driver profile: $e');
      driverProfile.value = null;
    } finally {
      _isLoadingProfile = false;
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  /// Update online status via API
  Future<bool> updateOnlineStatus(bool isOnline) async {
    debugPrint('🟡 [DriverProfileController] updateOnlineStatus called: isOnline=$isOnline');
    debugPrint('🟡 [DriverProfileController] Current isOnlineStatus.value: ${isOnlineStatus.value}');
    debugPrint('🟡 [DriverProfileController] Current driverProfile.value?.isOnline: ${driverProfile.value?.isOnline}');
    
    try {
      debugPrint('🟡 [DriverProfileController] Making API call...');
      final response = await _apiService.put<Map<String, dynamic>>(
        '/mobile/driver/online-status',
        body: {'is_online': isOnline},
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      debugPrint('🟡 [DriverProfileController] API response received: success=${response.success}');
      
      if (response.success && response.data != null) {
        // Update observable directly for immediate UI update
        final updatedStatus = response.data!['is_online'] as bool? ?? isOnline;
        debugPrint('🟡 [DriverProfileController] Updated status from API: $updatedStatus');
        
        // Update the separate isOnlineStatus observable IMMEDIATELY
        final oldValue = isOnlineStatus.value;
        debugPrint('🟡 [DriverProfileController] Updating isOnlineStatus.value from $oldValue to $updatedStatus');
        
        // Only update if value actually changed (no need to force toggle)
        if (oldValue != updatedStatus) {
          isOnlineStatus.value = updatedStatus;
          debugPrint('🟡 [DriverProfileController] isOnlineStatus.value updated: ${isOnlineStatus.value}');
        } else {
          debugPrint('🟡 [DriverProfileController] Value unchanged ($oldValue), skipping update');
        }
        
        // Also update driverProfile if it exists
        if (driverProfile.value != null) {
          debugPrint('🟡 [DriverProfileController] Updating driverProfile.value.isOnline...');
          // Create a new instance with updated isOnline to trigger GetX notification
          final current = driverProfile.value!;
          final updatedDriver = DriverUserModel(
            phoneNumber: current.phoneNumber,
            loginType: current.loginType,
            countryCode: current.countryCode,
            profilePic: current.profilePic,
            documentVerification: current.documentVerification,
            fullName: current.fullName,
            isOnline: updatedStatus, // Updated value
            id: current.id,
            serviceId: current.serviceId,
            fcmToken: current.fcmToken,
            email: current.email,
            location: current.location,
            vehicleInformation: current.vehicleInformation,
            reviewsCount: current.reviewsCount,
            reviewsSum: current.reviewsSum,
            rotation: current.rotation,
            position: current.position,
            walletAmount: current.walletAmount,
            createdAt: current.createdAt,
            zoneIds: current.zoneIds,
            subscriptionTotalOrders: current.subscriptionTotalOrders,
            subscriptionPlanId: current.subscriptionPlanId,
            subscriptionExpiryDate: current.subscriptionExpiryDate,
            subscriptionPlan: current.subscriptionPlan,
          );
          // Assign new instance to trigger GetX rebuild
          driverProfile.value = updatedDriver;
          debugPrint('🟡 [DriverProfileController] driverProfile.value updated, new isOnline: ${driverProfile.value?.isOnline}');
        }
        
        // Force update to trigger GetX rebuild
        debugPrint('🟡 [DriverProfileController] Calling update() to trigger GetX rebuild...');
        update();
        debugPrint('✅ [DriverProfileController] UI update triggered: isOnline=$updatedStatus');
        
        // Don't reload profile immediately - it overwrites the immediate update
        // Instead, reload after a short delay to ensure API has updated
        debugPrint('🟡 [DriverProfileController] Scheduling profile reload in 500ms...');
        Future.delayed(const Duration(milliseconds: 500), () async {
          await loadDriverProfile(showLoading: false);
          // Only sync if the API value matches what we set (to avoid race conditions)
          if (driverProfile.value != null && driverProfile.value!.isOnline == updatedStatus) {
            isOnlineStatus.value = driverProfile.value!.isOnline == true;
            debugPrint('🟡 [DriverProfileController] Profile reloaded, isOnlineStatus synced: ${isOnlineStatus.value}');
          } else {
            debugPrint('🟡 [DriverProfileController] Profile reloaded, but API value differs, keeping current isOnlineStatus');
          }
        });
        debugPrint('✅ [DriverProfileController] Online status updated: $isOnline');
        debugPrint('✅ [DriverProfileController] Final isOnlineStatus.value: ${isOnlineStatus.value}');
        return true;
      } else {
        debugPrint('❌ [DriverProfileController] Failed to update online status: ${response.message}');
        return false;
      }
    } catch (e) {
      log('❌ [DriverProfileController] Error updating online status: $e');
      debugPrint('❌ [DriverProfileController] Exception: $e');
      return false;
    }
  }

  /// Start polling for profile updates
  void _startPolling() {
    _stopPolling(); // Stop any existing timer
    _pollingTimer = Timer.periodic(_pollingInterval, (_) {
      // Only poll if not currently loading and not refreshing
      if (!isLoading.value && !isRefreshing.value) {
        // Check if there's already a pending request
        if (!_isLoadingProfile) {
          loadDriverProfile(showLoading: false);
        }
      }
    });
  }

  /// Stop polling
  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  /// Refresh profile manually
  @override
  Future<void> refresh() async {
    await loadDriverProfile(showLoading: false);
  }
}

