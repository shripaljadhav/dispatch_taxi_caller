import 'dart:async';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/login_controller.dart';
import 'package:customer/ui/auth_screen/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OtpController extends GetxController {
  Rx<TextEditingController> otpController = TextEditingController().obs;

  RxString countryCode = "".obs;
  RxString phoneNumber = "".obs;
  RxString verificationId = "".obs;
  
  // Resend OTP countdown
  RxInt resendCountdown = 60.obs;
  RxBool canResend = false.obs;
  Timer? countdownTimer;

  @override
  void onInit() {
    getArgument();
    startCountdown();
    super.onInit();
  }

  @override
  void onClose() {
    countdownTimer?.cancel();
    super.onClose();
  }

  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      countryCode.value = argumentData['countryCode'];
      phoneNumber.value = argumentData['phoneNumber'];
      verificationId.value = argumentData['verificationId'];
    }
    update();
  }

  void startCountdown() {
    canResend.value = false;
    resendCountdown.value = 60;
    countdownTimer?.cancel();
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown.value > 0) {
        resendCountdown.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  Future<void> resendOTP() async {
    if (!canResend.value) return;
    
    ShowToastDialog.showLoader("Sending OTP".tr);
    try {
      final loginController = Get.find<LoginController>();
      await loginController.sendCode();
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("OTP sent successfully".tr);
      startCountdown();
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Failed to resend OTP".tr);
    }
  }

  void changePhoneNumber() {
    Get.offAll(const LoginScreen());
  }
}
