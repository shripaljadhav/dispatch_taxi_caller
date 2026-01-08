import 'package:driver/controller/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ActiveOrderController extends GetxController {
  HomeController homeController = Get.put(HomeController());
  TextEditingController? _otpController;
  
  TextEditingController get otpController {
    if (_otpController == null || !_otpController!.hasListeners) {
      _otpController?.dispose();
      _otpController = TextEditingController();
    }
    return _otpController!;
  }
  
  @override
  void onClose() {
    _otpController?.dispose();
    _otpController = null;
    super.onClose();
  }
}
