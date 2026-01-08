import 'dart:developer';
import 'dart:io';

import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class InformationController extends GetxController {
  Rx<TextEditingController> fullNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> referralCodeController = TextEditingController().obs;
  RxString countryCode = "+1".obs;
  RxString loginType = "".obs;
  RxBool termsAccepted = false.obs;
  
  // Profile picture
  final ImagePicker _imagePicker = ImagePicker();
  RxString profileImagePath = "".obs;
  RxString profileImageUrl = "".obs;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  Rx<UserModel> userModel = UserModel().obs;

  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      userModel.value = argumentData['userModel'];
      loginType.value = userModel.value.loginType.toString();
      if (loginType.value == Constant.phoneLoginType) {
        phoneNumberController.value.text = userModel.value.phoneNumber.toString();
        countryCode.value = userModel.value.countryCode.toString();
      } else {
        emailController.value.text = userModel.value.email.toString();
        fullNameController.value.text = userModel.value.fullName.toString();
        if (userModel.value.profilePic != null && userModel.value.profilePic!.isNotEmpty) {
          profileImageUrl.value = userModel.value.profilePic!;
        }
      }
      log("------->${loginType.value}");
    }
    update();
  }

  Future<void> pickProfileImage({ImageSource source = ImageSource.gallery}) async {
    try {
      XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      if (image != null) {
        profileImagePath.value = image.path;
        // Upload to Firebase Storage
        await uploadProfileImage(File(image.path));
      }
    } on PlatformException catch (e) {
      ShowToastDialog.showToast("Failed to pick image: $e");
    }
  }

  Future<void> uploadProfileImage(File imageFile) async {
    ShowToastDialog.showLoader("Uploading image...".tr);
    try {
      // Upload image via API (multipart/form-data)
      final api = ApiRepository();
      final url = await api.uploadProfileImage(imageFile);
      if (url != null && url.isNotEmpty) {
        profileImageUrl.value = url;
        ShowToastDialog.closeLoader();
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Failed to upload image".tr);
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Failed to upload image: $e");
    }
  }

  void showImageSourceDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Select Image Source'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text('Gallery'.tr),
              onTap: () {
                Get.back();
                pickProfileImage(source: ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text('Camera'.tr),
              onTap: () {
                Get.back();
                pickProfileImage(source: ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
