import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
// import removed - not needed
import 'package:country_code_picker/country_code_picker.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/information_controller.dart';
import 'package:customer/model/referral_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/services/auth_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:customer/ui/dashboard_screen.dart';
import 'package:customer/ui/auth_screen/login_screen.dart';
import 'package:customer/ui/terms_and_condition/terms_and_condition_screen.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class InformationScreen extends StatelessWidget {
  const InformationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<InformationController>(
        init: InformationController(),
        builder: (controller) {
          return Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset("assets/united_logo.png", width: Responsive.width(100, context)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text("Sign up".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18)),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text("Create your account to start using United Cab".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w400)),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        // Profile Picture Upload (Optional)
                        Center(
                          child: Column(
                            children: [
                              Obx(() => Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 50,
                                    backgroundColor: themeChange.getThem() ? AppColors.darkTextField : AppColors.textField,
                                    backgroundImage: controller.profileImagePath.value.isNotEmpty
                                        ? FileImage(File(controller.profileImagePath.value))
                                        : controller.profileImageUrl.value.isNotEmpty
                                            ? CachedNetworkImageProvider(controller.profileImageUrl.value)
                                            : null,
                                    child: controller.profileImagePath.value.isEmpty && controller.profileImageUrl.value.isEmpty
                                        ? Icon(Icons.person, size: 50, color: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary)
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: InkWell(
                                      onTap: () => controller.showImageSourceDialog(),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                      ),
                                    ),
                                  ),
                                ],
                              )),
                              const SizedBox(height: 8),
                              Text(
                                'Profile Picture (Optional)'.tr,
                                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        TextFieldThem.buildTextFiled(context, hintText: 'Full name'.tr, controller: controller.fullNameController.value),
                        const SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                            validator: (value) => value != null && value.isNotEmpty ? null : 'Required',
                            keyboardType: TextInputType.number,
                            textCapitalization: TextCapitalization.sentences,
                            controller: controller.phoneNumberController.value,
                            textAlign: TextAlign.start,
                            enabled: controller.loginType.value == Constant.phoneLoginType ? false : true,
                            decoration: InputDecoration(
                                isDense: true,
                                filled: true,
                                fillColor: themeChange.getThem() ? AppColors.darkTextField : AppColors.textField,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                prefixIcon: CountryCodePicker(
                                  onChanged: (value) {
                                    controller.countryCode.value = value.dialCode.toString();
                                  },
                                  dialogBackgroundColor: themeChange.getThem() ? AppColors.darkBackground : AppColors.background,
                                  initialSelection: controller.countryCode.value,
                                  comparator: (a, b) => b.name!.compareTo(a.name.toString()),
                                  flagDecoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(Radius.circular(2)),
                                  ),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                ),
                                hintText: "Phone number".tr)),
                        const SizedBox(
                          height: 10,
                        ),
                        TextFieldThem.buildTextFiled(context,
                            hintText: 'Email'.tr, controller: controller.emailController.value, enable: controller.loginType.value == Constant.googleLoginType ? false : true),
                        const SizedBox(
                          height: 10,
                        ),
                        TextFieldThem.buildTextFiled(
                          context,
                          hintText: 'Referral Code (Optional)'.tr,
                          controller: controller.referralCodeController.value,
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        // Terms & Conditions Checkbox
                        Obx(() => Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: controller.termsAccepted.value,
                              onChanged: (value) {
                                controller.termsAccepted.value = value ?? false;
                              },
                              activeColor: AppColors.primary,
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  controller.termsAccepted.value = !controller.termsAccepted.value;
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text.rich(
                                    TextSpan(
                                      text: 'I agree to the '.tr,
                                      style: GoogleFonts.poppins(fontSize: 12),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: 'Terms and Conditions'.tr,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.primary,
                                            decoration: TextDecoration.underline,
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              Get.to(const TermsAndConditionScreen(type: "terms"));
                                            },
                                        ),
                                        TextSpan(
                                          text: ' and '.tr,
                                          style: GoogleFonts.poppins(fontSize: 12),
                                        ),
                                        TextSpan(
                                          text: 'Privacy Policy'.tr,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.primary,
                                            decoration: TextDecoration.underline,
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              Get.to(const TermsAndConditionScreen(type: "privacy"));
                                            },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )),
                        const SizedBox(
                          height: 20,
                        ),
                        ButtonThem.buildButton(
                          context,
                          title: "Create account".tr,
                          onPress: () async {
                            if (controller.fullNameController.value.text.trim().isEmpty) {
                              ShowToastDialog.showToast("Please enter full name".tr);
                            } else if (controller.emailController.value.text.trim().isEmpty) {
                              ShowToastDialog.showToast("Please enter email".tr);
                            } else if (controller.phoneNumberController.value.text.trim().isEmpty) {
                              ShowToastDialog.showToast("Please enter phone".tr);
                            } else if (Constant.validateEmail(controller.emailController.value.text.trim()) == false) {
                              ShowToastDialog.showToast("Please enter valid email".tr);
                            } else if (!controller.termsAccepted.value) {
                              ShowToastDialog.showToast("Please accept Terms and Conditions".tr);
                            } else {
                              if (controller.referralCodeController.value.text.isNotEmpty) {
                                // Validate referral code format first (client-side)
                                final isValidFormat = ApiRepository().validateReferralCodeFormat(
                                  controller.referralCodeController.value.text.trim(),
                                );
                                
                                if (!isValidFormat) {
                                  ShowToastDialog.showToast("Referral code format is invalid".tr);
                                  return;
                                }
                                
                                // Proceed with registration
                                ShowToastDialog.showLoader("Please wait".tr);
                                UserModel userModel = controller.userModel.value;
                                userModel.fullName = controller.fullNameController.value.text.trim();
                                userModel.email = controller.emailController.value.text.trim();
                                userModel.countryCode = controller.countryCode.value;
                                userModel.phoneNumber = controller.phoneNumberController.value.text.trim();
                                if (controller.profileImageUrl.value.isNotEmpty) {
                                  userModel.profilePic = controller.profileImageUrl.value;
                                }
                                userModel.isActive = true;
                                userModel.createdAt = DateTime.now();

                                // Verify Firebase user exists before proceeding
                                final firebaseUser = FirebaseAuth.instance.currentUser;
                                if (firebaseUser == null) {
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast('Please verify your phone number again.'.tr);
                                  Get.offAll(const LoginScreen());
                                  return;
                                }

                                // First, exchange Firebase token for JWT (this creates the customer if it doesn't exist)
                                final authResult = await AuthService.instance.exchangeFirebaseTokenForJWT(
                                  userType: 'customer',
                                  fullName: userModel.fullName,
                                  email: userModel.email,
                                  profilePic: userModel.profilePic,
                                  phoneNumber: userModel.phoneNumber,
                                  countryCode: userModel.countryCode,
                                );
                                
                                // Verify token was saved before proceeding
                                if (authResult == null) {
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast('Failed to authenticate. Please try again.'.tr);
                                  return;
                                }
                                
                                // Now update profile with additional info (user is now authenticated)
                                final profileUpdated = await ApiRepository().updateProfile(userModel.toJson());
                                
                                if (profileUpdated) {
                                  // Apply referral code after user is created and authenticated
                                  final referralModel = ReferralModel(
                                    referralBy: controller.referralCodeController.value.text.trim(),
                                  );
                                  await ApiRepository().addReferral(referralModel);
                                  
                                  ShowToastDialog.closeLoader();
                                  Get.offAll(DashBoardScreen());
                                } else {
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast('Failed to update profile. Please try again.'.tr);
                                }
                              } else {
                                ShowToastDialog.showLoader("Please wait".tr);
                                UserModel userModel = controller.userModel.value;
                                userModel.fullName = controller.fullNameController.value.text.trim();
                                userModel.email = controller.emailController.value.text.trim();
                                userModel.countryCode = controller.countryCode.value;
                                userModel.phoneNumber = controller.phoneNumberController.value.text.trim();
                                if (controller.profileImageUrl.value.isNotEmpty) {
                                  userModel.profilePic = controller.profileImageUrl.value;
                                }
                                userModel.isActive = true;
                                userModel.createdAt = DateTime.now();

                                // Verify Firebase user exists before proceeding
                                final firebaseUser = FirebaseAuth.instance.currentUser;
                                if (firebaseUser == null) {
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast('Please verify your phone number again.'.tr);
                                  Get.offAll(const LoginScreen());
                                  return;
                                }

                                // First, exchange Firebase token for JWT (this creates the customer if it doesn't exist)
                                final authResult = await AuthService.instance.exchangeFirebaseTokenForJWT(
                                  userType: 'customer',
                                  fullName: userModel.fullName,
                                  email: userModel.email,
                                  profilePic: userModel.profilePic,
                                  phoneNumber: userModel.phoneNumber,
                                  countryCode: userModel.countryCode,
                                );
                                
                                // Verify token was saved before proceeding
                                if (authResult == null) {
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast('Failed to authenticate. Please try again.'.tr);
                                  return;
                                }
                                
                                // Now update profile with additional info (user is now authenticated)
                                final profileUpdated = await ApiRepository().updateProfile(userModel.toJson());
                                
                                if (profileUpdated) {
                                  ShowToastDialog.closeLoader();
                                  Get.offAll(DashBoardScreen());
                                } else {
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast('Failed to update profile. Please try again.'.tr);
                                }
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }
}
