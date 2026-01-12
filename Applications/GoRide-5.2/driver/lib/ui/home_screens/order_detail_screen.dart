import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel orderModel;
  
  const OrderDetailScreen({Key? key, required this.orderModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
          tooltip: 'Back'.tr,
        ),
        title: Text(
          'Order Details'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: FutureBuilder<UserModel?>(
        future: ApiRepository().getCustomer(orderModel.userId.toString()),
        builder: (context, customerSnapshot) {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: Responsive.width(6, context),
                  width: Responsive.width(100, context),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: themeChange.getThem() ? AppColors.darkGray : AppColors.gray,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Order Status and Amount
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                orderModel.status.toString(),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Text(
                              Constant.amountShow(
                                amount: orderModel.finalRate?.toString() ?? orderModel.offerRate?.toString() ?? "0.0",
                              ),
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // Customer Information
                        if (customerSnapshot.hasData && customerSnapshot.data != null)
                          UserView(
                            userId: orderModel.userId,
                            amount: orderModel.finalRate,
                            distance: orderModel.distance,
                            distanceType: orderModel.distanceType,
                            isAcOrNonAc: (orderModel.service != null && orderModel.service!.isAcNonAc == false) 
                                ? null 
                                : orderModel.isAcSelected,
                          ),
                        
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          child: Divider(),
                        ),
                        
                        // Location Information
                        LocationView(
                          sourceLocation: orderModel.sourceLocationName.toString(),
                          destinationLocation: orderModel.destinationLocationName.toString(),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Order Information Card
                        Container(
                          decoration: BoxDecoration(
                            color: themeChange.getThem() 
                                ? AppColors.darkContainerBackground 
                                : AppColors.containerBackground,
                            borderRadius: const BorderRadius.all(Radius.circular(10)),
                            border: Border.all(
                              color: themeChange.getThem() 
                                  ? AppColors.darkContainerBorder 
                                  : AppColors.containerBorder,
                              width: 0.5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order Information'.tr,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                _buildInfoRow(
                                  context,
                                  'Order ID'.tr,
                                  orderModel.id ?? 'N/A',
                                ),
                                const SizedBox(height: 10),
                                _buildInfoRow(
                                  context,
                                  'OTP'.tr,
                                  orderModel.otp?.toString() ?? 'N/A',
                                ),
                                const SizedBox(height: 10),
                                _buildInfoRow(
                                  context,
                                  'Created Date'.tr,
                                  Constant().formatTimestamp(orderModel.createdDate),
                                ),
                                if (orderModel.distance != null) ...[
                                  const SizedBox(height: 10),
                                  _buildInfoRow(
                                    context,
                                    'Distance'.tr,
                                    '${orderModel.distance} ${orderModel.distanceType ?? "km"}',
                                  ),
                                ],
                                if (orderModel.paymentType != null) ...[
                                  const SizedBox(height: 10),
                                  _buildInfoRow(
                                    context,
                                    'Payment Method'.tr,
                                    orderModel.paymentType ?? 'N/A',
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Action Buttons
                        if (orderModel.status == 'Driver Accepted')
                          ButtonThem.buildButton(
                            context,
                            title: "Arrive at Pickup".tr,
                            btnHeight: 44,
                            onPress: () async {
                              ShowToastDialog.showLoader("Please wait...".tr);
                              final success = await ApiRepository().arriveOrder(orderModel.id!);
                              if (success) {
                                ShowToastDialog.closeLoader();
                                ShowToastDialog.showToast("Arrived at pickup location".tr);
                                Get.back();
                              } else {
                                ShowToastDialog.closeLoader();
                                ShowToastDialog.showToast("Failed to update arrival status".tr);
                              }
                            },
                          )
                        else if (orderModel.status == 'Driver Arrived')
                          ButtonThem.buildBorderButton(
                            context,
                            title: "Start Ride".tr,
                            btnHeight: 44,
                            onPress: () {
                              // Navigate to OTP dialog or start ride
                              Get.back();
                              // The parent screen will handle the OTP dialog
                            },
                          )
                        else if (orderModel.status == Constant.rideInProgress || 
                                 orderModel.status == Constant.rideStarted ||
                                 orderModel.status == 'Ride Started')
                          ButtonThem.buildBorderButton(
                            context,
                            title: "Complete Ride".tr,
                            btnHeight: 44,
                            onPress: () async {
                              ShowToastDialog.showLoader("Please wait...".tr);
                              final success = await ApiRepository().completeRide(orderModel.id!);
                              if (success) {
                                ShowToastDialog.closeLoader();
                                ShowToastDialog.showToast("Ride Complete successfully".tr);
                                Get.back();
                              } else {
                                ShowToastDialog.closeLoader();
                                ShowToastDialog.showToast("Failed to complete ride".tr);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

