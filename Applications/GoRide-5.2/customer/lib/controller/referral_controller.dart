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
      // Load referral code from API - use mobile/referrals/my-code endpoint
      final response = await ApiService.instance.get('/mobile/referrals/my-code', requireAuth: true);
      if (response.success && response.data != null) {
        // Map the API response to ReferralModel format
        final data = response.data as Map<String, dynamic>;
        referralModel.value = ReferralModel(
          referralCode: data['code']?.toString(),
          referralAmount: data['total_earnings']?.toString() ?? '0',
        );
      }
    } catch (e) {
      debugPrint('❌ [ReferralController] Error loading referral: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
