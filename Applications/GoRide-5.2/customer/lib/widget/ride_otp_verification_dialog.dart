import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

/// Reusable OTP verification dialog for ride verification
class RideOtpVerificationDialog extends StatefulWidget {
  final String orderId;
  final VoidCallback? onVerified;

  const RideOtpVerificationDialog({
    super.key,
    required this.orderId,
    this.onVerified,
  });

  @override
  State<RideOtpVerificationDialog> createState() => _RideOtpVerificationDialogState();
}

class _RideOtpVerificationDialogState extends State<RideOtpVerificationDialog> {
  final TextEditingController _otpController = TextEditingController();
  final ApiService _apiService = ApiService.instance;
  bool _isVerifying = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.length != 6) {
      ShowToastDialog.showToast('Please enter a valid 6-digit OTP');
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      final response = await _apiService.post<Map<String, dynamic>>(
        '/mobile/orders/${widget.orderId}/verify-otp',
        body: {
          'otp': _otpController.text,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast('OTP verified successfully');
        Get.back();
        widget.onVerified?.call();
      } else {
        ShowToastDialog.showToast(response.message ?? 'Invalid OTP. Please try again.');
      }
    } catch (e) {
      ShowToastDialog.showToast('Failed to verify OTP. Please try again.');
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.verified_user,
              size: 64,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Verify Ride OTP'.tr,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the 6-digit OTP sent to your phone to start the ride'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            PinCodeTextField(
              appContext: context,
              length: 6,
              controller: _otpController,
              keyboardType: TextInputType.number,
              pinTheme: PinTheme(
                fieldHeight: 50,
                fieldWidth: 40,
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(8),
                activeColor: Theme.of(context).primaryColor,
                selectedColor: Theme.of(context).primaryColor,
                inactiveColor: Colors.grey[300]!,
                activeFillColor: Colors.white,
                selectedFillColor: Colors.white,
                inactiveFillColor: Colors.grey[100]!,
              ),
              enableActiveFill: true,
              onCompleted: (value) {
                _verifyOtp();
              },
              onChanged: (value) {},
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _isVerifying ? null : () => Get.back(),
                    child: Text('Cancel'.tr),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isVerifying ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: _isVerifying
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text('Verify'.tr),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}










