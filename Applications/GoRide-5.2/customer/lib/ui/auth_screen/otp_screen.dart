import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/otp_controller.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/services/auth_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/ui/auth_screen/information_screen.dart';
import 'package:customer/ui/auth_screen/login_screen.dart';
import 'package:customer/ui/dashboard_screen.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<OtpController>(
        init: OtpController(),
        builder: (controller) {
          return Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset("assets/united_logo.png"),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text("Verify Phone Number".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18)),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text("We just send a verification code to \n${controller.countryCode.value + controller.phoneNumber.value}".tr, style: GoogleFonts.poppins()),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 50),
                          child: PinCodeTextField(
                            length: 6,
                            appContext: context,
                            keyboardType: TextInputType.phone,
                            autoFocus: true, // Auto-focus on first field
                            animationType: AnimationType.fade,
                            pinTheme: PinTheme(
                              fieldHeight: 50,
                              fieldWidth: 50,
                              activeColor: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder,
                              selectedColor: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder,
                              inactiveColor: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder,
                              activeFillColor: themeChange.getThem() ? AppColors.darkTextField : AppColors.textField,
                              inactiveFillColor: themeChange.getThem() ? AppColors.darkTextField : AppColors.textField,
                              selectedFillColor: themeChange.getThem() ? AppColors.darkTextField : AppColors.textField,
                              shape: PinCodeFieldShape.box,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            enableActiveFill: true,
                            cursorColor: AppColors.primary,
                            controller: controller.otpController.value,
                            onCompleted: (v) async {},
                            onChanged: (value) {},
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Resend OTP button with countdown
                        Obx(() => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Didn't receive code? ".tr,
                              style: GoogleFonts.poppins(),
                            ),
                            if (controller.canResend.value)
                              InkWell(
                                onTap: () => controller.resendOTP(),
                                child: Text(
                                  "Resend OTP".tr,
                                  style: GoogleFonts.poppins(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              )
                            else
                              Text(
                                "Resend in ${controller.resendCountdown.value}s".tr,
                                style: GoogleFonts.poppins(
                                  color: Colors.grey,
                                ),
                              ),
                          ],
                        )),
                        const SizedBox(height: 10),
                        // Change Phone Number link
                        Center(
                          child: InkWell(
                            onTap: () => controller.changePhoneNumber(),
                            child: Text(
                              "Change Phone Number".tr,
                              style: GoogleFonts.poppins(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 30,
                        ),
                        ButtonThem.buildButton(
                          context,
                          title: "Verify".tr,
                          onPress: () async {
                            if (controller.otpController.value.text.length == 6) {
                              ShowToastDialog.showLoader("Verify OTP".tr);

                              PhoneAuthCredential credential = PhoneAuthProvider.credential(verificationId: controller.verificationId.value, smsCode: controller.otpController.value.text);
                              await FirebaseAuth.instance.signInWithCredential(credential).then((value) async {
                                if (value.additionalUserInfo!.isNewUser) {
                                  print("----->new user");
                                  
                                  // Verify Firebase user is set before navigating
                                  final firebaseUser = FirebaseAuth.instance.currentUser;
                                  if (firebaseUser == null) {
                                    ShowToastDialog.closeLoader();
                                    ShowToastDialog.showToast("Authentication failed. Please try again.".tr);
                                    return;
                                  }
                                  
                                  UserModel userModel = UserModel();
                                  userModel.id = value.user!.uid;
                                  userModel.countryCode = controller.countryCode.value;
                                  userModel.phoneNumber = controller.phoneNumber.value;
                                  userModel.loginType = Constant.phoneLoginType;

                                  ShowToastDialog.closeLoader();
                                  
                                  // Small delay to ensure Firebase state is persisted
                                  await Future.delayed(const Duration(milliseconds: 300));
                                  
                                  Get.to(const InformationScreen(), arguments: {
                                    "userModel": userModel,
                                  });
                                } else {
                                  print("----->old user");
                                  // Exchange Firebase token for JWT
                                  // Pass country code and phone number to ensure correct parsing
                                  final authResult = await AuthService.instance.exchangeFirebaseTokenForJWT(
                                    userType: 'customer',
                                    phoneNumber: controller.phoneNumber.value,
                                    countryCode: controller.countryCode.value,
                                  );
                                  
                                  // Verify token was saved before proceeding
                                  if (authResult == null) {
                                    ShowToastDialog.closeLoader();
                                    ShowToastDialog.showToast('Failed to authenticate. Please try again.'.tr);
                                    return;
                                  }
                                  
                                  final userModel = await ApiRepository().getCurrentUser();
                                  ShowToastDialog.closeLoader();
                                  if (userModel != null) {
                                    if (userModel.isActive == true) {
                                      Get.offAll(DashBoardScreen());
                                    } else {
                                      await FirebaseAuth.instance.signOut();
                                      await AuthService.instance.logout();
                                      ShowToastDialog.showToast("This user is disable please contact administrator".tr);
                                      Get.offAll(const LoginScreen());
                                    }
                                  } else {
                                    UserModel userModel = UserModel();
                                    userModel.id = value.user!.uid;
                                    userModel.countryCode = controller.countryCode.value;
                                    userModel.phoneNumber = controller.phoneNumber.value;
                                    userModel.loginType = Constant.phoneLoginType;

                                    Get.to(InformationScreen(), arguments: {
                                      "userModel": userModel,
                                    });
                                  }
                                }
                              }).catchError((error) {
                                ShowToastDialog.closeLoader();
                                ShowToastDialog.showToast("Code is Invalid".tr);
                              });
                            } else {
                              ShowToastDialog.showToast("Please Enter Valid OTP".tr);
                            }

                            // print(controller.countryCode.value);
                            // print(controller.phoneNumberController.value.text);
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
