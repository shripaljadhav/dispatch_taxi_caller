import 'dart:developer';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/scheduled_ride_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ScheduledRidesController extends GetxController {
  RxList<ScheduledRideModel> scheduledRides = <ScheduledRideModel>[].obs;
  RxBool isLoading = true.obs;
  RxString selectedStatus = 'scheduled'.obs; // 'scheduled', 'all', 'completed', 'cancelled'

  @override
  void onInit() {
    super.onInit();
    loadScheduledRides();
  }

  /// Load scheduled rides from API
  Future<void> loadScheduledRides({String? status}) async {
    try {
      isLoading.value = true;
      final apiService = ApiService.instance;
      final queryParams = <String, String>{};
      if (status != null) {
        queryParams['status'] = status;
      } else if (selectedStatus.value != 'all') {
        queryParams['status'] = selectedStatus.value;
      }

      final response = await apiService.get<List<dynamic>>(
        '/mobile/rides/scheduled',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((item) {
              return ScheduledRideModel.fromJson(item as Map<String, dynamic>);
            }).toList();
          }
          return <ScheduledRideModel>[];
        },
      );

      if (response.success && response.data != null) {
        scheduledRides.value = (response.data! as List).map((item) => ScheduledRideModel.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        scheduledRides.value = [];
      }
    } catch (e) {
      log('Error loading scheduled rides: $e');
      ShowToastDialog.showToast('Failed to load scheduled rides');
      scheduledRides.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Create a new scheduled ride
  Future<bool> createScheduledRide(ScheduledRideModel ride) async {
    try {
      final apiService = ApiService.instance;
      final response = await apiService.post<ScheduledRideModel>(
        '/mobile/rides/schedule',
        body: ride.toApiRequest(),
        requireAuth: true,
        parser: (data) {
          return ScheduledRideModel.fromJson(data as Map<String, dynamic>);
        },
      );

      if (response.success) {
        ShowToastDialog.showToast('Ride scheduled successfully');
        await loadScheduledRides();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to schedule ride');
        return false;
      }
    } catch (e) {
      log('Error creating scheduled ride: $e');
      ShowToastDialog.showToast('Failed to schedule ride');
      return false;
    }
  }

  /// Cancel a scheduled ride
  Future<bool> cancelScheduledRide(int id) async {
    try {
      // Note: Backend may need a cancel endpoint
      // For now, we'll use a PUT to update status
      final apiService = ApiService.instance;
      final response = await apiService.put<ScheduledRideModel>(
        '/mobile/rides/scheduled/$id/cancel',
        body: {'status': 'cancelled'},
        requireAuth: true,
        parser: (data) {
          return ScheduledRideModel.fromJson(data as Map<String, dynamic>);
        },
      );

      if (response.success) {
        ShowToastDialog.showToast('Ride cancelled successfully');
        await loadScheduledRides();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to cancel ride');
        return false;
      }
    } catch (e) {
      log('Error cancelling scheduled ride: $e');
      ShowToastDialog.showToast('Failed to cancel ride');
      return false;
    }
  }

  /// Get upcoming scheduled rides
  List<ScheduledRideModel> getUpcomingRides() {
    return scheduledRides.where((ride) => ride.isUpcoming).toList()
      ..sort((a, b) {
        if (a.scheduledTime == null || b.scheduledTime == null) return 0;
        try {
          return DateTime.parse(a.scheduledTime!)
              .compareTo(DateTime.parse(b.scheduledTime!));
        } catch (e) {
          return 0;
        }
      });
  }

  /// Get next scheduled ride
  ScheduledRideModel? getNextScheduledRide() {
    final upcoming = getUpcomingRides();
    return upcoming.isNotEmpty ? upcoming.first : null;
  }

  /// Filter rides by status
  void filterByStatus(String status) {
    selectedStatus.value = status;
    loadScheduledRides(status: status);
  }
}

