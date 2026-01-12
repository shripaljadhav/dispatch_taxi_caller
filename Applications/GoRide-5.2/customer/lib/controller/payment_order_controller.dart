import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as maths;

// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/send_notification.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/coupon_model.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/payment_model.dart';
import 'package:customer/model/stripe_failed_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/model/wallet_transaction_model.dart';
import 'package:customer/payment/MercadoPagoScreen.dart';
import 'package:customer/payment/PayFastScreen.dart';
import 'package:customer/payment/createRazorPayOrderModel.dart';
import 'package:customer/payment/getPaytmTxtToken.dart';
import 'package:customer/payment/midtrans_screen.dart';
import 'package:customer/payment/paystack/orangePayScreen.dart';
import 'package:customer/payment/paystack/pay_stack_screen.dart';
import 'package:customer/payment/paystack/pay_stack_url_model.dart';
import 'package:customer/payment/paystack/paystack_url_genrater.dart';
import 'package:customer/payment/rozorpayConroller.dart';
import 'package:customer/payment/xenditModel.dart';
import 'package:customer/payment/xenditScreen.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/auth_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_paypal/flutter_paypal.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentOrderController extends GetxController {
  final ApiRepository _api = ApiRepository();

  RxBool isLoading = true.obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getArgument();
    getPaymentData();
    super.onInit();
  }

  Rx<OrderModel> orderModel = OrderModel().obs;

  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      orderModel.value = argumentData['orderModel'];
    }
    update();
  }

  Rx<PaymentModel> paymentModel = PaymentModel().obs;
  Rx<UserModel> userModel = UserModel().obs;
  Rx<DriverUserModel> driverUserModel = DriverUserModel().obs;

  RxString selectedPaymentMethod = "".obs;

  // Split Payment
  RxBool isSplitPaymentEnabled = false.obs;
  RxDouble walletAmountToUse = 0.0.obs;
  RxDouble cardAmountToPay = 0.0.obs;

  getPaymentData() async {
    try {
      final response =
          await ApiService.instance.get('/payment-methods', requireAuth: false);
      if (response.success && response.data != null) {
        paymentModel.value =
            PaymentModel.fromJson(response.data as Map<String, dynamic>);

        Stripe.publishableKey =
            paymentModel.value.strip!.clientpublishableKey.toString();
        Stripe.merchantIdentifier = 'United Cab';
        Stripe.instance.applySettings();
        setRef();
        
        // Auto-select payment method based on order's paymentType
        // Match by name (case-insensitive) to ensure correct selection
        final orderPaymentType = orderModel.value.paymentType?.toString().toLowerCase() ?? '';
        if (orderPaymentType.isNotEmpty) {
          // Try to match with available payment methods
          if (paymentModel.value.cash != null && 
              paymentModel.value.cash!.name.toString().toLowerCase() == orderPaymentType) {
            selectedPaymentMethod.value = paymentModel.value.cash!.name.toString();
          } else if (paymentModel.value.strip != null && 
                     paymentModel.value.strip!.name.toString().toLowerCase() == orderPaymentType) {
            selectedPaymentMethod.value = paymentModel.value.strip!.name.toString();
          } else if (paymentModel.value.wallet != null && 
                     paymentModel.value.wallet!.name.toString().toLowerCase() == orderPaymentType) {
            selectedPaymentMethod.value = paymentModel.value.wallet!.name.toString();
          } else if (paymentModel.value.razorpay != null && 
                     paymentModel.value.razorpay!.name.toString().toLowerCase() == orderPaymentType) {
            selectedPaymentMethod.value = paymentModel.value.razorpay!.name.toString();
          } else {
            // Fallback: use the order's paymentType directly
            selectedPaymentMethod.value = orderModel.value.paymentType.toString();
          }
          debugPrint('✅ [PaymentOrder] Auto-selected payment method: ${selectedPaymentMethod.value} (from order paymentType: ${orderModel.value.paymentType})');
        }

        razorPay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
        razorPay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWaller);
        razorPay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
      }
    } catch (e) {
      debugPrint('❌ Error loading payment data: $e');
    }

    UserModel? profile = await _api.getCurrentUser();
    if (profile != null) {
      userModel.value = profile;
    }

    final driver = await _api.getDriver(orderModel.value.driverId.toString());
    if (driver != null) {
      driverUserModel.value = driver;
    }

    calculateAmount();
    isLoading.value = false;
    update();
  }

  completeOrder() async {
    ShowToastDialog.showLoader("Please wait..");
    orderModel.value.paymentStatus = true;
    orderModel.value.paymentType = selectedPaymentMethod.value;
    orderModel.value.status = Constant.rideComplete;
    orderModel.value.coupon = selectedCouponModel.value;
    orderModel.value.updateDate = DateTime.now();

    WalletTransactionModel transactionModel = WalletTransactionModel(
        id: Constant.getUuid(),
        amount: total.value.toString(),
        createdDate: DateTime.now(),
        paymentType: selectedPaymentMethod.value,
        transactionId: orderModel.value.id,
        userId: orderModel.value.driverId.toString(),
        orderType: "city",
        userType: "driver",
        note: "Ride amount credited");

    try {
      await _api.createWalletTransaction(transactionModel);
      await _api.updateDriverWalletBalance(orderModel.value.driverId.toString(),
          double.parse(total.value.toString()));
    } catch (e) {
      debugPrint('❌ Error updating driver wallet: $e');
    }

    if (driverUserModel.value.subscriptionPlan!.id ==
        Constant.commissionSubscriptionID) {
      WalletTransactionModel adminCommissionWallet = WalletTransactionModel(
          id: Constant.getUuid(),
          amount:
              "-${Constant.calculateOrderAdminCommission(amount: (subTotal.value - double.parse(couponAmount.value)).toString(), adminCommission: orderModel.value.adminCommission)}",
          createdDate: DateTime.now(),
          paymentType: selectedPaymentMethod.value,
          transactionId: orderModel.value.id,
          orderType: "city",
          userType: "driver",
          userId: orderModel.value.driverId.toString(),
          note: "Admin commission debited");

      try {
        await _api.createWalletTransaction(adminCommissionWallet);
        final commissionAmount = Constant.calculateOrderAdminCommission(
            amount:
                (subTotal.value - double.parse(couponAmount.value)).toString(),
            adminCommission: orderModel.value.adminCommission);
        await _api.updateDriverWalletBalance(
            orderModel.value.driverId.toString(), -commissionAmount);
      } catch (e) {
        debugPrint('❌ Error updating admin commission: $e');
      }
    }

    if (driverUserModel.value.fcmToken != null) {
      Map<String, dynamic> playLoad = <String, dynamic>{
        "type": "city_order_payment_complete",
        "orderId": orderModel.value.id
      };

      await SendNotification.sendOneNotification(
          token: driverUserModel.value.fcmToken.toString(),
          title: 'Payment Received',
          body:
              '${userModel.value.fullName}  has paid ${Constant.amountShow(amount: total.value.toString())} for the completed ride.Check your earnings for details.',
          payload: playLoad);
    }

    try {
      await _api.updateReferralAmount(orderModel.value.id.toString());
    } catch (e) {
      debugPrint('❌ Error updating referral: $e');
    }

    try {
      await _api.updateOrder(
          orderModel.value.id.toString(), orderModel.value.toJson());
      if (true) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Ride Complete successfully");
      }
    } catch (e) {}
    ;
  }

  completeCashOrder() async {
    ShowToastDialog.showLoader("Please wait..");
    
    // Check if user is authenticated before proceeding
    var token = await ApiService.instance.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ [CashPayment] No token found, attempting to refresh...');
      // Try to refresh token if Firebase user exists
      final firebaseUser = await FirebaseAuth.instance.currentUser;
      if (firebaseUser != null) {
        try {
          final authService = AuthService.instance;
          final refreshed = await authService.refreshToken(userType: 'customer');
          if (refreshed) {
            token = await ApiService.instance.getToken();
            debugPrint('✅ [CashPayment] Token refreshed successfully');
          } else {
            ShowToastDialog.closeLoader();
            ShowToastDialog.showToast("Please log in again to continue.".tr);
            debugPrint('❌ [CashPayment] Token refresh failed');
            return;
          }
        } catch (e) {
          ShowToastDialog.closeLoader();
          ShowToastDialog.showToast("Please log in again to continue.".tr);
          debugPrint('❌ [CashPayment] Error refreshing token: $e');
          return;
        }
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Please log in again to continue.".tr);
        debugPrint('❌ [CashPayment] No Firebase user found');
        return;
      }
    }
    
    orderModel.value.paymentType = selectedPaymentMethod.value;
    orderModel.value.status = Constant.rideComplete;
    orderModel.value.coupon = selectedCouponModel.value;
    // For cash payment, paymentStatus remains false until driver confirms
    orderModel.value.paymentStatus = false;

    try {
      // Prepare order update data - only send necessary fields to avoid DateTime serialization issues
      final orderUpdateData = <String, dynamic>{
        'paymentType': orderModel.value.paymentType,
        'paymentStatus': orderModel.value.paymentStatus,
        'status': orderModel.value.status,
        if (orderModel.value.coupon != null) 'coupon': orderModel.value.coupon!.toJson(),
      };
      debugPrint('📦 [CashPayment] Order update payload: $orderUpdateData');
      debugPrint('📦 [CashPayment] Payment Type: ${orderModel.value.paymentType}');
      debugPrint('📦 [CashPayment] Payment Status: ${orderModel.value.paymentStatus}');
      debugPrint('📦 [CashPayment] Status: ${orderModel.value.status}');
      
      // Update order via API first
      final updateSuccess = await _api.updateOrder(
          orderModel.value.id.toString(), orderUpdateData);
      
      if (!updateSuccess) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Failed to update order. Please try again.".tr);
        debugPrint('❌ [CashPayment] Order update failed');
        return;
      }
      
      debugPrint('✅ [CashPayment] Order updated successfully');
      
      // Ensure driver data is loaded with FCM token
      if (driverUserModel.value.fcmToken == null || driverUserModel.value.fcmToken!.isEmpty) {
        debugPrint('⚠️ [CashPayment] Driver FCM token not loaded, fetching driver data...');
        final driver = await _api.getDriver(orderModel.value.driverId.toString());
        if (driver != null) {
          driverUserModel.value = driver;
          debugPrint('✅ [CashPayment] Driver data loaded, FCM token: ${driver.fcmToken != null && driver.fcmToken!.isNotEmpty ? "present" : "missing"}');
        }
      }
      
      // Send notification to driver about cash payment request
      if (driverUserModel.value.fcmToken != null && driverUserModel.value.fcmToken!.isNotEmpty) {
        Map<String, dynamic> playLoad = <String, dynamic>{
          "type": "cash_payment_request",
          "orderId": orderModel.value.id,
          "order_id": orderModel.value.id, // Also send snake_case for compatibility
          "amount": total.value.toString(),
        };

        debugPrint('📱 [CashPayment] Sending notification to driver');
        debugPrint('📱 [CashPayment] FCM Token: ${driverUserModel.value.fcmToken!.substring(0, 20)}...');
        debugPrint('📱 [CashPayment] Order ID: ${orderModel.value.id}');
        debugPrint('📱 [CashPayment] Amount: ${total.value}');
        
        final notificationSent = await SendNotification.sendOneNotification(
            token: driverUserModel.value.fcmToken.toString(),
            title: 'Cash Payment Request',
            body: '${userModel.value.fullName} has requested to pay ${Constant.amountShow(amount: total.value.toString())} in cash. Please confirm the payment.',
            payload: playLoad);
        
        if (notificationSent) {
          debugPrint('✅ [CashPayment] Notification sent successfully');
        } else {
          debugPrint('❌ [CashPayment] Failed to send notification');
        }
      } else {
        debugPrint('❌ [CashPayment] Driver FCM token is missing or empty');
        debugPrint('❌ [CashPayment] Driver ID: ${orderModel.value.driverId}');
        debugPrint('❌ [CashPayment] Driver FCM Token: ${driverUserModel.value.fcmToken}');
      }
      
      ShowToastDialog.closeLoader();
      Get.back();
      ShowToastDialog.showToast(
          "Your payment request sent to driver please wait to the conformation"
              .tr);
    } catch (e) {
      ShowToastDialog.closeLoader();
      debugPrint('❌ [CashPayment] Error: $e');
      debugPrint('❌ [CashPayment] Stack trace: ${StackTrace.current}');
      ShowToastDialog.showToast("Error sending payment request: $e");
    }
  }

  Rx<CouponModel> selectedCouponModel = CouponModel().obs;
  RxString couponAmount = "0.0".obs;

  RxDouble amount = 0.0.obs;
  RxDouble subTotal = 0.0.obs;
  RxDouble total = 0.0.obs;
  RxDouble taxAmount = 0.0.obs;
  RxString startNightTime = "".obs;
  RxString endNightTime = "".obs;
  RxDouble totalNightFare = 0.0.obs;
  RxDouble totalChargeOfMinute = 0.0.obs;
  RxDouble holdingCharge = 0.0.obs;
  RxDouble basicFareCharge = 0.0.obs;
  DateTime currentTime = DateTime.now();
  DateTime currentDate = DateTime.now();
  DateTime startNightTimeString = DateTime.now();
  DateTime endNightTimeString = DateTime.now();

  calculateAmount() async {
    taxAmount.value = 0.0;
    
    // Check if service exists, if not, use default values
    if (orderModel.value.service == null) {
      print('⚠️ [PaymentOrderController] Service is null, cannot calculate amount');
      amount.value = double.tryParse(orderModel.value.finalRate?.toString() ?? '0.0') ?? 0.0;
      subTotal.value = amount.value;
      total.value = amount.value;
      return;
    }
    
    String formatTime(String? time) {
      if (time == null || !time.contains(":")) {
        return "00:00";
      }
      List<String> parts = time.split(':');
      if (parts.length != 2) return "00:00";
      return "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
    }

    startNightTime.value = formatTime(orderModel.value.service?.startNightTime);
    endNightTime.value = formatTime(orderModel.value.service?.endNightTime);

    List<String> startParts = startNightTime.split(':');
    List<String> endParts = endNightTime.split(':');

    startNightTimeString = DateTime(currentDate.year, currentDate.month,
        currentDate.day, int.parse(startParts[0]), int.parse(startParts[1]));
    endNightTimeString = DateTime(currentDate.year, currentDate.month,
        currentDate.day, int.parse(endParts[0]), int.parse(endParts[1]));

    double durationValueInMinutes =
        convertToMinutes(orderModel.value.duration.toString());
    double distance =
        double.tryParse(orderModel.value.distance.toString()) ?? 0.0;
    double nonAcChargeValue = 0.0;
    double acChargeValue = 0.0;
    double kmCharge = 0.0;

    if (orderModel.value.driverId != null &&
        orderModel.value.driverId!.isNotEmpty &&
        driverUserModel.value.vehicleInformation != null) {
      nonAcChargeValue = double.tryParse(driverUserModel
              .value.vehicleInformation?.nonAcPerKmRate
              ?.toString() ?? '0.0') ??
          0.0;
      acChargeValue = double.tryParse(driverUserModel
              .value.vehicleInformation?.nonAcPerKmRate
              ?.toString() ?? '0.0') ??
          0.0;
      kmCharge = double.tryParse(
              driverUserModel.value.vehicleInformation?.perKmRate ?? '0.0') ??
          0.0;
    } else if (orderModel.value.service != null) {
      nonAcChargeValue =
          double.tryParse(orderModel.value.service!.nonAcCharge?.toString() ?? '0.0') ??
              0.0;
      acChargeValue =
          double.tryParse(orderModel.value.service!.acCharge?.toString() ?? '0.0') ?? 0.0;
      kmCharge =
          double.tryParse(orderModel.value.service!.kmCharge ?? '0.0') ?? 0.0;
    }

    // perMinuteCharge is String? in ServiceModel, so parse it
    double perMinuteChargeValue = double.tryParse(
        orderModel.value.service?.perMinuteCharge?.toString() ?? '0.0') ?? 0.0;
    totalChargeOfMinute.value =
        double.parse(durationValueInMinutes.toString()) * perMinuteChargeValue;
    basicFareCharge.value =
        double.tryParse(orderModel.value.service?.basicFareCharge?.toString() ?? '0.0') ?? 0.0;
    holdingCharge.value =
        double.tryParse(orderModel.value.totalHoldingCharges?.toString() ?? '0.0') ?? 0.0;
    
    double basicFare = double.tryParse(orderModel.value.service?.basicFare?.toString() ?? '0.0') ?? 0.0;
    
    if (distance <= basicFare) {
      if (currentTime.isAfter(startNightTimeString) &&
          currentTime.isBefore(endNightTimeString)) {
        double nightCharge = double.tryParse(orderModel.value.service?.nightCharge?.toString() ?? '1.0') ?? 1.0;
        amount.value = amount.value * nightCharge;
      } else {
        amount.value = basicFareCharge.value;
      }
    } else {
      double distanceValue =
          double.tryParse(orderModel.value.distance.toString()) ?? 0.0;
      double extraDist = distanceValue - basicFare;

      double perKmCharge = orderModel.value.service?.isAcNonAc == true
          ? orderModel.value.isAcSelected == false
              ? nonAcChargeValue
              : acChargeValue
          : kmCharge;
      amount.value = (perKmCharge * extraDist);

      if (currentTime.isAfter(startNightTimeString) &&
          currentTime.isBefore(endNightTimeString)) {
        double nightCharge = double.tryParse(orderModel.value.service?.nightCharge?.toString() ?? '1.0') ?? 1.0;
        totalChargeOfMinute.value = totalChargeOfMinute.value * nightCharge;
        basicFareCharge.value = basicFareCharge.value * nightCharge;
        holdingCharge.value = holdingCharge.value * nightCharge;
      }
    }

    // If finalRate is provided and valid, use it as the total (it already includes all charges)
    if (orderModel.value.finalRate != null &&
        orderModel.value.finalRate != '0.0' &&
        orderModel.value.finalRate!.isNotEmpty) {
      double finalRateValue = double.tryParse(orderModel.value.finalRate.toString()) ?? 0.0;
      if (finalRateValue > 0) {
        // finalRate is the TOTAL amount including all charges, so use it directly
        subTotal.value = finalRateValue;
        // Calculate amount by subtracting charges from total
        amount.value = finalRateValue - basicFareCharge.value - totalChargeOfMinute.value - holdingCharge.value;
        // Ensure amount is not negative
        if (amount.value < 0) {
          amount.value = 0.0;
        }
      } else {
        // If finalRate is 0 or invalid, use calculated amount
        subTotal.value = amount.value +
            basicFareCharge.value +
            totalChargeOfMinute.value +
            holdingCharge.value;
      }
    } else {
      // Use calculated amount
      subTotal.value = amount.value +
          basicFareCharge.value +
          totalChargeOfMinute.value +
          holdingCharge.value;
    }

    print("===>Subtotal${subTotal.value}");
    if (orderModel.value.taxList != null) {
      for (var element in orderModel.value.taxList!) {
        taxAmount.value = taxAmount.value +
            Constant().calculateTax(
                amount: (subTotal.value - double.parse(couponAmount.value))
                    .toString(),
                taxModel: element);
      }
    }
    total.value =
        (subTotal.value - double.parse(couponAmount.value)) + taxAmount.value;

    // Calculate split payment amounts if enabled
    if (isSplitPaymentEnabled.value) {
      final walletBalance =
          double.tryParse(userModel.value.walletAmount.toString()) ?? 0.0;
      walletAmountToUse.value =
          walletBalance >= total.value ? total.value : walletBalance;
      cardAmountToPay.value = total.value - walletAmountToUse.value;
    } else {
      walletAmountToUse.value = 0.0;
      cardAmountToPay.value = total.value;
    }
  }

  /// Toggle split payment and recalculate amounts
  void toggleSplitPayment() {
    isSplitPaymentEnabled.value = !isSplitPaymentEnabled.value;
    calculateAmount(); // Recalculate split amounts
  }

  /// Process split payment (wallet + card)
  Future<void> processSplitPayment(
      String cardPaymentMethod, BuildContext context) async {
    ShowToastDialog.showLoader("Processing payment...".tr);

    try {
      final walletBalance =
          double.tryParse(userModel.value.walletAmount.toString()) ?? 0.0;

      // Step 1: Deduct from wallet if there's wallet amount to use
      if (walletAmountToUse.value > 0 &&
          walletBalance >= walletAmountToUse.value) {
        WalletTransactionModel walletTransaction = WalletTransactionModel(
          id: Constant.getUuid(),
          amount: "-${walletAmountToUse.value.toString()}",
          createdDate: DateTime.now(),
          paymentType: "Wallet (Split Payment)",
          transactionId: orderModel.value.id,
          note: "Partial payment for ride".tr,
          orderType: "city",
          userType: "customer",
          userId: userModel.value.id.toString(),
        );

        await _api.createWalletTransaction(walletTransaction);
        await _api.updateWalletBalance(-walletAmountToUse.value);
      }

      // Step 2: Process card payment for remaining amount
      if (cardAmountToPay.value > 0) {
        if (cardPaymentMethod == paymentModel.value.strip!.name) {
          await stripeMakePayment(
              amount: cardAmountToPay.value
                  .toStringAsFixed(Constant.currencyModel!.decimalDigits!));
        } else if (cardPaymentMethod == paymentModel.value.paypal!.name) {
          await paypalPaymentSheet(
              cardAmountToPay.value
                  .toStringAsFixed(Constant.currencyModel!.decimalDigits!),
              context);
        } else if (cardPaymentMethod == paymentModel.value.payStack!.name) {
          await payStackPayment(cardAmountToPay.value
              .toStringAsFixed(Constant.currencyModel!.decimalDigits!));
        } else if (cardPaymentMethod == paymentModel.value.razorpay!.name) {
          RazorPayController()
              .createOrderRazorPay(
                  amount: cardAmountToPay.value.toInt(),
                  razorpayModel: paymentModel.value.razorpay)
              .then((value) {
            if (value == null) {
              ShowToastDialog.closeLoader();
              ShowToastDialog.showToast(
                  "Something went wrong, please contact admin.".tr);
            } else {
              CreateRazorPayOrderModel result = value;
              openCheckout(
                  amount: cardAmountToPay.value.toInt(), orderId: result.id);
            }
          });
        } else {
          ShowToastDialog.closeLoader();
          ShowToastDialog.showToast(
              "Selected payment method not supported for split payment".tr);
        }
      } else {
        // Full amount paid from wallet, complete order
        ShowToastDialog.closeLoader();
        completeOrder();
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Error processing split payment: $e".tr);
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

  // Strip
  Future<void> stripeMakePayment({required String amount}) async {
    log(double.parse(amount).toStringAsFixed(0));
    try {
      Map<String, dynamic>? paymentIntentData =
          await createStripeIntent(amount: amount);
      if (paymentIntentData!.containsKey("error")) {
        Get.back();
        ShowToastDialog.showToast(
            "Something went wrong, please contact admin.");
      } else {
        await Stripe.instance.initPaymentSheet(
            paymentSheetParameters: SetupPaymentSheetParameters(
                paymentIntentClientSecret: paymentIntentData['client_secret'],
                allowsDelayedPaymentMethods: false,
                googlePay: const PaymentSheetGooglePay(
                  merchantCountryCode: 'US',
                  testEnv: true,
                  currencyCode: "USD",
                ),
                style: ThemeMode.system,
                appearance: const PaymentSheetAppearance(
                  colors: PaymentSheetAppearanceColors(
                    primary: AppColors.primary,
                  ),
                ),
                merchantDisplayName: 'United Cab'));
        displayStripePaymentSheet(amount: amount);
      }
    } catch (e, s) {
      log("$e \n$s");
      ShowToastDialog.showToast("exception:$e \n$s");
    }
  }

  displayStripePaymentSheet({required String amount}) async {
    try {
      await Stripe.instance.presentPaymentSheet().then((value) {
        Get.back();
        ShowToastDialog.showToast("Payment successfully");
        completeOrder();
      });
    } on StripeException catch (e) {
      var lo1 = jsonEncode(e);
      var lo2 = jsonDecode(lo1);
      StripePayFailedModel lom = StripePayFailedModel.fromJson(lo2);
      ShowToastDialog.showToast(lom.error.message);
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
    }
  }

  createStripeIntent({required String amount}) async {
    try {
      Map<String, dynamic> body = {
        'amount': ((double.parse(amount) * 100).round()).toString(),
        'currency': "USD",
        'payment_method_types[]': 'card',
        "description": "Strip Payment",
        "shipping[name]": userModel.value.fullName,
        "shipping[address][line1]": "510 Townsend St",
        "shipping[address][postal_code]": "98140",
        "shipping[address][city]": "San Francisco",
        "shipping[address][state]": "CA",
        "shipping[address][country]": "US",
      };
      log(paymentModel.value.strip!.stripeSecret.toString());
      var stripeSecret = paymentModel.value.strip!.stripeSecret;
      var response = await http.post(
          Uri.parse('https://api.stripe.com/v1/payment_intents'),
          body: body,
          headers: {
            'Authorization': 'Bearer $stripeSecret',
            'Content-Type': 'application/x-www-form-urlencoded'
          });

      return jsonDecode(response.body);
    } catch (e) {
      log(e.toString());
    }
  }

  //mercadoo
  mercadoPagoMakePayment(
      {required BuildContext context, required String amount}) async {
    final headers = {
      'Authorization': 'Bearer ${paymentModel.value.mercadoPago!.accessToken}',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      "items": [
        {
          "title": "Test",
          "description": "Test Payment",
          "quantity": 1,
          "currency_id": "USD", // or your preferred currency
          "unit_price": double.parse(amount),
        }
      ],
      "payer": {"email": userModel.value.email},
      "back_urls": {
        "failure": "${Constant.globalUrl}payment/failure",
        "pending": "${Constant.globalUrl}payment/pending",
        "success": "${Constant.globalUrl}payment/success",
      },
      "auto_return": "approved"
      // Automatically return after payment is approved
    });

    final response = await http.post(
      Uri.parse("https://api.mercadopago.com/checkout/preferences"),
      headers: headers,
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      Get.to(MercadoPagoScreen(initialURl: data['init_point']))!.then((value) {
        if (value) {
          ShowToastDialog.showToast("Payment Successful!!");
          completeOrder();
        } else {
          ShowToastDialog.showToast("Payment UnSuccessful!!");
        }
      });
    } else {
      print('Error creating preference: ${response.body}');
      return null;
    }
  }

  //paypal
  paypalPaymentSheet(String amount, context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) => UsePaypal(
            sandboxMode:
                paymentModel.value.paypal!.isSandbox == true ? false : true,
            clientId: paymentModel.value.paypal!.paypalClient ?? '',
            secretKey: paymentModel.value.paypal!.paypalSecret ?? '',
            returnURL: "com.parkme://paypalpay",
            cancelURL: "com.parkme://paypalpay",
            transactions: [
              {
                "amount": {
                  "total": amount,
                  "currency": "USD",
                  "details": {"subtotal": amount}
                },
              }
            ],
            note: "Contact us for any questions on your order.",
            onSuccess: (Map params) async {
              completeOrder();
              ShowToastDialog.showToast("Payment Successful!!");
            },
            onError: (error) {
              Get.back();
              ShowToastDialog.showToast("Payment UnSuccessful!!");
            },
            onCancel: (params) {
              Get.back();
              ShowToastDialog.showToast("Payment UnSuccessful!!");
            }),
      ),
    );
  }

  ///PayStack Payment Method
  payStackPayment(String totalAmount) async {
    await PayStackURLGen.payStackURLGen(
            amount: (double.parse(totalAmount) * 100).toString(),
            currency: "NGN",
            secretKey: paymentModel.value.payStack!.secretKey.toString(),
            userModel: userModel.value)
        .then((value) async {
      if (value != null) {
        PayStackUrlModel payStackModel = value;
        Get.to(PayStackScreen(
          secretKey: paymentModel.value.payStack!.secretKey.toString(),
          callBackUrl: paymentModel.value.payStack!.callbackURL.toString(),
          initialURl: payStackModel.data.authorizationUrl,
          amount: totalAmount,
          reference: payStackModel.data.reference,
        ))!
            .then((value) {
          if (value) {
            ShowToastDialog.showToast("Payment Successful!!");
            completeOrder();
          } else {
            ShowToastDialog.showToast("Payment UnSuccessful!!");
          }
        });
      } else {
        ShowToastDialog.showToast(
            "Something went wrong, please contact admin.");
      }
    });
  }

  //flutter wave Payment Method
  flutterWaveInitiatePayment(
      {required BuildContext context, required String amount}) async {
    final url = Uri.parse('https://api.flutterwave.com/v3/payments');
    final headers = {
      'Authorization': 'Bearer ${paymentModel.value.flutterWave!.secretKey}',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      "tx_ref": _ref,
      "amount": amount,
      "currency": "NGN",
      "redirect_url": "${Constant.globalUrl}payment/success",
      "payment_options": "ussd, card, barter, payattitude",
      "customer": {
        "email": userModel.value.email.toString(),
        "phonenumber": userModel.value.phoneNumber, // Add a real phone number
        "name": userModel.value.fullName!, // Add a real customer name
      },
      "customizations": {
        "title": "Payment for Services",
        "description": "Payment for XYZ services",
      }
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      Get.to(MercadoPagoScreen(initialURl: data['data']['link']))!
          .then((value) {
        if (value) {
          ShowToastDialog.showToast("Payment Successful!!");
          completeOrder();
        } else {
          ShowToastDialog.showToast("Payment UnSuccessful!!");
        }
      });
    } else {
      print('Payment initialization failed: ${response.body}');
      return null;
    }
  }

  String? _ref;

  setRef() {
    maths.Random numRef = maths.Random();
    int year = DateTime.now().year;
    int refNumber = numRef.nextInt(20000);
    if (Platform.isAndroid) {
      _ref = "AndroidRef$year$refNumber";
    } else if (Platform.isIOS) {
      _ref = "IOSRef$year$refNumber";
    }
  }

  // payFast
  payFastPayment({required BuildContext context, required String amount}) {
    PayStackURLGen.getPayHTML(
            payFastSettingData: paymentModel.value.payfast!,
            amount: amount.toString(),
            userModel: userModel.value)
        .then((String? value) async {
      bool isDone = await Get.to(PayFastScreen(
          htmlData: value!, payFastSettingData: paymentModel.value.payfast!));
      if (isDone) {
        Get.back();
        ShowToastDialog.showToast("Payment successfully");
        completeOrder();
      } else {
        Get.back();
        ShowToastDialog.showToast("Payment Failed");
      }
    });
  }

  ///Paytm payment function
  getPaytmCheckSum(context, {required double amount}) async {
    final String orderId = DateTime.now().millisecondsSinceEpoch.toString();
    String getChecksum = "${Constant.globalUrl}payments/getpaytmchecksum";

    final response = await http.post(
        Uri.parse(
          getChecksum,
        ),
        headers: {},
        body: {
          "mid": paymentModel.value.paytm!.paytmMID.toString(),
          "order_id": orderId,
          "key_secret": paymentModel.value.paytm!.merchantKey.toString(),
        });

    final data = jsonDecode(response.body);
    print(paymentModel.value.paytm!.paytmMID.toString());

    await verifyCheckSum(
            checkSum: data["code"], amount: amount, orderId: orderId)
        .then((value) {
      initiatePayment(amount: amount, orderId: orderId).then((value) {
        String callback = "";
        if (paymentModel.value.paytm!.isSandbox == true) {
          callback =
              "${callback}https://securegw-stage.paytm.in/theia/paytmCallback?ORDER_ID=$orderId";
        } else {
          callback =
              "${callback}https://securegw.paytm.in/theia/paytmCallback?ORDER_ID=$orderId";
        }

        if (value.head.version.isEmpty) {
          ShowToastDialog.showToast("Payment Failed");
        } else {
          GetPaymentTxtTokenModel result = value;
          startTransaction(context,
              txnTokenBy: result.body.txnToken,
              orderId: orderId,
              amount: amount,
              callBackURL: callback,
              isStaging: paymentModel.value.paytm!.isSandbox);
        }
      });
    });
  }

  Future<void> startTransaction(context,
      {required String txnTokenBy,
      required orderId,
      required double amount,
      required callBackURL,
      required isStaging}) async {
    // try {
    //   var response = AllInOneSdk.startTransaction(
    //     paymentModel.value.paytm!.paytmMID.toString(),
    //     orderId,
    //     amount.toString(),
    //     txnTokenBy,
    //     callBackURL,
    //     isStaging,
    //     true,
    //     true,
    //   );
    //
    //   response.then((value) {
    //     if (value!["RESPMSG"] == "Txn Success") {
    //       print("txt done!!");
    //       ShowToastDialog.showToast("Payment Successful!!");
    //       completeOrder();
    //     }
    //   }).catchError((onError) {
    //     if (onError is PlatformException) {
    //       Get.back();
    //
    //       ShowToastDialog.showToast(onError.message.toString());
    //     } else {
    //       print("======>>2");
    //       Get.back();
    //       ShowToastDialog.showToast(onError.message.toString());
    //     }
    //   });
    // } catch (err) {
    //   Get.back();
    //   ShowToastDialog.showToast(err.toString());
    // }
  }

  Future verifyCheckSum(
      {required String checkSum,
      required double amount,
      required orderId}) async {
    String getChecksum = "${Constant.globalUrl}payments/validatechecksum";
    final response = await http.post(
        Uri.parse(
          getChecksum,
        ),
        headers: {},
        body: {
          "mid": paymentModel.value.paytm!.paytmMID.toString(),
          "order_id": orderId,
          "key_secret": paymentModel.value.paytm!.merchantKey.toString(),
          "checksum_value": checkSum,
        });
    final data = jsonDecode(response.body);
    return data['status'];
  }

  Future<GetPaymentTxtTokenModel> initiatePayment(
      {required double amount, required orderId}) async {
    String initiateURL = "${Constant.globalUrl}payments/initiatepaytmpayment";
    String callback = "";
    if (paymentModel.value.paytm!.isSandbox == true) {
      callback =
          "${callback}https://securegw-stage.paytm.in/theia/paytmCallback?ORDER_ID=$orderId";
    } else {
      callback =
          "${callback}https://securegw.paytm.in/theia/paytmCallback?ORDER_ID=$orderId";
    }
    final response =
        await http.post(Uri.parse(initiateURL), headers: {}, body: {
      "mid": paymentModel.value.paytm!.paytmMID,
      "order_id": orderId,
      "key_secret": paymentModel.value.paytm!.merchantKey,
      "amount": amount.toString(),
      "currency": "INR",
      "callback_url": callback,
      "custId": userModel.value.id.toString(),
      "issandbox": paymentModel.value.paytm!.isSandbox == true ? "1" : "2",
    });
    print(response.body);
    final data = jsonDecode(response.body);
    if (data["body"]["txnToken"] == null ||
        data["body"]["txnToken"].toString().isEmpty) {
      Get.back();
      ShowToastDialog.showToast("something went wrong, please contact admin.");
    }
    return GetPaymentTxtTokenModel.fromJson(data);
  }

  ///RazorPay payment function
  final Razorpay razorPay = Razorpay();

  void openCheckout({required amount, required orderId}) async {
    var options = {
      'key': paymentModel.value.razorpay!.razorpayKey,
      'amount': amount * 100,
      'name': 'United Cab',
      'order_id': orderId,
      "currency": "INR",
      'description': 'wallet Topup',
      'retry': {'enabled': true, 'max_count': 1},
      'send_sms_hash': true,
      'prefill': {
        'contact': userModel.value.phoneNumber,
        'email': userModel.value.email,
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      razorPay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void handlePaymentSuccess(PaymentSuccessResponse response) {
    Get.back();
    ShowToastDialog.showToast("Payment Successful!!");
    completeOrder();
  }

  void handleExternalWaller(ExternalWalletResponse response) {
    Get.back();
    ShowToastDialog.showToast("Payment Processing!! via");
  }

  void handlePaymentError(PaymentFailureResponse response) {
    Get.back();
    // RazorPayFailedModel lom = RazorPayFailedModel.fromJson(jsonDecode(response.message!.toString()));
    ShowToastDialog.showToast("Payment Failed!!");
  }

  //XenditPayment
  xenditPayment(context, amount) async {
    await createXenditInvoice(amount: amount).then((model) {
      ShowToastDialog.closeLoader();
      if (model.id != null) {
        Get.to(() => XenditScreen(
                  initialURl: model.invoiceUrl ?? '',
                  transId: model.id ?? '',
                  apiKey: paymentModel.value.xendit!.apiKey!.toString() ?? "",
                ))!
            .then((value) {
          if (value == true) {
            ShowToastDialog.showToast("Payment Successful!!");
            completeOrder();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Payment Unsuccessful!! \n"),
              backgroundColor: Colors.red,
            ));
          }
        });
      }
    });
  }

  Future<XenditModel> createXenditInvoice({required var amount}) async {
    const url = 'https://api.xendit.co/v2/invoices';
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': generateBasicAuthHeader(
          paymentModel.value.xendit!.apiKey!.toString()),
      // 'Cookie': '__cf_bm=yERkrx3xDITyFGiou0bbKY1bi7xEwovHNwxV1vCNbVc-1724155511-1.0.1.1-jekyYQmPCwY6vIJ524K0V6_CEw6O.dAwOmQnHtwmaXO_MfTrdnmZMka0KZvjukQgXu5B.K_6FJm47SGOPeWviQ',
    };

    final body = jsonEncode({
      'external_id': Constant.getUuid(),
      'amount': amount,
      'payer_email': 'customer@domain.com',
      'description': 'Test - VA Successful invoice payment',
      'currency': 'IDR', //IDR, PHP, THB, VND, MYR
    });

    try {
      final response =
          await http.post(Uri.parse(url), headers: headers, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        XenditModel model = XenditModel.fromJson(jsonDecode(response.body));
        return model;
      } else {
        return XenditModel();
      }
    } catch (e) {
      return XenditModel();
    }
  }

  String generateBasicAuthHeader(String apiKey) {
    String credentials = '$apiKey:';
    String base64Encoded = base64Encode(utf8.encode(credentials));
    return 'Basic $base64Encoded';
  }

//Orangepay payment
  static String accessToken = '';
  static String payToken = '';
  static String orderId = '';

  orangeMakePayment(
      {required String amount, required BuildContext context}) async {
    reset();
    var id = Constant.getUuid();
    var paymentURL = await fetchToken(
        context: context, orderId: id, amount: amount, currency: 'USD');
    ShowToastDialog.closeLoader();
    if (paymentURL.toString() != '') {
      Get.to(() => OrangeMoneyScreen(
                initialURl: paymentURL,
                accessToken: accessToken,
                amount: amount,
                orangePay: paymentModel.value.orangePay!,
                orderId: orderId,
                payToken: payToken,
              ))!
          .then((value) {
        if (value == true) {
          ShowToastDialog.showToast("Payment Successful!!");
          completeOrder();
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Payment Unsuccessful!! \n"),
        backgroundColor: Colors.red,
      ));
    }
  }

  Future fetchToken(
      {required String orderId,
      required String currency,
      required BuildContext context,
      required String amount}) async {
    String apiUrl = 'https://api.orange.com/oauth/v3/token';
    Map<String, String> requestBody = {
      'grant_type': 'client_credentials',
    };

    var response = await http.post(Uri.parse(apiUrl),
        headers: <String, String>{
          'Authorization': "Basic ${paymentModel.value.orangePay!.auth!}",
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: requestBody);

    // Handle the response

    if (response.statusCode == 200) {
      Map<String, dynamic> responseData = jsonDecode(response.body);

      accessToken = responseData['access_token'];
      // ignore: use_build_context_synchronously
      return await webpayment(
          context: context,
          amountData: amount,
          currency: currency,
          orderIdData: orderId);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Color(0xff635bff),
          content: Text(
            "Something went wrong, please contact admin.",
            style: TextStyle(fontSize: 17),
          )));

      return '';
    }
  }

  Future webpayment(
      {required String orderIdData,
      required BuildContext context,
      required String currency,
      required String amountData}) async {
    orderId = orderIdData;
    String apiUrl = paymentModel.value.orangePay!.isSandbox! == true
        ? 'https://api.orange.com/orange-money-webpay/dev/v1/webpayment'
        : 'https://api.orange.com/orange-money-webpay/cm/v1/webpayment';
    Map<String, String> requestBody = {
      "merchant_key": paymentModel.value.orangePay!.merchantKey ?? '',
      "currency":
          paymentModel.value.orangePay!.isSandbox == true ? "OUV" : currency,
      "order_id": orderId,
      "amount": amount.value.toString(),
      "reference": 'Y-Note Test',
      "lang": "en",
      "return_url": paymentModel.value.orangePay!.returnUrl!.toString(),
      "cancel_url": paymentModel.value.orangePay!.cancelUrl!.toString(),
      "notif_url": paymentModel.value.orangePay!.notifUrl!.toString(),
    };

    var response = await http.post(
      Uri.parse(apiUrl),
      headers: <String, String>{
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
      body: json.encode(requestBody),
    );

    // Handle the response
    if (response.statusCode == 201) {
      Map<String, dynamic> responseData = jsonDecode(response.body);
      if (responseData['message'] == 'OK') {
        payToken = responseData['pay_token'];
        return responseData['payment_url'];
      } else {
        return '';
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Color(0xff635bff),
          content: Text(
            "Something went wrong, please contact admin.",
            style: TextStyle(fontSize: 17),
          )));
      return '';
    }
  }

  static reset() {
    accessToken = '';
    payToken = '';
    orderId = '';
  }

  //Midtrans payment
  midtransMakePayment(
      {required String amount, required BuildContext context}) async {
    await createPaymentLink(amount: amount).then((url) {
      ShowToastDialog.closeLoader();
      if (url != '') {
        Get.to(() => MidtransScreen(
                  initialURl: url,
                ))!
            .then((value) {
          if (value == true) {
            ShowToastDialog.showToast("Payment Successful!!");
            completeOrder();
          } else {
            ShowToastDialog.showToast("Payment Unsuccessful!!");
          }
        });
      }
    });
  }

  Future<String> createPaymentLink({required var amount}) async {
    var ordersId = Constant.getUuid();
    final url = Uri.parse(paymentModel.value.midtrans!.isSandbox == true
        ? 'https://api.sandbox.midtrans.com/v1/payment-links'
        : 'https://api.midtrans.com/v1/payment-links');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization':
            generateBasicAuthHeader(paymentModel.value.midtrans!.serverKey!),
      },
      body: jsonEncode({
        'transaction_details': {
          'order_id': ordersId,
          'gross_amount': double.parse(amount.toString()).toInt(),
        },
        'usage_limit': 2,
        "callbacks": {
          "finish": "https://www.google.com?merchant_order_id=$ordersId"
        },
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = jsonDecode(response.body);
      return responseData['payment_url'];
    } else {
      ShowToastDialog.showToast("something went wrong, please contact admin.");
      return '';
    }
  }
}
