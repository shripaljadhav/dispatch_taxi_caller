import 'dart:async';
import 'package:customer/constant/constant.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/services/api_repository.dart';
import 'package:get/get.dart';

class CompleteOrderController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  RxBool isLoading = true.obs;
  Timer? _orderPollingTimer;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  @override
  void onClose() {
    _orderPollingTimer?.cancel();
    super.onClose();
  }

  /// Poll order updates to keep status current (only if order is not completed)
  void _startOrderPolling(String orderId) {
    _orderPollingTimer?.cancel();
    // Use longer interval (10 seconds) to reduce API calls and page reloads
    _orderPollingTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      // Stop polling if order is completed
      if (orderModel.value.status == Constant.rideComplete || 
          orderModel.value.status == 'Ride Completed') {
        _orderPollingTimer?.cancel();
        return;
      }
      
      try {
        final updatedOrder = await _api.getOrderById(orderId);
        if (updatedOrder != null) {
          // Only update status, preserve all other data from original order
          final currentOrder = orderModel.value;
          final oldStatus = currentOrder.status;
          
          // Update only status and payment status
          orderModel.value.status = updatedOrder.status ?? currentOrder.status;
          orderModel.value.paymentStatus = updatedOrder.paymentStatus ?? currentOrder.paymentStatus;
          
          // Only update fields if they're actually different and not null/empty
          if (updatedOrder.finalRate != null && 
              updatedOrder.finalRate!.isNotEmpty && 
              updatedOrder.finalRate != '0.0' &&
              updatedOrder.finalRate != currentOrder.finalRate) {
            orderModel.value.finalRate = updatedOrder.finalRate;
          }
          
          // Recalculate amounts only if status changed
          if (oldStatus != orderModel.value.status) {
            calculateAmount();
          }
          
          update();
        }
      } catch (e) {
        print('⚠️ [CompleteOrderController] Error polling order: $e');
        // Stop polling on error to avoid continuous failures
        _orderPollingTimer?.cancel();
      }
    });
  }

  getDriver() async {
    // Load driver info from API
    final driver = await _api.getDriver(orderModel.value.driverId.toString());
    if (driver != null) {
      driverModel.value = driver;
    }
  }

  Rx<OrderModel> orderModel = OrderModel().obs;
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;

  RxString couponAmount = "0.0".obs;

  // double calculateAmount() {
  //   RxString taxAmount = "0.0".obs;
  //   if (orderModel.value.taxList != null) {
  //     for (var element in orderModel.value.taxList!) {
  //       taxAmount.value = (double.parse(taxAmount.value) +
  //               Constant().calculateTax(
  //                   amount:
  //                       (double.parse(orderModel.value.finalRate.toString()) -
  //                               double.parse(couponAmount.value.toString()))
  //                           .toString(),
  //                   taxModel: element))
  //           .toStringAsFixed(Constant.currencyModel!.decimalDigits!);
  //     }
  //   }
  //   String totalHoldingCharge = orderModel.value.totalHoldingCharges != null
  //       ? orderModel.value.totalHoldingCharges.toString()
  //       : "0.0";
  //   return (double.parse(orderModel.value.finalRate.toString()) -
  //           double.parse(couponAmount.value.toString())) +
  //       double.parse(totalHoldingCharge.toString()) +
  //       double.parse(taxAmount.value);
  // }

  RxDouble amount = 0.0.obs;
  RxDouble subTotal = 0.0.obs;
  RxDouble total = 0.0.obs;
  RxDouble taxAmount = 0.0.obs;
  RxString startNightTime = "".obs;
  RxString endNightTime = "".obs;
  RxDouble totalNightFare = 0.0.obs;
  RxDouble totalChargeOfMinute = 0.0.obs;
  RxDouble basicFareCharge = 0.0.obs;
  RxDouble holdingCharge = 0.0.obs;
  DateTime currentTime = DateTime.now();
  DateTime currentDate = DateTime.now();
  DateTime startNightTimeString = DateTime.now();
  DateTime endNightTimeString = DateTime.now();

  calculateAmount() async {
    String formatTime(String? time) {
      if (time == null || !time.contains(":")) {
        return "00:00";
      }
      List<String> parts = time.split(':');
      if (parts.length != 2) return "00:00";
      return "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
    }

    startNightTime.value = formatTime(orderModel.value.service!.startNightTime);
    endNightTime.value = formatTime(orderModel.value.service!.endNightTime);

    List<String> startParts = startNightTime.split(':');
    List<String> endParts = endNightTime.split(':');

    startNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(startParts[0]), int.parse(startParts[1]));
    endNightTimeString = DateTime(currentDate.year, currentDate.month, currentDate.day, int.parse(endParts[0]), int.parse(endParts[1]));

    double durationValueInMinutes = convertToMinutes(orderModel.value.duration.toString());
    double distance = double.tryParse(orderModel.value.distance.toString()) ?? 0.0;
    double nonAcChargeValue = 0.0;
    double acChargeValue = 0.0;
    double kmCharge = 0.0;

    if (orderModel.value.driverId != null && orderModel.value.driverId!.isNotEmpty) {
      nonAcChargeValue = double.tryParse(driverModel.value.vehicleInformation!.nonAcPerKmRate.toString()) ?? 0.0;
      acChargeValue = double.tryParse(driverModel.value.vehicleInformation!.nonAcPerKmRate.toString()) ?? 0.0;
      kmCharge = double.tryParse(driverModel.value.vehicleInformation!.perKmRate ?? '0.0') ?? 0.0;
    } else {
      nonAcChargeValue = double.tryParse(orderModel.value.service!.nonAcCharge.toString()) ?? 0.0;
      acChargeValue = double.tryParse(orderModel.value.service!.acCharge.toString()) ?? 0.0;
      kmCharge = double.tryParse(orderModel.value.service!.kmCharge ?? '0.0') ?? 0.0;
    }

    totalChargeOfMinute.value = double.parse(durationValueInMinutes.toString()) * double.parse(orderModel.value.service!.perMinuteCharge.toString());
    basicFareCharge.value = double.parse(orderModel.value.service!.basicFareCharge.toString());
    holdingCharge.value = double.parse(orderModel.value.totalHoldingCharges.toString());
    if (distance <= double.parse(orderModel.value.service!.basicFare.toString())) {
      if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
        amount.value = amount.value * double.parse(orderModel.value.service!.nightCharge.toString());
      } else {
        amount.value = double.parse(orderModel.value.service!.basicFareCharge.toString());
      }
    } else {
      double distanceValue = double.tryParse(orderModel.value.distance.toString()) ?? 0.0;
      double basicFareValue = double.tryParse(orderModel.value.service!.basicFare.toString()) ?? 0.0;
      double extraDist = distanceValue - basicFareValue;

      double perKmCharge = orderModel.value.service!.isAcNonAc == true
          ? orderModel.value.isAcSelected == false
              ? nonAcChargeValue
              : acChargeValue
          : kmCharge;
      amount.value = (perKmCharge * extraDist);

      if (currentTime.isAfter(startNightTimeString) && currentTime.isBefore(endNightTimeString)) {
        totalChargeOfMinute.value = totalChargeOfMinute.value * double.parse(orderModel.value.service!.nightCharge.toString());
        basicFareCharge.value = basicFareCharge.value * double.parse(orderModel.value.service!.nightCharge.toString());
        holdingCharge.value = holdingCharge.value * double.parse(orderModel.value.service!.nightCharge.toString());
      }
    }

    if (orderModel.value.finalRate != null && orderModel.value.finalRate != '0.0') {
      amount.value = double.parse(orderModel.value.finalRate.toString()) - basicFareCharge.value - totalChargeOfMinute.value;
    } else {
      amount.value = amount.value * double.parse(orderModel.value.service!.nightCharge.toString());
    }

    subTotal.value = amount.value + basicFareCharge.value + totalChargeOfMinute.value + holdingCharge.value;

    if (orderModel.value.taxList != null) {
      for (var element in orderModel.value.taxList!) {
        taxAmount.value = taxAmount.value +
            Constant().calculateTax(amount: (double.parse(subTotal.value.toString()) - double.parse(couponAmount.value.toString())).toString(), taxModel: element);
      }
    }
    total.value = subTotal.value + taxAmount.value;
  }

  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null && argumentData['orderModel'] != null) {
      final passedOrder = argumentData['orderModel'] as OrderModel;
      orderModel.value = passedOrder;

      // Validate that order has required data
      if (orderModel.value.id == null || orderModel.value.id!.isEmpty) {
        print('⚠️ [CompleteOrderController] Order ID is missing');
        isLoading.value = false;
        update();
        return;
      }

      if (orderModel.value.coupon != null) {
        if (orderModel.value.coupon?.code != null) {
          if (orderModel.value.coupon!.type == "fix") {
            couponAmount.value = orderModel.value.coupon!.amount.toString();
          } else {
            couponAmount.value = ((double.parse(orderModel.value.finalRate.toString()) * double.parse(orderModel.value.coupon!.amount.toString())) / 100).toString();
          }
        }
      }
      
      // Only start polling if order is not completed (to avoid unnecessary API calls)
      final isCompleted = orderModel.value.status == Constant.rideComplete || 
                          orderModel.value.status == 'Ride Completed';
      
      if (!isCompleted && orderModel.value.id != null && orderModel.value.id!.isNotEmpty) {
        // Start polling with longer interval (10 seconds) to reduce API calls
        _startOrderPolling(orderModel.value.id!);
      }
    } else {
      print('⚠️ [CompleteOrderController] No orderModel in arguments');
    }
    
    await getDriver();
    calculateAmount();
    isLoading.value = false;
    update();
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
