import 'package:customer/model/referral_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReferralController extends GetxController {
  @override
  void onInit() {
    // TODO: implement onInit
    getReferralCode();
    super.onInit();
  }

  Rx<ReferralModel> referralModel = ReferralModel().obs;
  RxBool isLoading = true.obs;

  getReferralCode() async {
    try {
      // Load referral settings from API
      final response = await ApiService.instance.get('/settings/referral', requireAuth: false);
      if (response.success && response.data != null) {
        referralModel.value = ReferralModel.fromJson(response.data as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('❌ [ReferralController] Error loading referral: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
