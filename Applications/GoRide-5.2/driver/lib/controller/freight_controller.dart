import 'dart:async';
// import removed - not needed
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/dash_board_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/intercity_order_model.dart';
import 'package:driver/model/order/driverId_accept_reject.dart';
import 'package:driver/model/order/location_lat_lng.dart';
import 'package:driver/model/order/positions.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/intercity_order_polling_service.dart';
import 'package:driver/ui/freight/accepted_freight_orders.dart';
import 'package:driver/ui/freight/active_freight_order_screen.dart';
import 'package:driver/ui/freight/new_orders_freight_screen.dart';
import 'package:driver/ui/freight/order_freight_screen.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';

class FreightController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  RxInt selectedIndex = 0.obs;
  List<Widget> widgetOptions = <Widget>[const NewOrderFreightScreen(), const AcceptedFreightOrders(), const ActiveFreightOrderScreen(),const OrderFreightScreen()];
  DashBoardController dashboardController = Get.put(DashBoardController());

  StreamSubscription? _activeOrdersSubscription;
  StreamSubscription? _driverProfileSubscription;

  Rx<TextEditingController> whenController = TextEditingController().obs;
  Rx<TextEditingController> suggestedTimeController = TextEditingController().obs;
  DateTime? suggestedTime = DateTime.now();
  DateTime? dateAndTime = DateTime.now();
  RxString newAmount = "0.0".obs;
  Rx<TextEditingController> enterOfferRateController = TextEditingController().obs;


  void onItemTapped(int index) {
    selectedIndex.value = index;
  }


  @override
  void onInit() {
    // TODO: implement onInit
    getDriver();
    getActiveRide();
    // getLocation();
    super.onInit();
  }

  @override
  void onClose() {
    _activeOrdersSubscription?.cancel();
    _driverProfileSubscription?.cancel();
    super.onClose();
  }

  acceptOrder(InterCityOrderModel orderModel) async {
    if (double.parse(driverModel.value.walletAmount.toString()) >= double.parse(Constant.minimumAmountToWithdrawal)) {
      ShowToastDialog.showLoader("Please wait".tr);
      
      try {
        final apiService = ApiService.instance;
        final driverId = await apiService.getUserId();
        
        if (driverId == null) {
          ShowToastDialog.closeLoader();
          ShowToastDialog.showToast("Driver ID not found".tr);
          return;
        }

        // Prepare bid/accept data
        final bidData = {
          'driver_id': driverId,
          'offer_amount': newAmount.value,
          'suggested_date': orderModel.whenDates,
          'suggested_time': DateFormat("HH:mm").format(suggestedTime!),
          'bidding_enabled': Constant.biddingEnabled,
        };

        // Submit bid or auto-accept via API
        final endpoint = Constant.biddingEnabled 
          ? '/intercity-orders/${orderModel.id}/bid'
          : '/intercity-orders/${orderModel.id}/accept';
        
        final response = await apiService.post<Map<String, dynamic>>(
          endpoint,
          body: bidData,
          requireAuth: true,
          parser: (data) => data as Map<String, dynamic>,
        );

        if (response.success) {
          final currentUserId = await ApiService.instance.getUserId();
          
          // Update local model
          if (!Constant.biddingEnabled) {
            orderModel.driverId = currentUserId;
            orderModel.status = Constant.rideActive;
            orderModel.finalRate = newAmount.value;
          }

          // Update via API
          List<dynamic> newAcceptedDriverId = [];
          if (orderModel.acceptedDriverId != null) {
            newAcceptedDriverId = orderModel.acceptedDriverId!;
          }
          if (!newAcceptedDriverId.contains(currentUserId)) {
            newAcceptedDriverId.add(currentUserId);
          }
          orderModel.acceptedDriverId = newAcceptedDriverId;
          orderModel.offerRate = newAmount.value;
          await _api.updateIntercityOrder(orderModel.id.toString(), orderModel.toJson());

          DriverIdAcceptReject driverIdAcceptReject = DriverIdAcceptReject(
              driverId: currentUserId,
              acceptedRejectTime: DateTime.now(),
              offerAmount: newAmount.value,
              suggestedDate: orderModel.whenDates,
              suggestedTime: DateFormat("HH:mm").format(suggestedTime!));
          
          await _api.acceptIntercityRide(
            orderId: orderModel.id.toString(),
            driverLatitude: Constant.currentLocation?.latitude,
            driverLongitude: Constant.currentLocation?.longitude,
          );

          // Send notification
          final customer = await _api.getCustomerById(orderModel.userId.toString());
          if (customer != null) {
              final title = Constant.biddingEnabled ? 'New Bids'.tr : 'Driver Assigned'.tr;
              final body = Constant.biddingEnabled 
                ? 'Driver requested your ride.'.tr 
                : 'A driver has been assigned to your ride.🚗'.tr;
              await SendNotification.sendOneNotification(
                  token: customer.fcmToken.toString(), 
                  title: title, 
                  body: body, 
                  payload: {});
          }

          ShowToastDialog.closeLoader();
          ShowToastDialog.showToast("Ride Accepted".tr);
          Get.back();
          
          // Update subscription orders count
          if(driverModel.value.subscriptionTotalOrders != "-1"){
            driverModel.value.subscriptionTotalOrders = (int.parse(driverModel.value.subscriptionTotalOrders.toString()) - 1).toString();
            await _api.updateDriver(driverModel.value.id.toString(), driverModel.value.toJson());
            getDriver();
          }
          selectedIndex.value = 1;
        } else {
          ShowToastDialog.closeLoader();
          ShowToastDialog.showToast(response.message ?? "Failed to accept order".tr);
        }
      } catch (e) {
        debugPrint('❌ Error accepting freight order: $e');
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Error accepting order: ${e.toString()}".tr);
      }
    } else {
      ShowToastDialog.showToast(
          "You have to minimum ${Constant.amountShow(amount: Constant.minimumDepositToRideAccept)} wallet amount to Accept Order and place a bid".tr);
    }
  }
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  RxBool isLoading = true.obs;

  getDriver() async {
    updateCurrentLocation();
    
    // Use API to get driver profile with real-time updates
    try {
      // Initial load
      final profile = await _api.getCurrentDriver();
      if (profile != null) {
        driverModel.value = profile;
      }

      // Set up periodic polling for profile updates
      _driverProfileSubscription?.cancel();
      _driverProfileSubscription = Stream.periodic(const Duration(seconds: 10)).asyncMap((_) async {
        return await _api.getCurrentDriver();
      }).listen((profile) {
        if (profile != null) {
          driverModel.value = profile;
        }
      }, onError: (error) {
        debugPrint('❌ Error polling driver profile: $error');
      });
    } catch (e) {
      debugPrint('❌ Error loading driver profile: $e');
    }
  }

  RxInt isActiveValue = 0.obs;

  getActiveRide() async {
    // Use API-based polling service instead of Firestore
    final pollingService = IntercityOrderPollingService.instance;
    
    final driverId = await ApiService.instance.getUserId();
    if (driverId == null || driverId.isEmpty) {
      debugPrint('❌ Driver ID is null or empty');
      return;
    }
    _activeOrdersSubscription = pollingService.startPolling(
      driverId: driverId,
      statuses: [Constant.rideInProgress, Constant.rideActive],
    ).listen((orders) {
      isActiveValue.value = orders.length;
    }, onError: (error) {
      debugPrint('❌ Error polling active freight orders: $error');
      isActiveValue.value = 0;
    });
  }

  Location location = Location();

  updateCurrentLocation() async {
    PermissionStatus permissionStatus = await location.hasPermission();
    if (permissionStatus == PermissionStatus.granted) {
      try {
        await location.enableBackgroundMode(enable: true);
      } catch (e) {
        debugPrint("Background location not enabled (freight): $e");
      }
      location.changeSettings(accuracy: LocationAccuracy.high, distanceFilter: double.parse(Constant.driverLocationUpdate.toString()),interval: 2000);
      location.onLocationChanged.listen((locationData) {
        print("------>");
        print(locationData);
        Constant.currentLocation = LocationLatLng(latitude: locationData.latitude, longitude: locationData.longitude);
        _api.getCurrentDriver().then((value) {
          if (value != null && value.isOnline == true) {
            _api.updateDriverLocation(
              latitude: locationData.latitude!,
              longitude: locationData.longitude!,
            );
          }
        });
      });
    } else {
      location.requestPermission().then((permissionStatus) {
        if (permissionStatus == PermissionStatus.granted) {
          try {
            location.enableBackgroundMode(enable: true);
          } catch (e) {
            debugPrint("Background location not enabled after request (freight): $e");
          }
          location.changeSettings(accuracy: LocationAccuracy.high, distanceFilter: double.parse(Constant.driverLocationUpdate.toString()),interval: 2000);
          location.onLocationChanged.listen((locationData) async {
            Constant.currentLocation = LocationLatLng(latitude: locationData.latitude, longitude: locationData.longitude);

            _api.getCurrentDriver().then((value) {
              if (value != null && value.isOnline == true) {
                _api.updateDriverLocation(
                  latitude: locationData.latitude!,
                  longitude: locationData.longitude!,
                );
              }
            });
          });
        }
      });
    }
    isLoading.value = false;
    update();
  }

// Location location = Location();
// RxBool isLocation = false.obs;
//
// getLocation() async {
//   bool serviceEnabled;
//   PermissionStatus permissionGranted;
//
//   serviceEnabled = await location.serviceEnabled();
//   if (!serviceEnabled) {
//     serviceEnabled = await location.requestService();
//     if (!serviceEnabled) {
//       return;
//     }
//   }
//
//   permissionGranted = await location.hasPermission();
//   if (permissionGranted == PermissionStatus.denied) {
//     permissionGranted = await location.requestPermission();
//     if (permissionGranted != PermissionStatus.granted) {
//       return;
//     }
//   }
//
//   await location.getLocation().then((value) {
//     print("location-->${value.toString()}");
//     Constant.currentLocation = value;
//     isLocation.value = true;
//     update();
//   });
// }
}
