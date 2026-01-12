// import removed - not needed
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/active_order_controller.dart';
import 'package:driver/controller/driver_profile_controller.dart';
import 'package:driver/controller/earnings_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/ui/chat_screen/chat_screen.dart';
import 'package:driver/ui/home_screens/order_detail_screen.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/utils/profile_image_helper.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/order_polling_service.dart';
import 'package:driver/utils/order_stream_adapter.dart';
import 'package:driver/utils/utils.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class ActiveOrderScreen extends StatefulWidget {
  const ActiveOrderScreen({Key? key}) : super(key: key);

  @override
  State<ActiveOrderScreen> createState() => _ActiveOrderScreenState();
}

class _ActiveOrderScreenState extends State<ActiveOrderScreen> {
  final ApiRepository _api = ApiRepository();
  Stream<List<OrderModel>>? _ordersStream;
  String? _driverId;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initializeStream();
  }

  Future<void> _initializeStream() async {
    try {
      final driverId = await ApiService.instance.getUserId();
      if (driverId != null && driverId.isNotEmpty && mounted) {
        setState(() {
          _driverId = driverId;
          // Create stream only once - OrderPollingService will return existing stream if already created
          _ordersStream = OrderStreamAdapter.getOrdersStream(
            driverId: driverId,
            statuses: [
              'Driver Accepted', // Backend sets this when driver accepts
              'Driver Arrived', // Backend sets this when driver arrives
              'Ride Started', // Backend sets this when ride starts
              Constant.rideInProgress,
              Constant.rideActive,
              Constant.rideHoldAccepted,
              Constant.rideHold,
            ],
            useApi: true,
          );
          _isInitializing = false;
        });
      } else if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    } catch (e) {
      log('❌ [ActiveOrderScreen] Error initializing stream: $e');
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    if (_isInitializing) {
      return Constant.loader(context);
    }

    if (_driverId == null || _ordersStream == null) {
      return Center(child: Text('Unable to load orders'.tr));
    }

    return GetBuilder<ActiveOrderController>(
        init: ActiveOrderController(),
        builder: (controller) {
          return StreamBuilder<List<OrderModel>>(
                stream: _ordersStream,
            builder: (BuildContext context, AsyncSnapshot<List<OrderModel>> snapshot) {
              log('📊 [ActiveOrderScreen] Stream state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, hasError: ${snapshot.hasError}');
              
              if (snapshot.hasError) {
                log('❌ [ActiveOrderScreen] Stream error: ${snapshot.error}');
                return Text('Something went wrong'.tr);
              }
              final orders = snapshot.data ?? [];
              
              // Build stats bar (always show, even during loading)
              Widget statsBar = _buildStatsBar(context, orders.length);
              
              if (snapshot.connectionState == ConnectionState.waiting) {
                log('⏳ [ActiveOrderScreen] Waiting for data...');
                return Column(
                  children: [
                    statsBar,
                    Expanded(
                      child: Constant.loader(context),
                    ),
                  ],
                );
              }
              
              log('✅ [ActiveOrderScreen] Loaded ${orders.length} active orders');
              if (orders.isNotEmpty) {
                for (var order in orders) {
                  log('   📦 Order ${order.id}: status="${order.status}", driverId="${order.driverId}"');
                }
              } else {
                log('⚠️ [ActiveOrderScreen] No orders found. Driver ID: $_driverId');
                log('⚠️ [ActiveOrderScreen] Looking for statuses: Driver Accepted, Driver Arrived, Ride Started, Ride InProgress, Ride Active');
              }
              
              return orders.isEmpty
                  ? Column(
                      children: [
                        statsBar,
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("No active rides Found".tr),
                                const SizedBox(height: 10),
                                Text('Driver ID: $_driverId', style: const TextStyle(fontSize: 12)),
                                Text('Statuses: Driver Accepted, Driver Arrived, Ride Started', style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        statsBar,
                        Expanded(
                          child: ListView.builder(
                      itemCount: orders.length,
                      scrollDirection: Axis.vertical,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        OrderModel orderModel = orders[index];
                        return InkWell(
                          onTap: () {
                            // Navigate to order detail screen instead of map
                            Get.to(() => OrderDetailScreen(orderModel: orderModel));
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
                                          child: (orderModel.status == Constant.rideInProgress || orderModel.status == Constant.rideStarted || orderModel.status == 'Ride Started')
                                              ? ButtonThem.buildBorderButton(
                                                  context,
                                                  title: "Complete Ride".tr,
                                                  btnHeight: 44,
                                                  iconVisibility: false,
                                                  onPress: () async {
                                                    // Use proper API endpoint to complete ride
                                                    ShowToastDialog.showLoader("Please wait...".tr);
                                                    final success = await _api.completeRide(orderModel.id!);
                                                    
                                                    if (success) {
                                                      ShowToastDialog.closeLoader();
                                                      ShowToastDialog.showToast("Ride Complete successfully".tr);
                                                      controller.homeController.selectedIndex.value = 3;
                                                      
                                                      // Force immediate refresh of order stream
                                                      log('🔄 [ActiveOrderScreen] Forcing order stream refresh after ride completion...');
                                                      try {
                                                        final driverId = await ApiService.instance.getUserId();
                                                        if (driverId != null) {
                                                          await OrderPollingService.instance.forceRefresh(
                                                            driverId: driverId,
                                                            statuses: [
                                                              Constant.driverAccepted,
                                                              Constant.driverArrived,
                                                              Constant.rideStarted,
                                                              Constant.rideInProgress,
                                                              Constant.rideActive,
                                                              Constant.rideHoldAccepted,
                                                              Constant.rideHold,
                                                            ],
                                                          );
                                                          log('✅ [ActiveOrderScreen] Order stream refresh triggered after completion');
                                                        }
                                                      } catch (e) {
                                                        log('❌ [ActiveOrderScreen] Error forcing refresh: $e');
                                                      }
                                                    } else {
                                                      ShowToastDialog.closeLoader();
                                                      ShowToastDialog.showToast("Failed to complete ride".tr);
                                                    }
                                                  },
                                                )
                                              : orderModel.status == 'Driver Accepted'
                                                  ? ButtonThem.buildButton(
                                                      context,
                                                      title: "Arrive at Pickup".tr,
                                                      btnHeight: 44,
                                                      onPress: () async {
                                                        log('🚗 [ActiveOrderScreen] Arrive at Pickup clicked for order ${orderModel.id}');
                                                        ShowToastDialog.showLoader("Please wait...".tr);
                                                        final success = await _api.arriveOrder(orderModel.id!);
                                                        
                                                        if (success) {
                                                          log('✅ [ActiveOrderScreen] Arrive order API call successful');
                                                          ShowToastDialog.closeLoader();
                                                          ShowToastDialog.showToast("Arrived at pickup location".tr);
                                                          
                                                          // Force immediate refresh of order stream
                                                          // This ensures UI updates even if WebSocket message is delayed or not received
                                                          log('🔄 [ActiveOrderScreen] Forcing immediate order stream refresh...');
                                                          try {
                                                            final driverId = await ApiService.instance.getUserId();
                                                            if (driverId != null) {
                                                              await OrderPollingService.instance.forceRefresh(
                                                                driverId: driverId,
                                                                statuses: [
                                                                  Constant.driverAccepted,
                                                                  Constant.driverArrived,
                                                                  Constant.rideStarted,
                                                                  Constant.rideInProgress,
                                                                  Constant.rideActive,
                                                                  Constant.rideHoldAccepted,
                                                                  Constant.rideHold,
                                                                ],
                                                              );
                                                              log('✅ [ActiveOrderScreen] Order stream refresh triggered');
                                                            } else {
                                                              log('⚠️ [ActiveOrderScreen] Driver ID not available for refresh');
                                                            }
                                                          } catch (e) {
                                                            log('❌ [ActiveOrderScreen] Error forcing refresh: $e');
                                                          }
                                                        } else {
                                                          log('❌ [ActiveOrderScreen] Arrive order API call failed');
                                                          ShowToastDialog.closeLoader();
                                                          ShowToastDialog.showToast("Failed to update arrival status".tr);
                                                        }
                                                      },
                                                    )
                                              : orderModel.status == 'Driver Arrived'
                                                  ? ButtonThem.buildBorderButton(
                                                      context,
                                                      title: "Start Ride".tr,
                                                      btnHeight: 44,
                                                      onPress: () async {
                                                        showDialog(context: context, builder: (BuildContext context) => otpDialog(context, controller, orderModel));
                                                  },
                                                )
                                              : orderModel.status == Constant.rideHold || orderModel.status == Constant.rideHoldAccepted
                                                  ? SizedBox.shrink()
                                                  : ButtonThem.buildBorderButton(
                                                      context,
                                                      title: "Pickup Customer".tr,
                                                      btnHeight: 44,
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
                                                UserModel? customer = await _api.getCustomer(orderModel.userId.toString());
                                                DriverUserModel? driver = await _api.getCurrentDriver();

                                                if (driver == null || customer == null) {
                                                  ShowToastDialog.showToast("User information not available".tr);
                                                  return;
                                                }

                                                Get.to(() => ChatScreens(
                                                  driverId: driver.id,
                                                  customerId: customer.id,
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
                                                  onPress: () async {
                                                    ShowToastDialog.showLoader("Please wait...".tr);
                                                    orderModel.status = Constant.rideInProgress;

                                                    await _api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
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

                                                    await _api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
                                                      if (value == true) {
                                                        ShowToastDialog.closeLoader();
                                                        ShowToastDialog.showToast("Ride has been put on hold.".tr);
                                                      }
                                                    });
                                                    await _api.getCustomer(orderModel.userId.toString()).then((value) async {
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

                                              await _api.updateOrder(orderModel.id!, orderModel.toJson()).then((value) {
                                                if (value == true) {
                                                  ShowToastDialog.closeLoader();
                                                  ShowToastDialog.showToast("Ride hold has ended".tr);
                                                }
                                              });
                                              await _api.getCustomer(orderModel.userId.toString()).then((value) async {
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
                      }),
                    ),
                  ],
                );
                },
              );
        },
      );
  }
  
  /// Build stats bar showing Earnings, Rating, Rides Today (Ola/Uber style)
  Widget _buildStatsBar(BuildContext context, int activeRidesCount) {
    return GetX<EarningsController>(
      init: EarningsController(),
      builder: (earningsController) {
        // Load day earnings if not already loaded
        if (earningsController.selectedPeriod.value != 'day' && !earningsController.isLoading.value) {
          Future.microtask(() {
            if (earningsController.selectedPeriod.value != 'day' && !earningsController.isLoading.value) {
              earningsController.loadEarnings(period: 'day');
            }
          });
        }
        
        final todayEarnings = earningsController.selectedPeriod.value == 'day'
            ? earningsController.earningsData.value?.summary?.netEarnings ?? 0.0
            : 0.0;
        
        return GetX<DriverProfileController>(
          init: Get.put(DriverProfileController(), permanent: false),
          builder: (profileController) {
            // Load profile if not loaded
            if (profileController.driverProfile.value == null && !profileController.isLoading.value) {
              profileController.loadDriverProfile(showLoading: false);
            }
            
            double rating = 0.0;
            final driver = profileController.driverProfile.value;
            if (driver != null) {
              if (driver.reviewsCount != null && driver.reviewsCount != "0" && driver.reviewsCount != "0.0") {
                final reviewsCount = double.tryParse(driver.reviewsCount ?? '0') ?? 0.0;
                final reviewsSum = double.tryParse(driver.reviewsSum ?? '0') ?? 0.0;
                if (reviewsCount > 0) {
                  rating = reviewsSum / reviewsCount;
                }
              }
            }
            
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Today's Earnings
                  Expanded(
                    child: _buildStatItem(
                      context,
                      icon: Icons.attach_money,
                      label: "Today's Earnings".tr,
                      value: Constant.amountShow(amount: todayEarnings.toStringAsFixed(0)),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  // Rating
                  Expanded(
                    child: _buildStatItem(
                      context,
                      icon: Icons.star,
                      label: "Rating".tr,
                      value: rating > 0 ? rating.toStringAsFixed(1) : '0.0',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  // Active Rides
                  Expanded(
                    child: _buildStatItem(
                      context,
                      icon: Icons.directions_car,
                      label: "Active Rides".tr,
                      value: activeRidesCount.toString(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
  
  Widget _buildStatItem(BuildContext context, {required IconData icon, required String label, required String value}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.9),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  otpDialog(BuildContext context, ActiveOrderController controller, OrderModel orderModel) {
    return _OTPDialogWidget(
      orderModel: orderModel,
      onRideStarted: () {
        // Trigger rebuild of parent widget
        if (mounted) {
          setState(() {});
        }
      },
    );
  }
}

// Separate StatefulWidget for OTP Dialog to properly manage TextEditingController
class _OTPDialogWidget extends StatefulWidget {
  final OrderModel orderModel;
  final VoidCallback? onRideStarted;
  
  const _OTPDialogWidget({required this.orderModel, this.onRideStarted});

  @override
  State<_OTPDialogWidget> createState() => _OTPDialogWidgetState();
}

class _OTPDialogWidgetState extends State<_OTPDialogWidget> {
  late TextEditingController _otpTextController;
  final ApiRepository _api = ApiRepository();

  @override
  void initState() {
    super.initState();
    _otpTextController = TextEditingController();
  }

  @override
  void dispose() {
    // Safely dispose the controller
    if (!_otpTextController.hasListeners) {
      _otpTextController.dispose();
    } else {
      _otpTextController.removeListener(() {});
      _otpTextController.dispose();
    }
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
                length: 4,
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
              // Store OTP value before any navigation/dispose
              final otpValue = _otpTextController.text;
              
              if (widget.orderModel.otp.toString() == otpValue) {
                ShowToastDialog.showLoader("Please wait...".tr);

                // Use proper API endpoint to start ride
                final success = await _api.startRide(widget.orderModel.id!, otp: otpValue);
                
                if (success) {
                  ShowToastDialog.closeLoader();
                  ShowToastDialog.showToast("Ride started successfully".tr);
                  
                  // Force immediate refresh of order stream
                  log('🔄 [ActiveOrderScreen] Forcing order stream refresh after ride start...');
                  try {
                    final driverId = await ApiService.instance.getUserId();
                    if (driverId != null) {
                      await OrderPollingService.instance.forceRefresh(
                        driverId: driverId,
                        statuses: [
                          Constant.driverAccepted,
                          Constant.driverArrived,
                          Constant.rideStarted,
                          Constant.rideInProgress,
                          Constant.rideActive,
                          Constant.rideHoldAccepted,
                          Constant.rideHold,
                        ],
                      );
                      log('✅ [ActiveOrderScreen] Order stream refresh triggered after ride start');
                    }
                  } catch (e) {
                    log('❌ [ActiveOrderScreen] Error forcing refresh: $e');
                  }
                  
                  // Refresh order data and update status
                  final updatedOrder = await _api.getOrderById(widget.orderModel.id!);
                  if (updatedOrder != null) {
                    widget.orderModel.status = updatedOrder.status;
                    // Notify parent widget to rebuild
                    widget.onRideStarted?.call();
                  }
                  // Close dialog after all operations complete
                  if (mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                } else {
                  ShowToastDialog.closeLoader();
                  ShowToastDialog.showToast("Failed to start ride".tr);
                }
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
