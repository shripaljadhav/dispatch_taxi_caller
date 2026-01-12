import 'package:cached_network_image/cached_network_image.dart';
// import removed - not needed
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/send_notification.dart';
import 'package:customer/controller/order_details_controller.dart';
import 'package:customer/model/driver_rules_model.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/order/driverId_accept_reject.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/single_order_polling_service.dart';
import 'package:customer/ui/orders/live_tracking_screen.dart';
import 'package:customer/ui/dashboard_screen.dart';
import 'package:customer/widget/location_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../widget/driver_view.dart';

class OrderDetailsScreen extends StatelessWidget {
  OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetBuilder<OrderDetailsController>(
        init: OrderDetailsController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: AppColors.primary,
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              title: Text("Ride Details".tr),
              leading: InkWell(
                  onTap: () {
                    // Check if driver is assigned - if yes, go to dashboard, not back to searching screen
                    final orderModel = controller.orderModel.value;
                    final hasDriver = (orderModel.driverId != null && orderModel.driverId!.isNotEmpty) ||
                                     (orderModel.acceptedDriverId != null && orderModel.acceptedDriverId!.isNotEmpty);
                    final isActive = orderModel.status == 'Driver Accepted' ||
                                     orderModel.status == 'Driver Arrived' ||
                                     orderModel.status == 'Ride Started' ||
                                     orderModel.status == Constant.driverAccepted ||
                                     orderModel.status == Constant.driverArrived ||
                                     orderModel.status == Constant.rideStarted;
                    
                    if (hasDriver || isActive) {
                      // Driver assigned, go to dashboard instead of back
                      Get.offAll(() => DashBoardScreen());
                    } else {
                      // No driver yet, just go back
                      Get.back();
                    }
                  },
                  child: const Icon(
                    Icons.arrow_back,
                  )),
            ),
            body: Column(
              children: [
                SizedBox(
                  height: Responsive.width(6, context),
                  width: Responsive.width(100, context),
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                        color: themeChange.getThem() ? AppColors.darkGray : AppColors.gray,
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: StreamBuilder(
                        stream: SingleOrderPollingService.instance.startPolling(
                          orderId: controller.orderModel.value.id ?? '',
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(child: Text('Something went wrong'.tr));
                          }

                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Constant.loader();
                          }
                          
                          // Use current order if stream hasn't emitted yet
                          final orderModel = snapshot.data ?? controller.orderModel.value;
                          
                          // Auto-navigate to Live Tracking if ride is active/in progress
                          if ((orderModel.status == Constant.driverAccepted ||
                               orderModel.status == Constant.driverArrived ||
                               orderModel.status == Constant.rideActive || 
                               orderModel.status == Constant.rideInProgress ||
                               orderModel.status == Constant.rideStarted) &&
                              orderModel.driverId != null &&
                              orderModel.driverId!.isNotEmpty &&
                              Constant.mapType == "inappmap") {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              Get.off(() => LiveTrackingScreen(), arguments: {
                                "orderModel": orderModel,
                                "type": "orderModel",
                              });
                            });
                          }
                          
                          return SingleChildScrollView(
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(15.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              orderModel.status.toString(),
                                              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                          Text(
                                            orderModel.status == Constant.ridePlaced
                                                ? Constant.amountShow(amount: orderModel.offerRate.toString())
                                                : Constant.amountShow(amount: orderModel.finalRate == null ? "0.0" : orderModel.finalRate.toString()),
                                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                                          ),
                                        ],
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
                                      Container(
                                        decoration: BoxDecoration(
                                            color: themeChange.getThem() ? AppColors.darkContainerBorder : Colors.white, borderRadius: const BorderRadius.all(Radius.circular(10))),
                                        child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      Text("OTP".tr, style: GoogleFonts.poppins()),
                                                      Text(" : ${orderModel.otp}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                                    ],
                                                  ),
                                                ),
                                                Text(Constant().formatTimestamp(orderModel.createdDate), style: GoogleFonts.poppins()),
                                              ],
                                            )),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      ButtonThem.buildButton(
                                        context,
                                        title: "Cancel".tr,
                                        btnHeight: 44,
                                        onPress: () async {
                                          List<dynamic> acceptDriverId = [];

                                          orderModel.status = Constant.rideCanceled;
                                          orderModel.acceptedDriverId = acceptDriverId;
                                          await ApiRepository().updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
                                            Get.back();
                                          });
                                        },
                                      )
                                    ],
                                  ),
                                ),
                                (!Constant.biddingEnabled || 
                                 (orderModel.acceptedDriverId == null || orderModel.acceptedDriverId!.isEmpty) &&
                                 (orderModel.driverId == null || orderModel.driverId!.isEmpty))
                                    ? Center(
                                        child: Text(Constant.biddingEnabled ? "No driver Found".tr : "Waiting for driver assignment...".tr),
                                      )
                                    : Container(
                                        color: Theme.of(context).colorScheme.background,
                                        padding: const EdgeInsets.only(top: 10),
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: orderModel.acceptedDriverId!.length,
                                          physics: const NeverScrollableScrollPhysics(),
                                          itemBuilder: (context, index) {
                                            return FutureBuilder<DriverUserModel?>(
                                                future: ApiRepository().getDriver(orderModel.acceptedDriverId![index]),
                                                builder: (context, snapshot) {
                                                  switch (snapshot.connectionState) {
                                                    case ConnectionState.waiting:
                                                      return Constant.loader();
                                                    case ConnectionState.done:
                                                      if (snapshot.hasError) {
                                                        return Text(snapshot.error.toString());
                                                      } else {
                                                        DriverUserModel driverModel = snapshot.data!;
                                                        return FutureBuilder<DriverIdAcceptReject?>(
                                                            future: ApiRepository().getAcceptedOrders(orderModel.id.toString(), driverModel.id.toString()),
                                                            builder: (context, snapshot) {
                                                              switch (snapshot.connectionState) {
                                                                case ConnectionState.waiting:
                                                                  return Constant.loader();
                                                                case ConnectionState.done:
                                                                  if (snapshot.hasError) {
                                                                    return Text(snapshot.error.toString());
                                                                  } else {
                                                                    DriverIdAcceptReject driverIdAcceptReject = snapshot.data!;
                                                                    return Padding(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                                      child: Container(
                                                                        decoration: BoxDecoration(
                                                                          color: themeChange.getThem() ? AppColors.darkContainerBackground : AppColors.containerBackground,
                                                                          borderRadius: const BorderRadius.all(Radius.circular(10)),
                                                                          border: Border.all(
                                                                              color: themeChange.getThem() ? AppColors.darkContainerBorder : AppColors.containerBorder, width: 0.5),
                                                                          boxShadow: themeChange.getThem()
                                                                              ? null
                                                                              : [
                                                                                  BoxShadow(
                                                                                    color: Colors.black.withOpacity(0.10),
                                                                                    blurRadius: 5,
                                                                                    offset: const Offset(0, 4), // changes position of shadow
                                                                                  ),
                                                                                ],
                                                                        ),
                                                                        child: Column(
                                                                          children: [
                                                                            Padding(
                                                                              padding: const EdgeInsets.all(8.0),
                                                                              child: DriverView(
                                                                                  driverId: driverModel.id.toString()),
                                                                            ),
                                                                            const SizedBox(
                                                                              height: 10,
                                                                            ),
                                                                            const Divider(),
                                                                            Padding(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                                                child: Row(
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                                  children: [
                                                                                    Row(
                                                                                      children: [
                                                                                        SvgPicture.asset(
                                                                                          'assets/icons/ic_car.svg',
                                                                                          width: 18,
                                                                                          color: themeChange.getThem() ? Colors.white : Colors.black,
                                                                                        ),
                                                                                        const SizedBox(
                                                                                          width: 10,
                                                                                        ),
                                                                                        Text(
                                                                                          Constant.localizationName(driverModel.vehicleInformation!.vehicleType),
                                                                                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                                                                        )
                                                                                      ],
                                                                                    ),
                                                                                    Row(
                                                                                      children: [
                                                                                        SvgPicture.asset(
                                                                                          'assets/icons/ic_color.svg',
                                                                                          width: 18,
                                                                                          color: themeChange.getThem() ? Colors.white : Colors.black,
                                                                                        ),
                                                                                        const SizedBox(
                                                                                          width: 10,
                                                                                        ),
                                                                                        Text(
                                                                                          driverModel.vehicleInformation!.vehicleColor.toString(),
                                                                                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                                                                        )
                                                                                      ],
                                                                                    ),
                                                                                    Row(
                                                                                      children: [
                                                                                        Image.asset(
                                                                                          'assets/icons/ic_number.png',
                                                                                          width: 18,
                                                                                          color: themeChange.getThem() ? Colors.white : Colors.black,
                                                                                        ),
                                                                                        const SizedBox(
                                                                                          width: 10,
                                                                                        ),
                                                                                        Text(
                                                                                          driverModel.vehicleInformation!.vehicleNumber.toString(),
                                                                                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                                                                        )
                                                                                      ],
                                                                                    ),
                                                                                  ],
                                                                                )),
                                                                            const Divider(),
                                                                            const SizedBox(
                                                                              height: 10,
                                                                            ),
                                                                            driverModel.vehicleInformation!.driverRules == null
                                                                                ? const SizedBox()
                                                                                : ListView.builder(
                                                                                    shrinkWrap: true,
                                                                                    itemCount: driverModel.vehicleInformation!.driverRules!.length,
                                                                                    itemBuilder: (context, index) {
                                                                                      DriverRulesModel driverRules = driverModel.vehicleInformation!.driverRules![index];
                                                                                      return Padding(
                                                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                                                        child: Row(
                                                                                          children: [
                                                                                            CachedNetworkImage(
                                                                                              imageUrl: driverRules.image.toString(),
                                                                                              fit: BoxFit.fill,
                                                                                              height: Responsive.width(4, context),
                                                                                              width: Responsive.width(4, context),
                                                                                              placeholder: (context, url) => Constant.loader(),
                                                                                              errorWidget: (context, url, error) => Image.network(Constant.userPlaceHolder),
                                                                                            ),
                                                                                            const SizedBox(
                                                                                              width: 10,
                                                                                            ),
                                                                                            Text(Constant.localizationName(driverRules.name))
                                                                                          ],
                                                                                        ),
                                                                                      );
                                                                                    },
                                                                                  ),
                                                                            const SizedBox(
                                                                              height: 10,
                                                                            ),
                                                                            Padding(
                                                                              padding: const EdgeInsets.all(8.0),
                                                                              child: Row(
                                                                                children: [
                                                                                  Expanded(
                                                                                    child: ButtonThem.buildBorderButton(
                                                                                      context,
                                                                                      title: "Reject".tr,
                                                                                      btnHeight: 45,
                                                                                      iconVisibility: false,
                                                                                      onPress: () async {
                                                                                        List<dynamic> rejectDriverId = [];
                                                                                        if (controller.orderModel.value.rejectedDriverId != null) {
                                                                                          rejectDriverId = controller.orderModel.value.rejectedDriverId!;
                                                                                        } else {
                                                                                          rejectDriverId = [];
                                                                                        }
                                                                                        rejectDriverId.add(driverModel.id);

                                                                                        List<dynamic> acceptDriverId = [];
                                                                                        if (controller.orderModel.value.acceptedDriverId != null) {
                                                                                          acceptDriverId = controller.orderModel.value.acceptedDriverId!;
                                                                                        } else {
                                                                                          acceptDriverId = [];
                                                                                        }

                                                                                        print("===>");
                                                                                        print(acceptDriverId);
                                                                                        acceptDriverId.remove(driverModel.id);

                                                                                        controller.orderModel.value.rejectedDriverId = rejectDriverId;
                                                                                        controller.orderModel.value.acceptedDriverId = acceptDriverId;

                                                                                        await SendNotification.sendOneNotification(
                                                                                            token: driverModel.fcmToken.toString(),
                                                                                            title: 'Ride Canceled'.tr,
                                                                                            body: 'The passenger has canceled the ride. No action is required from your end.'.tr,
                                                                                            payload: {});
                                                                                        await ApiRepository().updateOrder(controller.orderModel.value.id!, controller.orderModel.value.toJson());
                                                                                      },
                                                                                    ),
                                                                                  ),
                                                                                  const SizedBox(
                                                                                    width: 10,
                                                                                  ),
                                                                                  Expanded(
                                                                                    child: ButtonThem.buildButton(
                                                                                      context,
                                                                                      title: "Accept".tr,
                                                                                      btnHeight: 45,
                                                                                      onPress: () async {
                                                                                        orderModel.acceptedDriverId = [];
                                                                                        orderModel.driverId = driverIdAcceptReject.driverId.toString();
                                                                                        orderModel.status = Constant.rideActive;
                                                                                        orderModel.finalRate = driverIdAcceptReject.offerAmount;
                                                                                        orderModel.vehicleInformation = driverModel.vehicleInformation;

                                                                                        if (orderModel.isAcSelected == true) {
                                                                                          orderModel.acNonAcCharges = driverModel.vehicleInformation?.acPerKmRate;
                                                                                        } else {
                                                                                          orderModel.acNonAcCharges = driverModel.vehicleInformation?.nonAcPerKmRate;
                                                                                        }
                                                                                        await ApiRepository().updateOrder(orderModel.id!, orderModel.toJson());

                                                                                        await SendNotification.sendOneNotification(
                                                                                            token: driverModel.fcmToken.toString(),
                                                                                            title: 'Ride Confirmed'.tr,
                                                                                            body:
                                                                                                'Your ride request has been accepted by the passenger. Please proceed to the pickup location.'
                                                                                                    .tr,
                                                                                            payload: {});
                                                                                        
                                                                                        // Navigate to Live Tracking Screen when driver is accepted
                                                                                        if (Constant.mapType == "inappmap") {
                                                                                          Get.off(() => LiveTrackingScreen(), arguments: {
                                                                                            "orderModel": orderModel,
                                                                                            "type": "orderModel",
                                                                                          });
                                                                                        } else {
                                                                                          Get.back();
                                                                                        }
                                                                                      },
                                                                                    ),
                                                                                  )
                                                                                ],
                                                                              ),
                                                                            )
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    );
                                                                  }
                                                                default:
                                                                  return Text('Error'.tr);
                                                              }
                                                            });
                                                      }
                                                    default:
                                                      return Text('Error'.tr);
                                                  }
                                                });
                                          },
                                        ),
                                      )
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        });
  }
}
