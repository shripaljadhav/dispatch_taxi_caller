import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  // API Repository (replaces FireStoreUtils)
  final ApiRepository _api = ApiRepository();
  
  RxBool isLoading = true.obs;
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;

  Rx<TextEditingController> fullNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  RxString countryCode = "+1".obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getData();
    super.onInit();
  }

  getData() async {
    // Load driver profile from API
    final driver = await _api.getCurrentDriver();
    if (driver != null) {
      driverModel.value = driver;
      
      phoneNumberController.value.text = driverModel.value.phoneNumber.toString();
      countryCode.value = driverModel.value.countryCode.toString();
      // Only set email if it's not null and is a valid email
      final email = driverModel.value.email;
      emailController.value.text = (email != null && email.isNotEmpty && email != 'null') ? email : '';
      fullNameController.value.text = driverModel.value.fullName.toString();
      profileImage.value = driverModel.value.profilePic ?? '';
      isLoading.value = false;
    }
  }

  final ImagePicker _imagePicker = ImagePicker();
  RxString profileImage = "".obs;

  Future pickFile({required ImageSource source}) async {
    try {
      XFile? image = await _imagePicker.pickImage(source: source);
      if (image == null) return;
      Get.back();
      profileImage.value = image.path;
    } on PlatformException catch (e) {
      ShowToastDialog.showToast("Failed to Pick : \n $e");
    }
  }

}
