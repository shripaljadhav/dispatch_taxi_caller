import 'dart:developer';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:flutter/material.dart';
// Using Constant.currentLocation instead of geolocator
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

/// Floating SOS button widget for emergency situations
class SosButton extends StatefulWidget {
  final String? orderId;
  final Function()? onSosTriggered;

  const SosButton({
    super.key,
    this.orderId,
    this.onSosTriggered,
  });

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton> {
  bool _isPressed = false;

  Future<void> _triggerSOS() async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Emergency SOS'.tr,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you in an emergency situation? This will alert authorities and your emergency contacts.'.tr,
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Call SOS'.tr),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      ShowToastDialog.showLoader('Triggering SOS...'.tr);

      // Get current location
      double? latitude;
      double? longitude;
      
      if (Constant.currentLocation != null) {
        latitude = Constant.currentLocation!.latitude;
        longitude = Constant.currentLocation!.longitude;
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Unable to get your location'.tr);
        return;
      }

      // Create SOS request
      final apiService = ApiService.instance;
      final response = await apiService.post<Map<String, dynamic>>(
        '/mobile/driver/sos', // Note: May need customer-specific endpoint
        body: {
          'latitude': latitude,
          'longitude': longitude,
          'emergency_type': 'safety',
          'message': 'Emergency SOS triggered from customer app',
          'order_id': widget.orderId,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      ShowToastDialog.closeLoader();

      if (response.success) {
        ShowToastDialog.showToast('SOS alert sent successfully'.tr);
        if (widget.onSosTriggered != null) {
          widget.onSosTriggered!();
        }
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to send SOS alert'.tr);
      }
    } catch (e) {
      log('Error triggering SOS: $e');
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast('Failed to send SOS alert'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20,
      right: 20,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          _triggerSOS();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: _isPressed ? 70 : 80,
          height: _isPressed ? 70 : 80,
          decoration: BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.4),
                blurRadius: _isPressed ? 15 : 20,
                spreadRadius: _isPressed ? 2 : 4,
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.warning,
                  color: Colors.white,
                  size: _isPressed ? 32 : 36,
                ),
                const SizedBox(height: 2),
                Text(
                  'SOS',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: _isPressed ? 10 : 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

