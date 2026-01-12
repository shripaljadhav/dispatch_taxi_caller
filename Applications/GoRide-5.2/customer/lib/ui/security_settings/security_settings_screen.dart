import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/security_settings_controller.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<SecuritySettingsController>(
      init: SecuritySettingsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            title: Text(
              'Security & Privacy'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
          ),
          body: controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.background,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Two-Factor Authentication Section
                        Text(
                          'Two-Factor Authentication'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add an extra layer of security to your account'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: SwitchListTile(
                            title: Text(
                              'Enable 2FA'.tr,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              'Require a verification code when logging in'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            value: controller.twoFactorEnabled.value,
                            onChanged: (value) {
                              controller.toggleTwoFactor(value);
                            },
                            secondary: Icon(
                              Icons.security,
                              color: controller.twoFactorEnabled.value
                                  ? AppColors.primary
                                  : Colors.grey[400],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Ride Verification Section
                        Text(
                          'Ride Verification'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Control how rides are verified'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: SwitchListTile(
                            title: Text(
                              'Ride OTP Verification'.tr,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              'Require OTP verification before starting a ride'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            value: controller.rideOtpEnabled.value,
                            onChanged: (value) {
                              controller.toggleRideOtp(value);
                            },
                            secondary: Icon(
                              Icons.verified_user,
                              color: controller.rideOtpEnabled.value
                                  ? AppColors.primary
                                  : Colors.grey[400],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Info Section
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue[700]),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'These settings help protect your account and ensure ride safety.'.tr,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.blue[900],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}










