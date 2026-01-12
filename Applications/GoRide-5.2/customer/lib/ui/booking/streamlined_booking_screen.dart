import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/booking_flow_controller.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/widget/place_picker_osm.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

/// Streamlined booking screen - Single screen with bottom sheet for options
/// Reduces booking from 4 steps to 1 screen with expandable bottom sheet
class StreamlinedBookingScreen extends StatelessWidget {
  const StreamlinedBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<BookingFlowController>(
      init: BookingFlowController(),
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
              'Book a Ride'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
          ),
          body: Stack(
            children: [
              // Main content - Location selection
              _buildMainContent(context, controller),
              
              // Bottom sheet for options
              _buildBottomSheet(context, controller),
            ],
          ),
        );
      },
    );
  }

  /// Main content - Location selection
  Widget _buildMainContent(BuildContext context, BookingFlowController controller) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Where would you like to go?'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          
          // Pickup Location
          _buildLocationCard(
            context,
            controller,
            isSource: true,
            icon: Icons.radio_button_checked,
            iconColor: Colors.green,
            label: 'Pickup Location'.tr,
            address: controller.sourceAddress.value.isEmpty
                ? 'Select pickup location'.tr
                : controller.sourceAddress.value,
            onTap: () => _selectLocation(context, controller, isSource: true),
          ),
          
          const SizedBox(height: 16),
          
          // Destination Location
          _buildLocationCard(
            context,
            controller,
            isSource: false,
            icon: Icons.location_on,
            iconColor: Colors.red,
            label: 'Drop-off Location'.tr,
            address: controller.destinationAddress.value.isEmpty
                ? 'Select destination'.tr
                : controller.destinationAddress.value,
            onTap: () => _selectLocation(context, controller, isSource: false),
          ),
          
          // Distance and Duration Info
          if (controller.distance.value > 0) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoItem(Icons.straighten, '${controller.distance.value.toStringAsFixed(1)} ${controller.distanceType.value}'),
                  _buildInfoItem(Icons.access_time, '${(controller.duration.value / 60).toStringAsFixed(0)} min'),
                  _buildInfoItem(Icons.attach_money, Constant.amountShow(amount: controller.estimatedFare.value)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Bottom sheet with all options
  Widget _buildBottomSheet(BuildContext context, BookingFlowController controller) {
    return DraggableScrollableSheet(
      initialChildSize: controller.sourceAddress.value.isNotEmpty && 
                       controller.destinationAddress.value.isNotEmpty ? 0.4 : 0.1,
      minChildSize: 0.1,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Service Selection (Inline)
                      if (controller.sourceAddress.value.isNotEmpty && 
                          controller.destinationAddress.value.isNotEmpty) ...[
                        Text(
                          'Vehicle Type'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (controller.isLoadingServices.value)
                          const Center(child: CircularProgressIndicator())
                        else
                          SizedBox(
                            height: 100,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: controller.availableServices.length,
                              itemBuilder: (context, index) {
                                final service = controller.availableServices[index];
                                return _buildInlineServiceCard(context, controller, service);
                              },
                            ),
                          ),
                        const SizedBox(height: 20),
                      ],
                      
                      // AC/Non-AC Selection (Inline)
                      if (controller.showAcOption.value && controller.selectedService.value != null) ...[
                        Text(
                          'AC/Non-AC'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInlineAcOption(context, controller, isAc: false),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildInlineAcOption(context, controller, isAc: true),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                      
                      // Passenger Count (Inline)
                      if (controller.sourceAddress.value.isNotEmpty && 
                          controller.destinationAddress.value.isNotEmpty) ...[
                        Text(
                          'Passengers'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(4, (index) {
                            final count = index + 1;
                            return _buildPassengerCountButton(context, controller, count);
                          }),
                        ),
                        const SizedBox(height: 20),
                      ],
                      
                      // Payment Method Selection (Inline)
                      if (controller.sourceAddress.value.isNotEmpty && 
                          controller.destinationAddress.value.isNotEmpty) ...[
                        Text(
                          'Payment Method'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: controller.availablePaymentMethods.map((method) {
                            return _buildInlinePaymentMethod(context, controller, method);
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],
                      
                      // Fare Breakdown (Before Confirmation)
                      if (controller.estimatedFare.value != '0.00' && 
                          controller.sourceAddress.value.isNotEmpty && 
                          controller.destinationAddress.value.isNotEmpty) ...[
                        _buildFareBreakdown(context, controller),
                        const SizedBox(height: 20),
                      ],
                      
                      // Book Button
                      if (controller.sourceAddress.value.isNotEmpty && 
                          controller.destinationAddress.value.isNotEmpty &&
                          controller.selectedService.value != null &&
                          controller.selectedPaymentMethod.value.isNotEmpty) ...[
                        ButtonThem.buildButton(
                          context,
                          title: 'Confirm & Book'.tr,
                          onPress: () async {
                            final orderData = await controller.createOrder();
                            if (orderData != null) {
                              Get.back();
                              // Navigate to tracking screen
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocationCard(
    BuildContext context,
    BookingFlowController controller, {
    required bool isSource,
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildInlineServiceCard(
    BuildContext context,
    BookingFlowController controller,
    ServiceModel service,
  ) {
    final isSelected = controller.selectedService.value?.id == service.id;
    
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () => controller.selectService(service),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.directions_car,
                color: isSelected ? AppColors.primary : Colors.grey[600],
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                service.title?.firstWhere(
                  (t) => t.type == Constant.getLanguage().code,
                  orElse: () => service.title!.first,
                ).title ?? 'Service',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? AppColors.primary : Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInlineAcOption(
    BuildContext context,
    BookingFlowController controller, {
    required bool isAc,
  }) {
    final isSelected = controller.isAcSelected.value == isAc;
    
    return InkWell(
      onTap: () => controller.toggleAcSelection(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            isAc ? 'AC'.tr : 'Non-AC'.tr,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? AppColors.primary : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPassengerCountButton(
    BuildContext context,
    BookingFlowController controller,
    int count,
  ) {
    final isSelected = controller.passengerCount.value == count;
    
    return InkWell(
      onTap: () => controller.passengerCount.value = count,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            count.toString(),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInlinePaymentMethod(
    BuildContext context,
    BookingFlowController controller,
    String method,
  ) {
    final isSelected = controller.selectedPaymentMethod.value == method;
    IconData icon;
    
    switch (method) {
      case 'cash':
        icon = Icons.money;
        break;
      case 'wallet':
        icon = Icons.account_balance_wallet;
        break;
      case 'card':
        icon = Icons.credit_card;
        break;
      case 'upi':
        icon = Icons.payment;
        break;
      default:
        icon = Icons.payment;
    }
    
    return InkWell(
      onTap: () => controller.selectPaymentMethod(method),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : Colors.grey[600], size: 24),
            const SizedBox(height: 4),
            Text(
              method.toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? AppColors.primary : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFareBreakdown(BuildContext context, BookingFlowController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fare Breakdown'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildBreakdownRow('Base Fare'.tr, controller.baseFare.value.toStringAsFixed(2)),
          _buildBreakdownRow('Distance Charge'.tr, controller.distanceCharge.value.toStringAsFixed(2)),
          _buildBreakdownRow('Duration Charge'.tr, controller.durationCharge.value.toStringAsFixed(2)),
          const Divider(),
          _buildBreakdownRow(
            'Total Fare'.tr,
            Constant.amountShow(amount: controller.estimatedFare.value),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 18 : 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectLocation(
    BuildContext context,
    BookingFlowController controller, {
    required bool isSource,
  }) async {
    // Use existing place picker logic
    // This would integrate with your existing location selection
  }
}







