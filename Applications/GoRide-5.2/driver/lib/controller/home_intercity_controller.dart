import 'package:driver/constant/constant.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/service_model.dart';
import 'package:driver/services/intercity_order_polling_service.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/ui/intercity_screen/accepted_intercity_orders.dart';
import 'package:driver/ui/intercity_screen/active_intercity_order_screen.dart';
import 'package:driver/ui/intercity_screen/new_order_intercity_screen.dart';
import 'package:driver/ui/order_intercity_screen/order_intercity_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

class HomeIntercityController extends GetxController {
  final ApiRepository _api = ApiRepository();
  RxInt selectedIndex = 0.obs;
  List<Widget> widgetOptions = <Widget>[const NewOrderInterCityScreen(), const AcceptedIntercityOrders(), const ActiveIntercityOrderScreen(),const OrderIntercityScreen()];

  StreamSubscription? _activeOrdersSubscription;

  void onItemTapped(int index) {
    selectedIndex.value = index;
  }

  @override
  void onInit() {
    // TODO: implement onInit
    getDriver();
    getActiveRide();
    super.onInit();
  }

  @override
  void onClose() {
    _activeOrdersSubscription?.cancel();
    super.onClose();
  }

  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  Rx<ServiceModel> selectedService = ServiceModel().obs;
  RxBool isLoading = true.obs;

  getDriver() async {
    final driver = await _api.getCurrentDriver();
    if (driver != null) {
      driverModel.value = driver;
      isLoading.value = false;
    }

    if (driverModel.value.serviceId != null) {
      try {
        final response = await ApiService.instance.get<List>(
          '/services',
          requireAuth: false,
          parser: (data) {
            if (data is Map && data['data'] != null) {
              return data['data'] as List;
            }
            return data as List;
          },
        );
        
        if (response.success && response.data != null) {
          final services = (response.data as List)
              .map((json) => ServiceModel.fromJson(json as Map<String, dynamic>))
              .toList();
          
          for (var element in services) {
            if (element.id == driverModel.value.serviceId) {
              selectedService.value = element;
              break;
            }
          }
        }
      } catch (e) {
        debugPrint('Error loading services: $e');
      }
    }
  }

  RxInt isActiveValue = 0.obs;

  getActiveRide() async {
    // Use API-based polling service instead of Firestore
    final driverId = await ApiService.instance.getUserId();
    if (driverId == null || driverId.isEmpty) {
      isActiveValue.value = 0;
      return;
    }
    
    final pollingService = IntercityOrderPollingService.instance;
    
    _activeOrdersSubscription = pollingService.startPolling(
      driverId: driverId,
      statuses: [Constant.rideInProgress, Constant.rideActive],
    ).listen((orders) {
      // Filter out freight service orders
      final filteredOrders = orders.where((order) => 
        order.intercityServiceId != Constant.freightServiceId
      ).toList();
      
      isActiveValue.value = filteredOrders.length;
    }, onError: (error) {
      debugPrint('❌ Error polling active intercity orders: $error');
      isActiveValue.value = 0;
    });
  }
}
