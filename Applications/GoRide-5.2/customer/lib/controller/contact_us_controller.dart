import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ContactUsController extends GetxController {
  RxBool isLoading = true.obs;

  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> feedbackController = TextEditingController().obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getContactUsInformation();
    super.onInit();
  }

  RxString email = "".obs;
  RxString phone = "".obs;
  RxString address = "".obs;
  RxString subject = "".obs;

  getContactUsInformation() async {
    try {
      // Load contact us information from API
      final response = await ApiService.instance.get('/settings/contact-us', requireAuth: false);
      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        email.value = data["email"] ?? "";
        phone.value = data["phone"] ?? "";
        address.value = data["address"] ?? "";
        subject.value = data["subject"] ?? "";
      }
    } catch (e) {
      debugPrint('❌ [ContactUsController] Error loading contact info: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
