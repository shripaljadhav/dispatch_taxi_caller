// import removed - not needed
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/order_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/model/wallet_transaction_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/ui/chat_screen/chat_screen.dart';
import 'package:driver/ui/order_screen/complete_order_screen.dart';
import 'package:driver/ui/order_screen/order_search_screen.dart';
import 'package:driver/ui/review/review_screen.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/utils/order_stream_adapter.dart';
import 'package:driver/utils/profile_image_helper.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class OrderScreen extends StatelessWidget {
  OrderScreen({Key? key}) : super(key: key);
  
  final ApiRepository _api = ApiRepository();

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<OrderController>(
        init: OrderController(),
        builder: (controller) {
          return Scaffold(
            // No AppBar - this screen is used inside TabBarView, parent HomeScreen has the header
            body: controller.isLoading.value
                ? Constant.loader(context)
                : FutureBuilder<String?>(
                    future: ApiService.instance.getUserId(),
                    builder: (context, userIdSnapshot) {
                      if (!userIdSnapshot.hasData || userIdSnapshot.data == null) {
                        return Constant.loader(context);
                      }
                      return StreamBuilder<List<OrderModel>>(
                        stream: OrderStreamAdapter.getOrdersStream(
                          driverId: userIdSnapshot.data!,
                          statuses: [Constant.rideComplete], // Only completed orders
                          useApi: true,
                        ),
                    builder: (BuildContext context, AsyncSnapshot<List<OrderModel>> snapshot) {
                      log('📊 [OrderScreen] Stream state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, hasError: ${snapshot.hasError}');
                      
                      if (snapshot.hasError) {
                        log('❌ [OrderScreen] Stream error: ${snapshot.error}');
                        return Center(child: Text('Something went wrong'.tr));
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        log('⏳ [OrderScreen] Waiting for data...');
                        return Constant.loader(context);
                      }

                      final orders = snapshot.data ?? [];
                      log('✅ [OrderScreen] Loaded ${orders.length} completed orders');
                      return orders.isEmpty
                          ? Center(
                              child: Text("No Ride found".tr),
                            )
                          : ListView.builder(
                              itemCount: orders.length,
                              scrollDirection: Axis.vertical,
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                OrderModel orderModel = orders[index];
                                return InkWell(
                                  onTap: () {
                                    Get.to(const CompleteOrderScreen(), arguments: {
                                      "orderModel": orderModel,
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: themeChange.getThem() ? AppColors.darkContainerBackground : AppColors.containerBackground,
                                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                                        border: Border.all(color: themeChange.getThem() ? AppColors.darkContainerBorder : AppColors.containerBorder, width: 0.5),
                                        boxShadow: themeChange.getThem()
                                            ? null
                                            : [
                                                BoxShadow(
                                                  color: Colors.grey.withOpacity(0.5),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2), // changes position of shadow
                                                ),
                                              ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(15.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            UserView(
                                              userId: orderModel.userId,
                                              amount: orderModel.finalRate,
                                              distance: orderModel.distance,
                                              distanceType: orderModel.distanceType,
                                              isAcOrNonAc: orderModel.service!.isAcNonAc == false ? null : orderModel.isAcSelected,
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            LocationView(
                                              sourceLocation: orderModel.sourceLocationName.toString(),
                                              destinationLocation: orderModel.destinationLocationName.toString(),
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            orderModel.status == Constant.rideComplete || orderModel.status == Constant.rideActive
                                                ? Container(
                                                    decoration: BoxDecoration(
                                                        color: themeChange.getThem() ? AppColors.darkGray : AppColors.gray,
                                                        borderRadius: const BorderRadius.all(Radius.circular(10))),
                                                    child: Padding(
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                                        child: Row(
                                                          children: [
                                                            Expanded(child: Text(orderModel.status.toString(), style: GoogleFonts.poppins(fontWeight: FontWeight.w600))),
                                                            Text(Constant().formatTimestamp(orderModel.createdDate), style: GoogleFonts.poppins()),
                                                          ],
                                                        )),
                                                  )
                                                : Container(
                                                    decoration: BoxDecoration(
                                                        color: themeChange.getThem() ? AppColors.darkGray : AppColors.gray,
                                                        borderRadius: const BorderRadius.all(Radius.circular(10))),
                                                    child: Padding(
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                          crossAxisAlignment: CrossAxisAlignment.center,
                                                          children: [
                                                            const Icon(Icons.access_time_outlined),
                                                            const SizedBox(
                                                              width: 10,
                                                            ),
                                                            Text(Constant().formatTimestamp(orderModel.createdDate), style: GoogleFonts.poppins()),
                                                          ],
                                                        )),
                                                  ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: ButtonThem.buildBorderButton(
                                                    context,
                                                    title: "Review".tr,
                                                    btnHeight: 44,
                                                    iconVisibility: false,
                                                    onPress: () async {
                                                      Get.to(const ReviewScreen(), arguments: {
                                                        "type": "orderModel",
                                                        "orderModel": orderModel,
                                                      });
                                                    },
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 10,
                                                ),
                                                Visibility(
                                                  visible: orderModel.status == Constant.rideComplete ? false : true,
                                                  child: Row(
                                                    children: [
                                                      InkWell(
                                                          onTap: () async {
                                                          UserModel? customer = await _api.getCustomer(orderModel.userId.toString());
                                                          DriverUserModel? driver = await _api.getCurrentDriver();

                                                          Get.to(() => ChatScreens(
                                                            driverId: driver!.id,
                                                            customerId: customer!.id,
                                                            customerName: customer.fullName,
                                                            customerProfileImage: ProfileImageHelper.normalize(customer.profilePic),
                                                            driverName: driver.fullName,
                                                            driverProfileImage: ProfileImageHelper.normalize(driver.profilePic),
                                                            orderId: orderModel.id,
                                                            token: customer.fcmToken,
                                                          ));
                                                        },
                                                        child: Container(
                                                          height: 44,
                                                          width: 44,
                                                          decoration: BoxDecoration(
                                                              color: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary, borderRadius: BorderRadius.circular(5)),
                                                          child: Icon(Icons.chat, color: themeChange.getThem() ? Colors.black : Colors.white),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        width: 10,
                                                      ),
                                                      InkWell(
                                                        onTap: () async {
                                                          UserModel? customer = await _api.getCustomer(orderModel.userId.toString());
                                                          Constant.makePhoneCall("${customer!.countryCode}${customer.phoneNumber}");
                                                        },
                                                        child: Container(
                                                          height: 44,
                                                          width: 44,
                                                          decoration: BoxDecoration(
                                                              color: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary, borderRadius: BorderRadius.circular(5)),
                                                          child: Icon(Icons.call, color: themeChange.getThem() ? Colors.black : Colors.white),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            ButtonThem.buildButton(
                                              context,
                                              title: orderModel.paymentStatus == true ? "Payment completed".tr : "Payment Pending".tr,
                                              btnHeight: 44,
                                              onPress: () async {},
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            Builder(
                                              builder: (context) {
                                                final cashName = controller.paymentModel.value.cash?.name?.toLowerCase() ?? '';
                                                final orderPaymentType = orderModel.paymentType?.toString().toLowerCase() ?? '';
                                                final paymentStatus = orderModel.paymentStatus;
                                                final shouldShow = controller.paymentModel.value.cash != null && 
                                                                   cashName == orderPaymentType && 
                                                                   paymentStatus == false;
                                                
                                                debugPrint('💰 [OrderScreen] Payment button visibility check: order_id=${orderModel.id}, cash_name=${controller.paymentModel.value.cash?.name}, order_payment_type=${orderModel.paymentType}, payment_status=$paymentStatus, cash_name_lower=$cashName, order_payment_type_lower=$orderPaymentType, should_show=$shouldShow');
                                                
                                                return Visibility(
                                                  visible: shouldShow,
                                                  child: ButtonThem.buildButton(
                                                    context,
                                                    title: "Confirm cash payment".tr,
                                                    btnHeight: 44,
                                                    onPress: () async {
                                                    ShowToastDialog.showLoader("Please wait..".tr);
                                                    orderModel.paymentStatus = true;
                                                    orderModel.status = Constant.rideComplete;
                                                    orderModel.updateDate = DateTime.now();

                                                    String? couponAmount = "0.0";
                                                    if (orderModel.coupon != null) {
                                                      if (orderModel.coupon?.code != null) {
                                                        if (orderModel.coupon!.type == "fix") {
                                                          couponAmount = orderModel.coupon!.amount.toString();
                                                        } else {
                                                          couponAmount =
                                                              ((double.parse(orderModel.finalRate.toString()) * double.parse(orderModel.coupon!.amount.toString())) / 100)
                                                                  .toString();
                                                        }
                                                      }
                                                    }

                                                    // Generate unique transaction ID to avoid duplicates
                                                    final uniqueTransactionId = 'WTX_${orderModel.id}_${DateTime.now().millisecondsSinceEpoch}_${Constant.getUuid().substring(0, 8)}';
                                                    
                                                    WalletTransactionModel adminCommissionWallet = WalletTransactionModel(
                                                        id: Constant.getUuid(),
                                                        amount:
                                                            "-${Constant.calculateAdminCommission(amount: (double.parse(orderModel.finalRate.toString()) - double.parse(couponAmount.toString())).toString(), adminCommission: orderModel.adminCommission)}",
                                                        createdDate: DateTime.now(),
                                                        paymentType: "wallet".tr,
                                                        transactionId: uniqueTransactionId, // Use unique ID instead of order ID
                                                        orderType: "city",
                                                        userType: "driver",
                                                        userId: orderModel.driverId.toString(),
                                                        note: "Admin commission debited".tr);

                                                    await _api.createWalletTransaction(adminCommissionWallet.toJson()).then((value) async {
                                                      if (value == true) {
                                                        await _api.updateDriverWallet(
                                                            -(double.parse(Constant.calculateAdminCommission(amount: (double.parse(orderModel.finalRate.toString()) - double.parse(couponAmount.toString())).toString(), adminCommission: orderModel.adminCommission).toString())));
                                                      }
                                                    });

                                                    await _api.getCustomer(orderModel.userId.toString()).then((value) async {
                                                      if (value != null) {
                                                        await SendNotification.sendOneNotification(
                                                            token: value.fcmToken.toString(),
                                                            title: 'Cash Payment confirmed'.tr,
                                                            body: 'Driver has confirmed your cash payment'.tr,
                                                            payload: {});
                                                      }
                                                    });

                                                    // Check if this is first order (optional - don't block payment if it fails)
                                                    try {
                                                      final isFirstOrder = await _api.getFirstOrder(orderModel.id!);
                                                      if (isFirstOrder) {
                                                        await _api.updateReferralAmount(orderModel.id!);
                                                      }
                                                    } catch (e) {
                                                      log('⚠️ [OrderScreen] Error checking first order (non-blocking): $e');
                                                      // Continue with payment confirmation even if first order check fails
                                                    }

                                                    await _api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) async {
                                                      if (value == true) {
                                                        ShowToastDialog.closeLoader();
                                                        ShowToastDialog.showToast("Payment Confirm successfully".tr);
                                                        
                                                        // Update the local order model to reflect the change immediately
                                                        // This ensures the UI updates even before the StreamBuilder refreshes
                                                        orderModel.paymentStatus = true;
                                                        orderModel.status = Constant.rideComplete;
                                                        
                                                        debugPrint('✅ [OrderScreen] Payment confirmed successfully. Order paymentStatus set to true.');
                                                        
                                                        // The StreamBuilder will automatically refresh when WebSocket update arrives
                                                        // or on next poll. The button will disappear because paymentStatus is now true.
                                                      } else {
                                                        ShowToastDialog.closeLoader();
                                                        ShowToastDialog.showToast("Failed to confirm payment. Please try again.".tr);
                                                      }
                                                    }).catchError((error) {
                                                      ShowToastDialog.closeLoader();
                                                      ShowToastDialog.showToast("Failed to confirm payment: ${error.toString()}".tr);
                                                      debugPrint('❌ [OrderScreen] Error updating order: $error');
                                                    });
                                                  },
                                                ),
                                                );
                                              },
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              });
                      },
                    );
                  },
                ),
          );
        });
  }
}
