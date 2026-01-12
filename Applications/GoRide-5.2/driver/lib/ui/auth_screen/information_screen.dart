// import removed - not needed
import 'package:country_code_picker/country_code_picker.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/information_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/themes/text_field_them.dart';
import 'package:driver/ui/dashboard_screen.dart';
import 'package:driver/ui/subscription_plan_screen/subscription_list_screen.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/utils/notification_service.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../themes/responsive.dart';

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
                          padding: const EdgeInsets.only(top: 10),
                          child: Text("Sign up".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18)),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text("Create your account to start using United Cab".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w400)),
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
                          height: 60,
                        ),
                        ButtonThem.buildButton(context, title: "Create account".tr, onPress: () async {
                          if (controller.fullNameController.value.text.trim().isEmpty) {
                            ShowToastDialog.showToast("Please enter full name".tr);
                          } else if (controller.emailController.value.text.trim().isEmpty) {
                            ShowToastDialog.showToast("Please enter email".tr);
                          } else if (controller.phoneNumberController.value.text.trim().isEmpty) {
                            ShowToastDialog.showToast("Please enter phone number".tr);
                          } else if (Constant.validateEmail(controller.emailController.value.text.trim()) == false) {
                            ShowToastDialog.showToast("Please enter valid email".tr);
                          } else {
                            ShowToastDialog.showLoader("Please wait".tr);
                            DriverUserModel userModel = controller.userModel.value;
                            userModel.fullName = controller.fullNameController.value.text.trim();
                            userModel.email = controller.emailController.value.text.trim();
                            
                            // Ensure country code is correct (should be like +91, not +919)
                            String countryCode = controller.countryCode.value.trim();
                            if (!countryCode.startsWith('+')) {
                              countryCode = '+$countryCode';
                            }
                            // Normalize country code - ensure it's a valid 1-3 digit code
                            if (countryCode.length > 4) {
                              // If country code is too long (e.g., +919), extract only the first 1-3 digits
                              final match = RegExp(r'^\+(\d{1,3})').firstMatch(countryCode);
                              if (match != null) {
                                countryCode = '+${match.group(1)}';
                              }
                            }
                            userModel.countryCode = countryCode;
                            
                            // Strip country code from phone number if present
                            String phoneNumber = controller.phoneNumberController.value.text.trim();
                            // Remove any spaces, dashes, or parentheses
                            phoneNumber = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)]'), '');
                            
                            // If phone number starts with country code, remove it
                            if (phoneNumber.startsWith(countryCode)) {
                              phoneNumber = phoneNumber.substring(countryCode.length);
                            } else if (phoneNumber.startsWith('+')) {
                              // If phone number starts with + but not the selected country code, try to extract
                              // Common country codes (try longest first to avoid partial matches)
                              final commonCodes = ['+91', '+1', '+44', '+86', '+81', '+82', '+7', '+20', '+27', '+30', '+31', '+32', '+33', '+34', '+36', '+39', '+40', '+41', '+43', '+45', '+46', '+47', '+48', '+49', '+51', '+52', '+53', '+54', '+55', '+56', '+57', '+58', '+60', '+61', '+62', '+63', '+64', '+65', '+66', '+84', '+90', '+92', '+93', '+94', '+95', '+98'];
                              bool found = false;
                              for (final code in commonCodes.reversed) {
                                if (phoneNumber.startsWith(code)) {
                                  phoneNumber = phoneNumber.substring(code.length);
                                  found = true;
                                  break;
                                }
                              }
                              if (!found) {
                                // Fallback: remove first 1-3 digits after +
                                phoneNumber = phoneNumber.replaceFirst(RegExp(r'^\+\d{1,3}'), '');
                              }
                            }
                            
                            userModel.phoneNumber = phoneNumber;
                            userModel.documentVerification = false;
                            userModel.isOnline = false;
                            userModel.createdAt = DateTime.now();
                            String token = await NotificationService.getToken();
                            userModel.fcmToken = token;

                            await ApiRepository().updateDriver(userModel.id.toString(), userModel.toJson()).then((value) {
                              ShowToastDialog.closeLoader();
                              if (value == true) {
                                bool isPlanExpire = false;
                                if (userModel.subscriptionPlan?.id != null) {
                                  if (userModel.subscriptionExpiryDate == null) {
                                    if (userModel.subscriptionPlan?.expiryDay == '-1') {
                                      isPlanExpire = false;
                                    } else {
                                      isPlanExpire = true;
                                    }
                                  } else {
                                    DateTime expiryDate = userModel.subscriptionExpiryDate!;
                                    isPlanExpire = expiryDate.isBefore(DateTime.now());
                                  }
                                } else {
                                  isPlanExpire = true;
                                }

                                if (userModel.subscriptionPlanId == null || isPlanExpire == true) {
                                  if (Constant.adminCommission?.isEnabled == false && Constant.isSubscriptionModelApplied == false) {
                                    Get.offAll(const DashBoardScreen());
                                  } else {
                                    Get.offAll(const SubscriptionListScreen(), arguments: {"isShow": true});
                                  }
                                }else{
                                  Get.offAll(const DashBoardScreen());
                                }
                              }
                            });
                          }
                        }),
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
