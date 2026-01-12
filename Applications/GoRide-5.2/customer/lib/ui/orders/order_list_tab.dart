import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/sos_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/order_polling_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/ui/chat_screen/chat_screen.dart';
import 'package:customer/ui/hold_timer/hold_timer_screen.dart';
import 'package:customer/ui/orders/complete_order_screen.dart';
import 'package:customer/ui/orders/live_tracking_screen.dart';
import 'package:customer/ui/orders/order_details_screen.dart';
import 'package:customer/ui/orders/order_tab_config.dart';
import 'package:customer/ui/orders/payment_order_screen.dart';
import 'package:customer/ui/review/review_screen.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/utils/order_stream_adapter.dart';
import 'package:customer/utils/utils.dart';
import 'package:customer/widget/driver_view.dart';
import 'package:customer/widget/location_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:developer' as developer;

/// Reusable widget for displaying orders in a tab with pull-to-refresh
class OrderListTab extends StatelessWidget {
  final OrderTab tab;
  final String userId;
  final DarkThemeProvider themeChange;

  const OrderListTab({
    Key? key,
    required this.tab,
    required this.userId,
    required this.themeChange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrderModel>>(
      stream: OrderStreamAdapter.getOrdersStream(
        userId: userId,
        statuses: tab.statuses,
        paymentStatus: tab.paymentStatus,
        useApi: true,
      ),
      builder:
          (BuildContext context, AsyncSnapshot<List<OrderModel>> snapshot) {
        developer.log(
            '🔍 [OrderListTab] ${tab.label} - Stream state: hasData=${snapshot.hasData}, dataLength=${snapshot.data?.length ?? 0}, connectionState=${snapshot.connectionState}');

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text('Something went wrong'.tr, style: GoogleFonts.poppins()),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _refreshOrders(context),
                  child: Text('Retry'.tr),
                ),
              ],
            ),
          );
        }

        // Show loader only if waiting AND no data
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Constant.loader();
        }

        final orders = snapshot.data ?? [];

        return RefreshIndicator(
          onRefresh: () => _refreshOrders(context),
          child: orders.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  itemCount: orders.length,
                  padding: const EdgeInsets.all(10),
                  itemBuilder: (context, index) {
                    return _buildOrderCard(context, orders[index]);
                  },
                ),
        );
      },
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics:
            const AlwaysScrollableScrollPhysics(), // Enable pull-to-refresh even when empty
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No ${tab.label.toLowerCase()} rides found'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pull down to refresh'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build order card widget
  Widget _buildOrderCard(BuildContext context, OrderModel orderModel) {
    return InkWell(
      onTap: () {
        Get.to(CompleteOrderScreen(), arguments: {
          "orderModel": orderModel,
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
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
            boxShadow: themeChange.getThem()
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 5,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status and Amount Row (only for certain statuses)
                _shouldShowStatusRow(orderModel)
                    ? Row(
                        children: [
                          Expanded(
                            child: Text(
                              orderModel.status.toString(),
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          Text(
                            orderModel.status == Constant.ridePlaced
                                ? Constant.amountShow(
                                    amount: double.parse(
                                            orderModel.offerRate.toString())
                                        .toStringAsFixed(Constant
                                                .currencyModel?.decimalDigits ??
                                            2))
                                : Constant.amountShow(
                                    amount: double.parse(
                                            orderModel.finalRate.toString())
                                        .toStringAsFixed(Constant
                                                .currencyModel?.decimalDigits ??
                                            2)),
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      )
                    : const SizedBox(),

                // Driver View (for active rides)
                _shouldShowDriverView(orderModel)
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: DriverView(
                          driverId: orderModel.driverId.toString(),
                        ),
                      )
                    : Container(),

                const SizedBox(height: 10),

                // Location View
                LocationView(
                  sourceLocation: orderModel.sourceLocationName.toString(),
                  destinationLocation:
                      orderModel.destinationLocationName.toString(),
                ),

                const SizedBox(height: 5),

                // Hold Timer Widget (for Ride Hold Accepted)
                if (orderModel.acceptHoldTime != null &&
                    orderModel.status == Constant.rideHoldAccepted)
                  HoldTimerWidget(
                    acceptHoldTime: orderModel.acceptHoldTime!,
                    holdingMinuteCharge:
                        orderModel.service?.holdingMinuteCharge?.toString() ??
                            "0",
                    holdingMinute:
                        orderModel.service?.holdingMinute?.toString() ?? "0",
                    orderId: orderModel.id!,
                    orderModel: orderModel,
                  ),

                // Someone Else Info
                if (orderModel.someOneElse != null)
                  Container(
                    decoration: BoxDecoration(
                      color: themeChange.getThem()
                          ? AppColors.darkGray
                          : AppColors.gray,
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  orderModel.someOneElse!.fullName
                                      .toString()
                                      .tr,
                                  style: GoogleFonts.poppins(),
                                ),
                                Text(
                                  orderModel.someOneElse!.contactNumber
                                      .toString()
                                      .tr,
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              await Share.share(
                                subject: 'Ride Booked'.tr,
                                'Your ride is booked. and you enjoy this ride and here is a otp to conform this ride ${orderModel.otp}'
                                    .tr,
                              );
                            },
                            child: const Icon(Icons.share),
                          ),
                        ],
                      ),
                    ),
                  ),

                // OTP and Date Info
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: themeChange.getThem()
                          ? AppColors.darkGray
                          : AppColors.gray,
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: orderModel.otp != null &&
                                    orderModel.otp!.isNotEmpty &&
                                    (orderModel.status ==
                                            Constant.driverArrived ||
                                        orderModel.status ==
                                            Constant.rideStarted ||
                                        orderModel.status ==
                                            Constant.rideInProgress)
                                ? Row(
                                    children: [
                                      Text("OTP".tr,
                                          style: GoogleFonts.poppins()),
                                      Text(
                                        " : ${orderModel.otp}",
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12),
                                      ),
                                    ],
                                  )
                                : Text(orderModel.status.toString()),
                          ),
                          Text(
                            Constant().formatTimestamp(orderModel.createdDate),
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // View Bids Button (ONLY for bid orders - service must have offerRate enabled)
                if (orderModel.status == Constant.ridePlaced &&
                    Constant.biddingEnabled &&
                    orderModel.service?.offerRate ==
                        true) // Only show if service has offerRate enabled (actual bid order)
                  ButtonThem.buildButton(
                    context,
                    title:
                        "View bids (${orderModel.acceptedDriverId != null && orderModel.acceptedDriverId!.isNotEmpty ? orderModel.acceptedDriverId!.length.toString() : "0"})"
                            .tr,
                    btnHeight: 44,
                    onPress: () async {
                      Get.to(OrderDetailsScreen(), arguments: {
                        "orderModel": orderModel,
                      });
                    },
                  ),

                // Action Buttons (Chat, Call, Map, SOS)
                if (orderModel.status != Constant.ridePlaced)
                  _buildActionButtons(context, orderModel),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build action buttons (Chat, Call, Map, SOS)
  Widget _buildActionButtons(BuildContext context, OrderModel orderModel) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _openChat(context, orderModel),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: themeChange.getThem()
                        ? AppColors.darkModePrimary
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Icon(
                    Icons.chat,
                    color: themeChange.getThem() ? Colors.black : Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => _callDriver(context, orderModel),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: themeChange.getThem()
                        ? AppColors.darkModePrimary
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Icon(
                    Icons.call,
                    color: themeChange.getThem() ? Colors.black : Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => _openMap(context, orderModel),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: themeChange.getThem()
                        ? AppColors.darkModePrimary
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Icon(
                    Icons.map,
                    color: themeChange.getThem() ? Colors.black : Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_shouldShowSOSButton(orderModel)) ...[
          const SizedBox(height: 10),
          ButtonThem.buildButton(
            context,
            title: "SOS".tr,
            btnHeight: 44,
            onPress: () => _handleSOS(context, orderModel),
          ),
        ],
        // Hold Button (for Ride InProgress or Started)
        if ((orderModel.status == Constant.rideInProgress ||
                orderModel.status == Constant.rideStarted) &&
            (orderModel.totalHoldingCharges == null ||
                orderModel.totalHoldingCharges == "0.0")) ...[
          const SizedBox(height: 10),
          ButtonThem.buildButton(
            context,
            title: "HOLD".tr,
            btnHeight: 44,
            onPress: () => _handleHold(context, orderModel),
          ),
        ],
        // Pay Button (for completed unpaid rides)
        if (orderModel.status == Constant.rideComplete &&
            (orderModel.paymentStatus == null ||
                orderModel.paymentStatus == false)) ...[
          const SizedBox(height: 10),
          ButtonThem.buildButton(
            context,
            title: "Pay".tr,
            btnHeight: 44,
            onPress: () {
              Get.to(PaymentOrderScreen(), arguments: {
                "orderModel": orderModel,
              });
            },
          ),
        ],
        // Review Button (for completed paid rides)
        if (orderModel.status == Constant.rideComplete &&
            orderModel.paymentStatus == true) ...[
          const SizedBox(height: 10),
          ButtonThem.buildButton(
            context,
            title: "Review".tr,
            btnHeight: 44,
            onPress: () {
              Get.to(ReviewScreen(), arguments: {
                "type": "orderModel",
                "orderModel": orderModel,
              });
            },
          ),
        ],
      ],
    );
  }

  /// Check if status row should be shown
  bool _shouldShowStatusRow(OrderModel orderModel) {
    return !(orderModel.status == Constant.rideComplete ||
        orderModel.status == Constant.rideActive ||
        orderModel.status == Constant.driverAccepted ||
        orderModel.status == Constant.driverArrived ||
        orderModel.status == Constant.rideStarted);
  }

  /// Check if driver view should be shown
  bool _shouldShowDriverView(OrderModel orderModel) {
    return orderModel.status == Constant.rideComplete ||
        orderModel.status == Constant.rideActive ||
        orderModel.status == Constant.driverAccepted ||
        orderModel.status == Constant.driverArrived ||
        orderModel.status == Constant.rideStarted;
  }

  /// Check if SOS button should be shown
  bool _shouldShowSOSButton(OrderModel orderModel) {
    return orderModel.status == Constant.rideInProgress ||
        orderModel.status == Constant.rideStarted ||
        orderModel.status == Constant.driverAccepted ||
        orderModel.status == Constant.driverArrived ||
        orderModel.status == Constant.rideHold ||
        orderModel.status == Constant.rideHoldAccepted;
  }

  /// Open chat screen
  Future<void> _openChat(BuildContext context, OrderModel orderModel) async {
    if (orderModel.driverId == null || orderModel.driverId!.isEmpty) {
      ShowToastDialog.showToast("Driver not assigned yet".tr);
      return;
    }

    if (orderModel.userId == null || orderModel.userId!.isEmpty) {
      ShowToastDialog.showToast("Customer information not available".tr);
      return;
    }

    try {
      UserModel? customer =
          await ApiRepository().getCustomer(orderModel.userId.toString());
      DriverUserModel? driver =
          await ApiRepository().getDriver(orderModel.driverId.toString());

      if (driver == null || driver.id == null) {
        ShowToastDialog.showToast("Driver information not available".tr);
        return;
      }

      if (customer == null || customer.id == null) {
        ShowToastDialog.showToast("Customer information not available".tr);
        return;
      }

      Get.to(ChatScreens(
        driverId: driver.id,
        customerId: customer.id,
        customerName: customer.fullName,
        customerProfileImage: customer.profilePic,
        driverName: driver.fullName,
        driverProfileImage: driver.profilePic,
        orderId: orderModel.id,
        token: driver.fcmToken,
      ));
    } catch (e) {
      developer.log('Error opening chat: $e');
      ShowToastDialog.showToast("Failed to open chat".tr);
    }
  }

  /// Call driver
  Future<void> _callDriver(BuildContext context, OrderModel orderModel) async {
    if (orderModel.driverId == null || orderModel.driverId!.isEmpty) {
      ShowToastDialog.showToast("Driver not assigned yet".tr);
      return;
    }

    try {
      DriverUserModel? driver =
          await ApiRepository().getDriver(orderModel.driverId.toString());
      if (driver == null || driver.phoneNumber == null) {
        ShowToastDialog.showToast("Driver information not available".tr);
        return;
      }
      Constant.makePhoneCall(
          "${driver.countryCode ?? ''}${driver.phoneNumber}");
    } catch (e) {
      developer.log('Error calling driver: $e');
      ShowToastDialog.showToast("Failed to call driver".tr);
    }
  }

  /// Open map
  void _openMap(BuildContext context, OrderModel orderModel) {
    if (Constant.mapType == "inappmap") {
      if (orderModel.status == Constant.driverAccepted ||
          orderModel.status == Constant.driverArrived ||
          orderModel.status == Constant.rideActive ||
          orderModel.status == Constant.rideInProgress ||
          orderModel.status == Constant.rideStarted) {
        Get.to(LiveTrackingScreen(), arguments: {
          "orderModel": orderModel,
          "type": "orderModel",
        });
      }
    } else {
      Utils.redirectMap(
        latitude: orderModel.destinationLocationLAtLng!.latitude!,
        longLatitude: orderModel.destinationLocationLAtLng!.longitude!,
        name: orderModel.destinationLocationName.toString(),
      );
    }
  }

  /// Handle SOS
  Future<void> _handleSOS(BuildContext context, OrderModel orderModel) async {
    final sos = await ApiRepository().getSOS(orderModel.id.toString());
    if (sos != null) {
      ShowToastDialog.showToast("Your request is ${sos.status}");
    } else {
      // Create new SOS request
      SosModel sosModel = SosModel();
      sosModel.id = Constant.getUuid();
      sosModel.orderId = orderModel.id;
      sosModel.status = "Initiated";
      sosModel.orderType = "city";
      await ApiRepository().setSOS(sosModel);
      ShowToastDialog.showToast("SOS request sent".tr);
    }
  }

  /// Handle Hold
  Future<void> _handleHold(BuildContext context, OrderModel orderModel) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Are you sure you want to hold the ride?'.tr),
          actions: [
            const SizedBox(height: 5),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
              },
              child: Container(
                height: 40,
                width: 70,
                color: Colors.black,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Text(
                    'No',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                ShowToastDialog.showLoader("Please wait...".tr);
                orderModel.status = Constant.rideHold;
                await ApiRepository()
                    .updateOrder(orderModel.id!, orderModel.toJson())
                    .then((value) {
                  if (value == true) {
                    ShowToastDialog.closeLoader();
                    ShowToastDialog.showToast("Ride on Hold".tr);
                  }
                });
                Navigator.of(context).pop();
              },
              child: Container(
                height: 40,
                width: 70,
                color: Colors.black,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Text('Yes'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Refresh orders for this tab
  Future<void> _refreshOrders(BuildContext context) async {
    try {
      await OrderPollingService.instance.forceRefresh(
        userId: userId,
        statuses: tab.statuses,
        paymentStatus: tab.paymentStatus,
      );
      developer.log('✅ [OrderListTab] Orders refreshed for ${tab.label}');
    } catch (e) {
      developer.log('❌ [OrderListTab] Error refreshing orders: $e');
      ShowToastDialog.showToast("Failed to refresh orders".tr);
    }
  }
}
