// import removed - not needed
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/home_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/order/driverId_accept_reject.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/api/order_api_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/ui/home_screens/order_map_screen.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/auth_service.dart';
import 'package:driver/utils/ringtone_service.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:developer';

class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({super.key});
  
  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final ApiRepository _api = ApiRepository();
  Set<String> _seenOrderIds = {};
  StreamController<List<OrderModel>>? _ordersStreamController;
  Timer? _pollingTimer;
  
  /// Get nearby orders stream from API (replaces Firebase)
  Stream<List<OrderModel>> _getNearbyOrdersStream(DriverUserModel driverModel, double? latitude, double? longitude) {
    _ordersStreamController = StreamController<List<OrderModel>>.broadcast();
    
    // Start polling immediately
    _fetchNearbyOrders(driverModel, latitude, longitude);
    
    // Poll every 5 seconds for new orders
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _fetchNearbyOrders(driverModel, latitude, longitude);
    });
    
    return _ordersStreamController!.stream;
  }
  
  /// Fetch nearby orders from API
  Future<void> _fetchNearbyOrders(DriverUserModel driverModel, double? latitude, double? longitude) async {
    if (latitude == null || longitude == null) {
      log('⚠️ [NewOrdersScreen] No location available, skipping order fetch');
      _ordersStreamController?.add([]);
      return;
    }
    
    try {
      final apiService = ApiService.instance;
      
      // Don't send radius - let backend determine from tenant/global settings
      final response = await apiService.get<List<dynamic>>(
        '/mobile/driver/nearby-orders',
        queryParams: {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          // radius is determined by backend from tenant/global settings
        },
        requireAuth: true,
        parser: (data) {
          // ApiService already extracts 'data' field from response
          // So 'data' parameter is already the list of orders
          if (data is List) {
            return data;
          }
          // Fallback: if somehow we get the full response object
          if (data is Map && data['data'] is List) {
            return data['data'] as List;
          }
          log('⚠️ [NewOrdersScreen] Parser received unexpected data type: ${data.runtimeType}');
          return [];
        },
      );
      
      if (response.success && response.data != null) {
        log('📦 [NewOrdersScreen] Raw API response data: ${response.data}');
        log('📦 [NewOrdersScreen] Response data type: ${response.data.runtimeType}');
        log('📦 [NewOrdersScreen] Response data length: ${(response.data as List).length}');
        
        final orders = <OrderModel>[];
        for (var i = 0; i < (response.data as List).length; i++) {
          final orderData = response.data![i];
          try {
            log('🔍 [NewOrdersScreen] Parsing order ${i + 1}/${(response.data as List).length}');
            log('🔍 [NewOrdersScreen] Order data keys: ${(orderData as Map).keys.toList()}');
            
            // Use OrderApiModel to convert API response format to OrderModel
            final order = OrderApiModel.fromApiJson(orderData as Map<String, dynamic>);
            if (order != null) {
              log('✅ [NewOrdersScreen] Successfully parsed order: ${order.id}');
              orders.add(order);
            } else {
              log('⚠️ [NewOrdersScreen] OrderApiModel.fromApiJson returned null for order ${i + 1}');
            }
          } catch (e, stackTrace) {
            log('❌ [NewOrdersScreen] Error parsing order ${i + 1}: $e');
            log('❌ [NewOrdersScreen] Stack trace: $stackTrace');
          }
        }
        
        log('✅ [NewOrdersScreen] Fetched ${orders.length} nearby orders from API (out of ${(response.data as List).length} total)');
        _ordersStreamController?.add(orders);
      } else {
        log('⚠️ [NewOrdersScreen] API call failed: ${response.message}');
        _ordersStreamController?.add([]);
      }
    } catch (e) {
      log('❌ [NewOrdersScreen] Error fetching nearby orders: $e');
      _ordersStreamController?.add([]);
    }
  }
  
  @override
  void dispose() {
    _pollingTimer?.cancel();
    _ordersStreamController?.close();
    // Stream cleanup handled by controller
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<HomeController>(
        init: HomeController(),
        dispose: (state) {
          // Stream cleanup handled by controller
          // Stop ringing when leaving this screen
          RingtoneService.stopRinging();
        },
        builder: (controller) {
          return controller.isLoading.value
              ? Constant.loader(context)
              : controller.driverModel.value.isOnline == false
                  ? Center(
                      child: Text("You are Now offline so you can't get nearest order.".tr),
                    )
                  : StreamBuilder<List<OrderModel>>(
                      stream: _getNearbyOrdersStream(controller.driverModel.value, Constant.currentLocation?.latitude, Constant.currentLocation?.longitude),
                      builder: (context, snapshot) {
                        log('📊 [NewOrdersScreen] Stream state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, error: ${snapshot.hasError}');
                        
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          log('⏳ [NewOrdersScreen] Waiting for data...');
                          return Constant.loader(context);
                        }
                        if (!snapshot.hasData || (snapshot.data?.isEmpty ?? true)) {
                          log('ℹ️ [NewOrdersScreen] No orders found');
                          // Stop ringing if no orders
                          _seenOrderIds.clear();
                          RingtoneService.stopRinging();
                          return Center(
                            child: Text("New Rides Not found".tr),
                          );
                        } else {
                          // Check for new orders and trigger ringtone only for TRULY NEW orders
                          final currentOrders = snapshot.data!;
                          final currentOrderIds = currentOrders.map((o) => o.id.toString()).toSet();
                          
                          // Find new order IDs that we haven't seen before
                          final newOrderIds = currentOrderIds.difference(_seenOrderIds);
                          
                          // IMPORTANT: Only ring ONCE for the FIRST new order, not for all orders
                          // This prevents continuous ringing when multiple orders load at once
                          if (newOrderIds.isNotEmpty && controller.driverModel.value.isOnline == true) {
                            // Only ring if not already ringing (prevents multiple rings)
                            if (!RingtoneService.isRinging()) {
                              // Ring only for the FIRST new order
                              final firstNewOrderId = newOrderIds.first;
                              log("🔔 New order detected: $firstNewOrderId - starting ringtone (only once)");
                              RingtoneService.startRinging();
                            }
                            // Mark ALL new orders as seen immediately to prevent re-ringing
                            _seenOrderIds.addAll(newOrderIds);
                          } else if (currentOrders.isEmpty) {
                            // Stop ringing if no orders available
                            _seenOrderIds.clear();
                            RingtoneService.stopRinging();
                          } else {
                            // Update seen orders list (in case orders were removed)
                            _seenOrderIds = _seenOrderIds.intersection(currentOrderIds);
                          }
                          // ordersList = snapshot.data!;
                          return ListView.builder(
                            itemCount: snapshot.data!.length,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              OrderModel orderModel = snapshot.data![index];

                              DateTime currentTime = DateTime.now();
                              DateTime currentDate = DateTime.now();
                              DateTime startNightTimeString = DateTime.now();
                              DateTime endNightTimeString = DateTime.now();

                              double amount = 0.0;
                              double finalAmount = 0.0;
                              String startNightTime = "";
                              String endNightTime = "";
                              double totalNightFare = 0.0;
                              double totalChargeOfMinute = 0.0;
                              double basicFare = 0.0;

                              String formatTime(String? time) {
                                if (time == null || !time.contains(":")) {
                                  return "00:00";
                                }
                                List<String> parts = time.split(':');
                                if (parts.length != 2) return "00:00";
                                return "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
                              }

                              startNightTime = formatTime(orderModel.service!.startNightTime);
                              endNightTime = formatTime(orderModel.service!.endNightTime);

                              List<String> startParts = startNightTime.split(':');
                              List<String> endParts = endNightTime.split(':');

                              startNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(startParts[0]), int.parse(startParts[1]));
                              endNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(endParts[0]), int.parse(endParts[1]));

                              double durationValueInMinutes = convertToMinutes(orderModel.duration.toString());
                              double distance = double.tryParse(orderModel.distance.toString()) ?? 0.0;
                              double nonAcChargeValue = double.tryParse(controller.driverModel.value.vehicleInformation?.nonAcPerKmRate?.toString() ?? '0') ?? 0.0;
                              double acChargeValue = double.tryParse(controller.driverModel.value.vehicleInformation?.acPerKmRate?.toString() ?? '0') ?? 0.0;
                              double kmCharge = double.tryParse(controller.driverModel.value.vehicleInformation?.perKmRate?.toString() ?? '0') ?? 0.0;

                              totalChargeOfMinute = double.parse(durationValueInMinutes.toString()) * double.parse(orderModel.service!.perMinuteCharge.toString());
                              basicFare = double.parse(orderModel.service!.basicFareCharge.toString());

                              if (distance <= double.parse(orderModel.service!.basicFare.toString())) {
                                if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
                                  amount = amount * double.parse(orderModel.service!.nightCharge.toString());
                                } else {
                                  amount = double.parse(orderModel.service!.basicFareCharge.toString());
                                }
                              } else {
                                double distanceValue = double.tryParse(orderModel.distance.toString()) ?? 0.0;
                                double basicFareValue = double.tryParse(orderModel.service!.basicFare.toString()) ?? 0.0;
                                double extraDist = distanceValue - basicFareValue;

                                double perKmCharge = orderModel.service!.isAcNonAc == true
                                    ? orderModel.isAcSelected == false
                                        ? nonAcChargeValue
                                        : acChargeValue
                                    : kmCharge;
                                amount = (perKmCharge * extraDist);

                                if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
                                  amount = amount * double.parse(orderModel.service!.nightCharge.toString());
                                  totalChargeOfMinute = totalChargeOfMinute * double.parse(orderModel.service!.nightCharge.toString());
                                  basicFare = basicFare * double.parse(orderModel.service!.nightCharge.toString());
                                }
                              }

                              finalAmount = amount + basicFare + totalChargeOfMinute;

                              return _RedesignedRequestCard(
                                orderModel: orderModel,
                                finalAmount: finalAmount,
                                themeChange: themeChange,
                                controller: controller,
                                seenOrderIds: _seenOrderIds,
                                onSeen: (orderId) {
                                  _seenOrderIds.add(orderId);
                                },
                              );
                            },
                          );
                        }
                      });
        });
  }

  // Accept order directly when bidding is disabled
  Future<void> _acceptOrderDirectly(BuildContext context, HomeController homeController, OrderModel orderModel, double finalAmount) async {
    if ((double.tryParse(homeController.driverModel.value.walletAmount?.toString() ?? '0') ?? 0.0) < 
        (double.tryParse(Constant.minimumDepositToRideAccept ?? '0') ?? 0.0)) {
      ShowToastDialog.showToast(
          "You have to minimum ${Constant.amountShow(amount: Constant.minimumDepositToRideAccept.toString())} wallet amount to Accept Order".tr);
      return;
    }

    ShowToastDialog.showLoader("Please wait".tr);
    
    try {
      // Get full order details
      OrderModel? fullOrder = await _api.getOrderById(orderModel.id.toString());
      if (fullOrder == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Order not found".tr);
        return;
      }

      // Get driver model
      DriverUserModel? driverModel = await _api.getCurrentDriver();
      if (driverModel == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Driver profile not found".tr);
        return;
      }

      // Check if vehicle information exists
      if (driverModel.vehicleInformation == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Please complete your vehicle information first".tr);
        return;
      }

      // Set AC/Non-AC charges (null-safe)
      if (fullOrder.isAcSelected == true) {
        fullOrder.acNonAcCharges = driverModel.vehicleInformation?.acPerKmRate ?? '0';
      } else {
        fullOrder.acNonAcCharges = driverModel.vehicleInformation?.nonAcPerKmRate ?? '0';
      }

      // Auto-assign driver when bidding is disabled
      final driverId = await ApiService.instance.getUserId();
      fullOrder.driverId = driverId;
      fullOrder.status = Constant.rideActive;
      fullOrder.finalRate = finalAmount.toString();
      fullOrder.vehicleInformation = driverModel.vehicleInformation; // Already checked for null above
      fullOrder.acceptedDriverId = []; // Clear accepted drivers array
      
      await _api.updateOrder(fullOrder.id!, fullOrder.toJson());
      
      // Notify customer that driver has been assigned
      await _api.getCustomer(fullOrder.userId.toString()).then((value) async {
        if (value != null) {
          await SendNotification.sendOneNotification(
              token: value.fcmToken.toString(),
              title: 'Driver Assigned'.tr,
              body: 'A driver has been assigned to your ride.🚗'.tr,
              payload: {});
        }
      });

      // Update subscription orders if applicable
      if (driverModel.subscriptionTotalOrders != "-1") {
        driverModel.subscriptionTotalOrders = (int.parse(driverModel.subscriptionTotalOrders.toString()) - 1).toString();
        await _api.updateDriver(driverModel.id!, driverModel.toJson());
      }

      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Ride Accepted".tr);
      
      // Navigate to accepted orders tab
      homeController.selectedIndex.value = 1;
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Error accepting ride: ${e.toString()}".tr);
      log("Error accepting ride: $e");
    }
  }

  double convertToMinutes(String duration) {
    double durationValue = 0.0;

    try {
      final RegExp hoursRegex = RegExp(r"(\d+)\s*hour");
      final RegExp minutesRegex = RegExp(r"(\d+)\s*min");

      final Match? hoursMatch = hoursRegex.firstMatch(duration);
      if (hoursMatch != null) {
        int hours = int.parse(hoursMatch.group(1)!.trim());
        durationValue += hours * 60;
      }

      final Match? minutesMatch = minutesRegex.firstMatch(duration);
      if (minutesMatch != null) {
        int minutes = int.parse(minutesMatch.group(1)!.trim());
        durationValue += minutes;
      }
    } catch (e) {
      print("Exception: $e");
      throw FormatException("Invalid duration format: $duration");
    }

    return durationValue;
  }
}

/// Redesigned Request Card with prominent fare, rating, distance, countdown timer
class _RedesignedRequestCard extends StatefulWidget {
  final OrderModel orderModel;
  final double finalAmount;
  final DarkThemeProvider themeChange;
  final HomeController controller;
  final Set<String> seenOrderIds;
  final Function(String) onSeen;

  const _RedesignedRequestCard({
    required this.orderModel,
    required this.finalAmount,
    required this.themeChange,
    required this.controller,
    required this.seenOrderIds,
    required this.onSeen,
  });

  @override
  State<_RedesignedRequestCard> createState() => _RedesignedRequestCardState();
}

class _RedesignedRequestCardState extends State<_RedesignedRequestCard> {
  int _countdown = 30;
  Timer? _countdownTimer;
  bool _isAccepted = false;
  bool _isRejected = false;
  UserModel? _customerModel;

  @override
  void initState() {
    super.initState();
    _loadCustomerData();
    _calculateInitialCountdown();
    _startCountdown();
  }
  
  /// Calculate initial countdown based on order creation time
  /// If order was created more than 30 seconds ago, set countdown to 0
  /// Otherwise, calculate remaining time
  void _calculateInitialCountdown() {
    if (widget.orderModel.createdDate != null) {
      final createdTime = widget.orderModel.createdDate!;
      final now = DateTime.now();
      final elapsedSeconds = now.difference(createdTime).inSeconds;
      
      if (elapsedSeconds >= 30) {
        // Order is already past timeout, set to 0
        _countdown = 0;
      } else {
        // Calculate remaining time
        _countdown = 30 - elapsedSeconds;
      }
    } else {
      // If no creation date, default to 30 seconds
      _countdown = 30;
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  final ApiRepository _api = ApiRepository();
  
  void _loadCustomerData() async {
    final customer = await _api.getCustomer(widget.orderModel.userId.toString());
    if (mounted) {
      setState(() {
        _customerModel = customer;
      });
    }
  }

  void _startCountdown() {
    // If countdown is already 0 (order expired), auto-decline immediately
    if (_countdown <= 0 && !_isAccepted && !_isRejected) {
      _autoDecline();
      return;
    }
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdown > 0 && !_isAccepted && !_isRejected) {
            _countdown--;
          } else {
            timer.cancel();
            if (_countdown == 0 && !_isAccepted && !_isRejected) {
              _autoDecline();
            }
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _autoDecline() async {
    if (_isAccepted || _isRejected) return;
    
    setState(() {
      _isRejected = true;
    });
    
    await RingtoneService.stopRinging();
    widget.onSeen(widget.orderModel.id.toString());
    ShowToastDialog.showToast("Ride auto-declined after 30 seconds".tr);
  }

  Future<void> _acceptOrder() async {
    if (_isAccepted || _isRejected) return;
    
    setState(() {
      _isAccepted = true;
    });
    
    _countdownTimer?.cancel();
    await RingtoneService.stopRinging();
    widget.onSeen(widget.orderModel.id.toString());
    
    // Calculate final amount
    DateTime currentTime = DateTime.now();
    DateTime currentDate = DateTime.now();
    double amount = 0.0;
    double totalChargeOfMinute = 0.0;
    double basicFare = 0.0;
    
    String formatTime(String? time) {
      if (time == null || !time.contains(":")) return "00:00";
      List<String> parts = time.split(':');
      if (parts.length != 2) return "00:00";
      return "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
    }
    
    String startNightTime = formatTime(widget.orderModel.service!.startNightTime);
    String endNightTime = formatTime(widget.orderModel.service!.endNightTime);
    
    List<String> startParts = startNightTime.split(':');
    List<String> endParts = endNightTime.split(':');
    
    DateTime startNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(startParts[0]), int.parse(startParts[1]));
    DateTime endNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(endParts[0]), int.parse(endParts[1]));
    
    double durationValueInMinutes = _convertToMinutes(widget.orderModel.duration.toString());
    double distance = double.tryParse(widget.orderModel.distance.toString()) ?? 0.0;
    double nonAcChargeValue = double.tryParse(widget.controller.driverModel.value.vehicleInformation?.nonAcPerKmRate?.toString() ?? '0') ?? 0.0;
    double acChargeValue = double.tryParse(widget.controller.driverModel.value.vehicleInformation?.acPerKmRate?.toString() ?? '0') ?? 0.0;
    double kmCharge = double.tryParse(widget.controller.driverModel.value.vehicleInformation?.perKmRate?.toString() ?? '0') ?? 0.0;
    
    totalChargeOfMinute = durationValueInMinutes * double.parse(widget.orderModel.service!.perMinuteCharge.toString());
    basicFare = double.parse(widget.orderModel.service!.basicFareCharge.toString());
    
    if (distance <= double.parse(widget.orderModel.service!.basicFare.toString())) {
      if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
        amount = amount * double.parse(widget.orderModel.service!.nightCharge.toString());
      } else {
        amount = double.parse(widget.orderModel.service!.basicFareCharge.toString());
      }
    } else {
      double distanceValue = double.tryParse(widget.orderModel.distance.toString()) ?? 0.0;
      double basicFareValue = double.parse(widget.orderModel.service!.basicFare.toString());
      double extraDist = distanceValue - basicFareValue;
      
      double perKmCharge = widget.orderModel.service!.isAcNonAc == true
          ? widget.orderModel.isAcSelected == false
              ? nonAcChargeValue
              : acChargeValue
          : kmCharge;
      amount = (perKmCharge * extraDist);
      
      if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
        amount = amount * double.parse(widget.orderModel.service!.nightCharge.toString());
        totalChargeOfMinute = totalChargeOfMinute * double.parse(widget.orderModel.service!.nightCharge.toString());
        basicFare = basicFare * double.parse(widget.orderModel.service!.nightCharge.toString());
      }
    }
    
    double calculatedFinalAmount = amount + basicFare + totalChargeOfMinute;
    
    await _acceptOrderDirectly(context, widget.controller, widget.orderModel, calculatedFinalAmount);
  }

  Future<void> _acceptOrderDirectly(BuildContext context, HomeController homeController, OrderModel orderModel, double finalAmount) async {
    if ((double.tryParse(homeController.driverModel.value.walletAmount?.toString() ?? '0') ?? 0.0) < 
        (double.tryParse(Constant.minimumDepositToRideAccept ?? '0') ?? 0.0)) {
      ShowToastDialog.showToast(
          "You have to minimum ${Constant.amountShow(amount: Constant.minimumDepositToRideAccept.toString())} wallet amount to Accept Order".tr);
      return;
    }

    ShowToastDialog.showLoader("Please wait".tr);
    
    try {
      OrderModel? fullOrder = await _api.getOrderById(orderModel.id.toString());
      if (fullOrder == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Order not found".tr);
        return;
      }

      DriverUserModel? driverModel = await _api.getCurrentDriver();
      if (driverModel == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Driver profile not found".tr);
        return;
      }

      // Check if vehicle information exists
      if (driverModel.vehicleInformation == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Please complete your vehicle information first".tr);
        return;
      }

      if (fullOrder.isAcSelected == true) {
        fullOrder.acNonAcCharges = driverModel.vehicleInformation?.acPerKmRate ?? '0';
      } else {
        fullOrder.acNonAcCharges = driverModel.vehicleInformation?.nonAcPerKmRate ?? '0';
      }

      final driverId = await ApiService.instance.getUserId();
      fullOrder.driverId = driverId;
      fullOrder.status = Constant.rideActive;
      fullOrder.finalRate = finalAmount.toString();
      fullOrder.vehicleInformation = driverModel.vehicleInformation; // Already checked for null above
      fullOrder.acceptedDriverId = [];
      
      await _api.updateOrder(fullOrder.id!, fullOrder.toJson());
      
      await _api.getCustomer(fullOrder.userId.toString()).then((value) async {
        if (value != null) {
          await SendNotification.sendOneNotification(
              token: value.fcmToken.toString(),
              title: 'Driver Assigned'.tr,
              body: 'A driver has been assigned to your ride.🚗'.tr,
              payload: {});
        }
      });

      if (driverModel.subscriptionTotalOrders != "-1") {
        driverModel.subscriptionTotalOrders = (int.parse(driverModel.subscriptionTotalOrders.toString()) - 1).toString();
        await _api.updateDriver(driverModel.id!, driverModel.toJson());
      }

      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Ride Accepted".tr);
      
      homeController.selectedIndex.value = 1;
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Error accepting ride: ${e.toString()}".tr);
      log("Error accepting ride: $e");
    }
  }

  void _rejectOrder() async {
    if (_isAccepted || _isRejected) return;
    
    setState(() {
      _isRejected = true;
    });
    
    _countdownTimer?.cancel();
    await RingtoneService.stopRinging();
    widget.onSeen(widget.orderModel.id.toString());
    ShowToastDialog.showToast("Ride Rejected".tr);
  }

  double _convertToMinutes(String duration) {
    double durationValue = 0.0;
    try {
      final RegExp hoursRegex = RegExp(r"(\d+)\s*hour");
      final RegExp minutesRegex = RegExp(r"(\d+)\s*min");
      final Match? hoursMatch = hoursRegex.firstMatch(duration);
      if (hoursMatch != null) {
        int hours = int.parse(hoursMatch.group(1)!.trim());
        durationValue += hours * 60;
      }
      final Match? minutesMatch = minutesRegex.firstMatch(duration);
      if (minutesMatch != null) {
        int minutes = int.parse(minutesMatch.group(1)!.trim());
        durationValue += minutes;
      }
    } catch (e) {
      print("Exception: $e");
    }
    return durationValue;
  }

  double _calculateFinalAmount() {
    if (widget.orderModel.service == null) return 0.0;
    
    DateTime currentTime = DateTime.now();
    DateTime currentDate = DateTime.now();
    double amount = 0.0;
    double totalChargeOfMinute = 0.0;
    double basicFare = 0.0;

    String formatTime(String? time) {
      if (time == null || !time.contains(":")) return "00:00";
      List<String> parts = time.split(':');
      if (parts.length != 2) return "00:00";
      return "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
    }

    String startNightTime = formatTime(widget.orderModel.service!.startNightTime);
    String endNightTime = formatTime(widget.orderModel.service!.endNightTime);

    List<String> startParts = startNightTime.split(':');
    List<String> endParts = endNightTime.split(':');

    DateTime startNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(startParts[0]), int.parse(startParts[1]));
    DateTime endNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(endParts[0]), int.parse(endParts[1]));

    double durationValueInMinutes = _convertToMinutes(widget.orderModel.duration.toString());
    double distance = double.tryParse(widget.orderModel.distance.toString()) ?? 0.0;
    double nonAcChargeValue = double.tryParse(widget.controller.driverModel.value.vehicleInformation?.nonAcPerKmRate.toString() ?? '0') ?? 0.0;
    double acChargeValue = double.tryParse(widget.controller.driverModel.value.vehicleInformation?.acPerKmRate.toString() ?? '0') ?? 0.0;
    double kmCharge = double.tryParse(widget.controller.driverModel.value.vehicleInformation?.perKmRate?.toString() ?? '0') ?? 0.0;

    totalChargeOfMinute = durationValueInMinutes * (double.tryParse(widget.orderModel.service!.perMinuteCharge.toString()) ?? 0.0);
    basicFare = double.tryParse(widget.orderModel.service!.basicFareCharge.toString()) ?? 0.0;

    final basicFareDistance = double.tryParse(widget.orderModel.service!.basicFare.toString()) ?? 0.0;
    if (distance <= basicFareDistance) {
      amount = basicFare;
      if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
        amount = amount * (double.tryParse(widget.orderModel.service!.nightCharge.toString()) ?? 1.0);
      }
    } else {
      double distanceValue = double.tryParse(widget.orderModel.distance.toString()) ?? 0.0;
      double basicFareValue = double.tryParse(widget.orderModel.service!.basicFare.toString()) ?? 0.0;
      double extraDist = distanceValue - basicFareValue;

      double perKmCharge = widget.orderModel.service!.isAcNonAc == true
          ? widget.orderModel.isAcSelected == false
              ? nonAcChargeValue
              : acChargeValue
          : kmCharge;
      amount = (perKmCharge * extraDist);

      if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
        amount = amount * (double.tryParse(widget.orderModel.service!.nightCharge.toString()) ?? 1.0);
        totalChargeOfMinute = totalChargeOfMinute * (double.tryParse(widget.orderModel.service!.nightCharge.toString()) ?? 1.0);
        basicFare = basicFare * (double.tryParse(widget.orderModel.service!.nightCharge.toString()) ?? 1.0);
      }
    }

    return amount + basicFare + totalChargeOfMinute;
  }

  @override
  Widget build(BuildContext context) {
    // Calculate final amount for display
    final calculatedAmount = widget.orderModel.service != null ? _calculateFinalAmount() : widget.finalAmount;
    final fareAmount = widget.orderModel.service?.offerRate == true
        ? calculatedAmount.toStringAsFixed(0)
        : widget.orderModel.offerRate ?? '0';
    
    final customerRating = _customerModel != null
        ? Constant.calculateReview(
            reviewCount: _customerModel!.reviewsCount ?? "0.0",
            reviewSum: _customerModel!.reviewsSum ?? "0.0")
        : "0.0";
    
    final pickupDistance = "${(double.tryParse(widget.orderModel.distance.toString()) ?? 0.0).toStringAsFixed(1)} ${widget.orderModel.distanceType ?? Constant.distanceType}";
    
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: widget.themeChange.getThem() ? AppColors.darkContainerBackground : AppColors.containerBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _countdown <= 10 ? Colors.red.withOpacity(0.5) : (widget.themeChange.getThem() ? AppColors.darkContainerBorder : AppColors.containerBorder),
            width: _countdown <= 10 ? 2 : 1,
          ),
          boxShadow: widget.themeChange.getThem()
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Countdown Timer & Service Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _countdown <= 10
                    ? Colors.red.withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Service Type Icon
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.directions_car,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.orderModel.service?.title?.firstWhere(
                          (t) => t.type == Constant.getLanguage().code,
                          orElse: () => widget.orderModel.service!.title!.first,
                        ).title ?? 'Service',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  // Countdown Timer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _countdown <= 10 ? Colors.red : AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.timer,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$_countdown s',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Prominent Fare Display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fare'.tr,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Constant.amountShow(amount: fareAmount),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        // Customer Rating
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  customerRating,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Customer Rating'.tr,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Pickup Distance
                  Row(
                    children: [
                      Icon(Icons.location_on, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Pickup Distance: $pickupDistance'.tr,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  
                  // Pickup & Destination Addresses
                  LocationView(
                    sourceLocation: widget.orderModel.sourceLocationName.toString(),
                    destinationLocation: widget.orderModel.destinationLocationName.toString(),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Accept/Decline Buttons (Redesigned, Larger)
                  if (!Constant.biddingEnabled && !_isAccepted && !_isRejected) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red, width: 2),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _rejectOrder,
                                borderRadius: BorderRadius.circular(12),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.close, color: Colors.red, size: 24),
                                      const SizedBox(width: 8),
                                      Text(
                                        "Reject".tr,
                                        style: GoogleFonts.poppins(
                                          color: Colors.red,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Container(
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _acceptOrder,
                                borderRadius: BorderRadius.circular(12),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_circle, color: Colors.white, size: 24),
                                      const SizedBox(width: 8),
                                      Text(
                                        "Accept".tr,
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else if (_isAccepted) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "Ride Accepted".tr,
                            style: GoogleFonts.poppins(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_isRejected) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cancel, color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "Ride Rejected".tr,
                            style: GoogleFonts.poppins(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
