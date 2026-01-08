// import removed - not needed
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/active_order_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/ui/chat_screen/chat_screen.dart';
import 'package:driver/ui/home_screens/live_tracking_screen.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/utils/order_stream_adapter.dart';
import 'package:driver/utils/utils.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class ActiveOrderScreen extends StatelessWidget {
  const ActiveOrderScreen({Key? key}) : super(key: key);
  
  static final ApiRepository _api = ApiRepository();
  
  final ApiRepository _api = ApiRepository();
  
  final ApiRepository _api = ApiRepository();

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetBuilder<ActiveOrderController>(
        init: ActiveOrderController(),
        builder: (controller) {
          return FutureBuilder<String?>(
            future: ApiService.instance.getUserId(),
            builder: (context, userIdSnapshot) {
              if (!userIdSnapshot.hasData || userIdSnapshot.data == null) {
                return Constant.loader();
              }
              return StreamBuilder<List<OrderModel>>(
                stream: OrderStreamAdapter.getOrdersStream(
                  driverId: userIdSnapshot.data!,
                  statuses: [
                    Constant.rideInProgress,
                    Constant.rideActive,
                    Constant.rideHoldAccepted,
                    Constant.rideHold,
                  ],
                  useApi: true,
                ),
            builder: (BuildContext context, AsyncSnapshot<List<OrderModel>> snapshot) {
              log('📊 [ActiveOrderScreen] Stream state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, hasError: ${snapshot.hasError}');
              
              if (snapshot.hasError) {
                log('❌ [ActiveOrderScreen] Stream error: ${snapshot.error}');
                return Text('Something went wrong'.tr);
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                log('⏳ [ActiveOrderScreen] Waiting for data...');
                return Constant.loader(context);
              }
              final orders = snapshot.data ?? [];
              log('✅ [ActiveOrderScreen] Loaded ${orders.length} active orders');
              return orders.isEmpty
                  ? Center(
                      child: Text("No active rides Found".tr),
                    )
                  : ListView.builder(
                      itemCount: orders.length,
                      scrollDirection: Axis.vertical,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        OrderModel orderModel = orders[index];
                        return InkWell(
                          onTap: () {
                            if (Constant.mapType == "inappmap") {
                              if (orderModel.status == Constant.rideActive || orderModel.status == Constant.rideInProgress) {
                                Get.to(const LiveTrackingScreen(), arguments: {
                                  "orderModel": orderModel,
                                  "type": "orderModel",
                                });
                              }
                            } else {
                              if (orderModel.status == Constant.rideInProgress) {
                                if (orderModel.destinationLocationLAtLng != null && 
                                    orderModel.destinationLocationLAtLng!.latitude != null &&
                                    orderModel.destinationLocationLAtLng!.longitude != null) {
                                  Utils.redirectMap(
                                      latitude: orderModel.destinationLocationLAtLng!.latitude!,
                                      longLatitude: orderModel.destinationLocationLAtLng!.longitude!,
                                      name: orderModel.destinationLocationName.toString());
                                }
                              } else {
                                if (orderModel.sourceLocationLAtLng != null &&
                                    orderModel.sourceLocationLAtLng!.latitude != null &&
                                    orderModel.sourceLocationLAtLng!.longitude != null) {
                                  Utils.redirectMap(
                                      latitude: orderModel.sourceLocationLAtLng!.latitude!,
                                      longLatitude: orderModel.sourceLocationLAtLng!.longitude!,
                                      name: orderModel.destinationLocationName.toString());
                                }
                              }
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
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
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                child: Column(
                                  children: [
                                    UserView(
                                      userId: orderModel.userId,
                                      amount: orderModel.finalRate,
                                      distance: orderModel.distance,
                                      distanceType: orderModel.distanceType,
                                      isAcOrNonAc: (orderModel.service != null && orderModel.service!.isAcNonAc == false) ? null : orderModel.isAcSelected,
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 5),
                                      child: Divider(),
                                    ),
                                    LocationView(
                                      sourceLocation: orderModel.sourceLocationName.toString(),
                                      destinationLocation: orderModel.destinationLocationName.toString(),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: orderModel.status == Constant.rideInProgress
                                              ? ButtonThem.buildBorderButton(
                                                  context,
                                                  title: "Complete Ride".tr,
                                                  btnHeight: 44,
                                                  iconVisibility: false,
                                                  onPress: () async {
                                                    orderModel.status = Constant.rideComplete;

                                                    await ActiveOrderScreen.ActiveOrderScreen._api.getCustomer(orderModel.userId.toString()).then((value) async {
                                                      if (value != null) {
                                                        if (value.fcmToken != null) {
                                                          Map<String, dynamic> playLoad = <String, dynamic>{"type": "city_order_complete", "orderId": orderModel.id};

                                                          await SendNotification.sendOneNotification(
                                                              token: value.fcmToken.toString(),
                                                              title: 'Ride complete!'.tr,
                                                              body: 'Please complete your payment.'.tr,
                                                              payload: playLoad);
                                                        }
                                                      }
                                                    });

                                                    await ActiveOrderScreen.ActiveOrderScreen._api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
                                                      if (value == true) {
                                                        ShowToastDialog.showToast("Ride Complete successfully".tr);
                                                        controller.homeController.selectedIndex.value = 3;
                                                      }
                                                    });
                                                  },
                                                )
                                              : orderModel.status == Constant.rideHold || orderModel.status == Constant.rideHoldAccepted
                                                  ? SizedBox.shrink()
                                                  : ButtonThem.buildBorderButton(
                                                      context,
                                                      title: "Pickup Customer".tr,
                                                      btnHeight: 44,
                                                      iconVisibility: false,
                                                      onPress: () async {
                                                        showDialog(context: context, builder: (BuildContext context) => otpDialog(context, controller, orderModel));
                                                      },
                                                    ),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Row(
                                          children: [
                                            InkWell(
                                              onTap: () async {
                                                UserModel? customer = await ActiveOrderScreen.ActiveOrderScreen._api.getCustomer(orderModel.userId.toString());
                                                DriverUserModel? driver = await ActiveOrderScreen.ActiveOrderScreen._api.getCurrentDriver();

                                                if (driver == null || customer == null) {
                                                  ShowToastDialog.showToast("User information not available".tr);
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
                                                UserModel? customer = await ActiveOrderScreen.ActiveOrderScreen._api.getCustomer(orderModel.userId.toString());
                                                if (customer == null || customer.countryCode == null || customer.phoneNumber == null) {
                                                  ShowToastDialog.showToast("Customer phone number not available".tr);
                                                  return;
                                                }
                                                Constant.makePhoneCall("${customer.countryCode}${customer.phoneNumber}");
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
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    orderModel.status.toString() == Constant.rideHold
                                        ? Align(
                                            alignment: Alignment.topLeft,
                                            child: Text("Do you want to Accept or Reject the Hold request?".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                          )
                                        : SizedBox.shrink(),
                                    orderModel.status.toString() == Constant.rideHold
                                        ? Row(
                                            children: [
                                              Expanded(
                                                child: ButtonThem.buildBorderButton(
                                                  context,
                                                  title: "Reject".tr,
                                                  btnHeight: 45,
                                                  iconVisibility: false,
                                                  onPress: () async {
                                                    ShowToastDialog.showLoader("Please wait...".tr);
                                                    orderModel.status = Constant.rideInProgress;

                                                    await ActiveOrderScreen.ActiveOrderScreen._api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
                                                      if (value == true) {
                                                        ShowToastDialog.closeLoader();
                                                        ShowToastDialog.showToast("Ride hold request has been rejected.".tr);
                                                      }
                                                    });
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
                                                    ShowToastDialog.showLoader("Please wait...".tr);
                                                    orderModel.status = Constant.rideHoldAccepted;
                                                    orderModel.acceptHoldTime = DateTime.now();

                                                    await ActiveOrderScreen.ActiveOrderScreen._api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
                                                      if (value == true) {
                                                        ShowToastDialog.closeLoader();
                                                        ShowToastDialog.showToast("Ride has been put on hold.".tr);
                                                      }
                                                    });
                                                    await ActiveOrderScreen.ActiveOrderScreen._api.getCustomer(orderModel.userId.toString()).then((value) async {
                                                      if (value != null) {
                                                        await SendNotification.sendOneNotification(
                                                            token: value.fcmToken.toString(),
                                                            title: 'Ride Hold Accepted'.tr,
                                                            body: 'Driver has accepted your ride hold request'.tr,
                                                            payload: {});
                                                      }
                                                    });
                                                  },
                                                ),
                                              )
                                            ],
                                          )
                                        : SizedBox.shrink(),
                                    orderModel.status.toString() == Constant.rideHoldAccepted
                                        ? ButtonThem.buildButton(
                                            context,
                                            title: "End Hold".tr,
                                            btnHeight: 45,
                                            onPress: () async {
                                              ShowToastDialog.showLoader("Please wait...".tr);
                                              orderModel.status = Constant.rideInProgress;
                                              
                                              if (orderModel.acceptHoldTime == null) {
                                                ShowToastDialog.closeLoader();
                                                ShowToastDialog.showToast("Hold time information not available".tr);
                                                return;
                                              }
                                              
                                              DateTime acceptTime = orderModel.acceptHoldTime!;
                                              int rideHoldTimeInSeconds = DateTime.now().difference(acceptTime).inSeconds;
                                              int rideHoldTimeInMinutes = (rideHoldTimeInSeconds / 60).ceil();

                                              if (orderModel.service == null) {
                                                ShowToastDialog.closeLoader();
                                                ShowToastDialog.showToast("Service information not available".tr);
                                                return;
                                              }
                                              
                                              int chargePerInterval = int.parse(orderModel.service!.holdingMinuteCharge.toString());
                                              int holdingInterval = int.parse(orderModel.service!.holdingMinute.toString());

                                              int intervals = rideHoldTimeInMinutes ~/ holdingInterval;
                                              int extraTime = rideHoldTimeInMinutes % holdingInterval;

                                              int totalHoldingCharges = intervals * chargePerInterval;

                                              if (extraTime > 0 || rideHoldTimeInSeconds % 60 > 0) {
                                                totalHoldingCharges += chargePerInterval;
                                              }
                                              orderModel.acceptHoldTime = null;
                                              orderModel.rideHoldTimeMinutes = rideHoldTimeInMinutes.toString();
                                              orderModel.totalHoldingCharges = totalHoldingCharges.toString();

                                              await ActiveOrderScreen.ActiveOrderScreen._api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
                                                if (value == true) {
                                                  ShowToastDialog.closeLoader();
                                                  ShowToastDialog.showToast("Ride hold has ended".tr);
                                                }
                                              });
                                              await ActiveOrderScreen.ActiveOrderScreen._api.getCustomer(orderModel.userId.toString()).then((value) async {
                                                if (value != null) {
                                                  await SendNotification.sendOneNotification(
                                                      token: value.fcmToken.toString(), title: 'Ride Hold Ended'.tr, body: 'Driver has ended the ride hold.'.tr, payload: {});
                                                }
                                              });
                                            },
                                          )
                                        : SizedBox.shrink(),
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
          );
        });
  }

  otpDialog(BuildContext context, ActiveOrderController controller, OrderModel orderModel) {
    return _OTPDialogWidget(orderModel: orderModel);
  }
}

// Separate StatefulWidget for OTP Dialog to properly manage TextEditingController
class _OTPDialogWidget extends StatefulWidget {
  final OrderModel orderModel;
  
  const _OTPDialogWidget({required this.orderModel});

  @override
  State<_OTPDialogWidget> createState() => _OTPDialogWidgetState();
}

class _OTPDialogWidgetState extends State<_OTPDialogWidget> {
  late TextEditingController _otpTextController;

  @override
  void initState() {
    super.initState();
    _otpTextController = TextEditingController();
  }

  @override
  void dispose() {
    _otpTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 10,
            ),
            Text("OTP verify from customer".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: PinCodeTextField(
                length: 6,
                appContext: context,
                keyboardType: TextInputType.phone,
                pinTheme: PinTheme(
                  fieldHeight: 40,
                  fieldWidth: 40,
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
                controller: _otpTextController,
                onCompleted: (v) async {},
                onChanged: (value) {},
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            ButtonThem.buildButton(context, title: "OTP verify".tr, onPress: () async {
              if (widget.orderModel.otp.toString() == _otpTextController.text) {
                Navigator.of(context).pop();
                ShowToastDialog.showLoader("Please wait...".tr);
                widget.orderModel.status = Constant.rideInProgress;

                await ActiveOrderScreen.ActiveOrderScreen._api.getCustomer(widget.orderModel.userId.toString()).then((value) async {
                  if (value != null) {
                    await SendNotification.sendOneNotification(
                        token: value.fcmToken.toString(),
                        title: 'Ride Started'.tr,
                        body: 'The ride has officially started. Please follow the designated route to the destination.'.tr,
                        payload: {});
                  }
                });

                await ActiveOrderScreen.ActiveOrderScreen._api.updateOrder(widget.orderModel.id!, widget.orderModel.toJson()).then((value) {
                  if (value == true) {
                    ShowToastDialog.closeLoader();
                    ShowToastDialog.showToast("Customer pickup successfully".tr);
                  }
                });
              } else {
                ShowToastDialog.showToast(
                  "OTP Invalid".tr,
                );
              }
            }),
            const SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
  }
}
