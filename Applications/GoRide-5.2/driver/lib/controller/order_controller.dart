import 'package:driver/model/payment_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderController extends GetxController {
  @override
  void onInit() {
    // TODO: implement onInit\
    getPayment();
    super.onInit();
  }

  Rx<PaymentModel> paymentModel = PaymentModel().obs;
  RxBool isLoading = true.obs;

  getPayment() async {
    try {
      // Load payment methods from API
      final response = await ApiService.instance.get('/payment-methods', requireAuth: false);
      if (response.success && response.data != null) {
        paymentModel.value = PaymentModel.fromJson(response.data as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('❌ [OrderController] Error loading payment data: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
