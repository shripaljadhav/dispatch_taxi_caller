import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/dash_board_controller.dart';
import 'package:driver/controller/home_controller.dart';
import 'package:driver/controller/earnings_controller.dart';
import 'package:driver/controller/driver_profile_controller.dart';
import 'package:driver/model/api/order_api_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/widget/new_ride_bottom_sheet.dart';
import 'package:driver/ui/earnings/earnings_dashboard_screen.dart';
import 'package:driver/ui/home_screens/home_screen.dart';
import 'package:driver/ui/home_screens/order_detail_screen.dart';
import 'package:driver/ui/profile_screen/profile_screen.dart';
import 'package:driver/utils/order_stream_adapter.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'dart:async';
import 'dart:developer';

/// Redesigned Driver Home Screen - Ola/Uber Style
/// Integrated with existing GoRide-5.2 app flow
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({Key? key}) : super(key: key);

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> with WidgetsBindingObserver {
  final ApiRepository _api = ApiRepository();
  GoogleMapController? _mapController;
  Timer? _pollingTimer;
  List<OrderModel> _nearbyOrders = [];
  Set<String> _seenOrderIds = {};
  late final HomeController _homeController;
  late final EarningsController _earningsController;
  bool _isInitialized = false;
  bool _isBottomSheetShowing = false;
  bool _isScreenActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Initialize controllers if not already initialized
    if (!Get.isRegistered<HomeController>()) {
      _homeController = Get.put(HomeController());
    } else {
      _homeController = Get.find<HomeController>();
    }
    
    if (!Get.isRegistered<EarningsController>()) {
      _earningsController = Get.put(EarningsController());
    } else {
      _earningsController = Get.find<EarningsController>();
    }
    
    // Load day earnings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_earningsController.selectedPeriod.value != 'day') {
        _earningsController.loadEarnings(period: 'day');
      }
      _isInitialized = true;
      _startPolling();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _stopPolling();
    } else if (state == AppLifecycleState.resumed && _isScreenActive) {
      _startPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    _mapController?.dispose();
    _isScreenActive = false;
    super.dispose();
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void _startPolling() {
    // Use DriverProfileController's isOnlineStatus for consistency with header toggle
    final profileController = Get.put<DriverProfileController>(
      DriverProfileController(),
      permanent: false,
    );
    
    // Fetch immediately if online
    if (profileController.isOnlineStatus.value) {
      _fetchNearbyOrders();
    }
    
    // Then poll every 5 seconds - check online status from header toggle
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      // Use DriverProfileController's isOnlineStatus (synced with header toggle)
      final profileController = Get.put<DriverProfileController>(
        DriverProfileController(),
        permanent: false,
      );
      if (profileController.isOnlineStatus.value) {
        _fetchNearbyOrders();
      }
    });
  }

  Future<void> _fetchNearbyOrders() async {
    // Use DriverProfileController's isOnlineStatus (synced with header toggle)
    final profileController = Get.put<DriverProfileController>(
      DriverProfileController(),
      permanent: false,
    );
    if (!profileController.isOnlineStatus.value) return;
    if (Constant.currentLocation == null) return;

    try {
      final apiService = ApiService.instance;
      final response = await apiService.get<List<dynamic>>(
        '/mobile/driver/nearby-orders',
        queryParams: {
          'latitude': Constant.currentLocation!.latitude.toString(),
          'longitude': Constant.currentLocation!.longitude.toString(),
        },
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data;
          }
          if (data is Map && data['data'] is List) {
            return data['data'] as List;
          }
          return [];
        },
      );

      if (response.success && response.data != null) {
        final rawOrders = response.data!;
        // Use OrderApiModel to convert API response to OrderModel
        final orders = rawOrders
            .map((json) => OrderApiModel.fromApiJson(json))
            .where((order) => order != null)
            .cast<OrderModel>()
            .toList();
        
        if (mounted) {
          setState(() {
            _nearbyOrders = orders;
          });
          
          // NOTE: We DO NOT auto-show bottom sheet from polling anymore
          // Bottom sheet is shown ONLY when driver taps the FCM notification
          // Polling is kept as fallback for:
          // 1. Updating map markers
          // 2. Ensuring reliability if FCM fails
          // 3. Tracking which orders have been seen
          
          // Just track seen orders for state management
          for (final order in orders) {
            if (!_seenOrderIds.contains(order.id)) {
              _seenOrderIds.add(order.id.toString());
              log('📍 New order detected in polling: ${order.id} (will show via FCM notification tap)');
            }
          }
        }
      }
    } catch (e) {
      log('Error fetching nearby orders: $e');
    }
  }

  // NOTE: This method is no longer called from polling
  // It's kept for potential future use or manual triggers
  // Bottom sheets are now shown via OrderNotificationHandler when driver taps notification
  void _showNewRideBottomSheet(OrderModel order, Map<String, dynamic> rawData) {
    if (_isBottomSheetShowing || !mounted) return;
    
    _isBottomSheetShowing = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => NewRideBottomSheet(
        order: order,
        onAccept: (o) async {
          await _acceptOrder(o);
          _isBottomSheetShowing = false;
        },
        onReject: (o) async {
          await _rejectOrder(o);
          _isBottomSheetShowing = false;
        },
      ),
    ).then((_) {
      _isBottomSheetShowing = false;
    });
  }

  Future<void> _acceptOrder(OrderModel order) async {
    ShowToastDialog.showLoader("Accepting ride...".tr);
    
    try {
      // Calculate final amount
      final finalAmount = double.tryParse(order.offerRate ?? '0') ?? 0.0;
      
      OrderModel? fullOrder = await _api.getOrderById(order.id.toString());
      if (fullOrder == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Order not found".tr);
        return;
      }

      final driverModel = await _api.getCurrentDriver();
      if (driverModel == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Driver profile not found".tr);
        return;
      }

      if (driverModel.vehicleInformation == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Please complete your vehicle information first".tr);
        return;
      }

      // Set AC/Non-AC charges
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
      fullOrder.vehicleInformation = driverModel.vehicleInformation;
      fullOrder.acceptedDriverId = [];
      
      await _api.updateOrder(fullOrder.id!, fullOrder.toJson());
      
      // Notify customer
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
      
      if (mounted) {
        setState(() {
          _nearbyOrders.removeWhere((o) => o.id == order.id);
        });
      }
      
      // Navigate to accepted orders tab (index 1 in DashBoardScreen)
      _homeController.selectedIndex.value = 1;
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Error accepting ride: ${e.toString()}".tr);
      log("Error accepting ride: $e");
    }
  }

  Future<void> _rejectOrder(OrderModel order) async {
    try {
      final apiService = ApiService.instance;
      await apiService.post(
        '/mobile/driver/orders/${order.id}/reject',
        requireAuth: true,
      );
      
      if (mounted) {
        setState(() {
          _nearbyOrders.removeWhere((o) => o.id == order.id);
        });
      }
    } catch (e) {
      log('Error rejecting order: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map
          GoogleMap(
            onMapCreated: (controller) => _mapController = controller,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                Constant.currentLocation?.latitude ?? 18.664432,
                Constant.currentLocation?.longitude ?? 73.8880295,
              ),
              zoom: 15,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Top Stats Card
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildStatsCard(),
                  const Spacer(),
                  _buildBottomControls(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Obx(() {
      // Use DriverProfileController's isOnlineStatus for real-time updates from header toggle
      final profileController = Get.put<DriverProfileController>(
        DriverProfileController(),
        permanent: false,
      );
      final isOnline = profileController.isOnlineStatus.value;
      final todayEarnings = _earningsController.selectedPeriod.value == 'day'
          ? _earningsController.earningsData.value?.summary
          : null;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              Colors.white.withOpacity(0.95),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Online/Offline Toggle - Only toggle in driver_home_screen
            Row(
              children: [
                Expanded(
                  child: Text(
                    isOnline ? 'You\'re Online' : 'You\'re Offline',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isOnline ? Colors.green : Colors.grey,
                    ),
                  ),
                ),
                Switch(
                  value: isOnline,
                  onChanged: (value) async {
                    if (value) {
                      // Going online - check validations
                      ShowToastDialog.showLoader("Please wait");
                      
                      // Get fresh driver model data right before validation
                      await profileController.loadDriverProfile(showLoading: false);
                      final freshDriverModel = profileController.driverProfile.value;
                      
                      if (freshDriverModel == null) {
                        ShowToastDialog.closeLoader();
                        ShowToastDialog.showToast('Failed to load driver profile'.tr);
                        return;
                      }
                      
                      if (freshDriverModel.documentVerification == false &&
                          Constant.isVerifyDocument == true) {
                        ShowToastDialog.closeLoader();
                        ShowToastDialog.showToast("Document verification pending".tr);
                        return;
                      } else if (freshDriverModel.vehicleInformation == null ||
                          freshDriverModel.serviceId == null) {
                        ShowToastDialog.closeLoader();
                        ShowToastDialog.showToast("Complete vehicle information first".tr);
                        return;
                      }
                      
                      // Check subscription if required
                      bool subscriptionRequired = Constant.isSubscriptionModelApplied == true || 
                                                 (Constant.adminCommission?.isEnabled == true);
                      
                      if (subscriptionRequired) {
                        bool hasValidSubscription = false;
                        
                        // Check if driver has subscription
                        if (freshDriverModel.subscriptionPlanId != null && 
                            freshDriverModel.subscriptionPlanId!.isNotEmpty) {
                          // Check expiry date
                          if (freshDriverModel.subscriptionExpiryDate == null) {
                            // Check if unlimited plan
                            if (freshDriverModel.subscriptionPlan?.expiryDay == '-1') {
                              hasValidSubscription = true;
                            } else {
                              hasValidSubscription = false;
                            }
                          } else {
                            // Check if expiry date is in future
                            try {
                              DateTime expiryDate = freshDriverModel.subscriptionExpiryDate!;
                              hasValidSubscription = expiryDate.isAfter(DateTime.now());
                            } catch (e) {
                              hasValidSubscription = false;
                            }
                          }
                        }
                        
                        if (!hasValidSubscription) {
                          ShowToastDialog.closeLoader();
                          ShowToastDialog.showToast("Please subscribe to a plan to go online".tr);
                          return;
                        }
                      }
                    } else {
                      ShowToastDialog.showLoader("Please wait".tr);
                    }

                    // Update online status via API
                    final success = await profileController.updateOnlineStatus(value);
                    
                    if (!success) {
                      ShowToastDialog.showToast('Failed to update status'.tr);
                    } else {
                      // Update local model
                      _homeController.driverModel.value.isOnline = value;
                      _homeController.driverModel.refresh();
                      
                      if (value) {
                        _startPolling();
                      } else {
                        _pollingTimer?.cancel();
                      }
                    }
                    
                    ShowToastDialog.closeLoader();
                  },
                  activeColor: Colors.green,
                ),
              ],
            ),
            
            if (isOnline) ...[
              const Divider(height: 24),
              
              // Stats Row
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.account_balance_wallet,
                      label: 'Today\'s Earnings',
                      value: todayEarnings != null
                          ? Constant.amountShow(amount: todayEarnings.netEarnings.toString())
                          : Constant.amountShow(amount: '0'),
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.directions_car,
                      label: 'Trips',
                      value: '0', // TODO: Get from earnings data
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.star,
                      label: 'Rating',
                      value: () {
                        try {
                          final reviewsSum = double.tryParse(_homeController.driverModel.value.reviewsSum?.toString() ?? '0') ?? 0.0;
                          final reviewsCount = double.tryParse(_homeController.driverModel.value.reviewsCount?.toString() ?? '0') ?? 0.0;
                          if (reviewsCount > 0) {
                            return (reviewsSum / reviewsCount).toStringAsFixed(1);
                          }
                        } catch (e) {
                          // Ignore
                        }
                        return '5.0';
                      }(),
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Offline message - toggle is right above
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  'Turn on the toggle above to start receiving rides'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.list_alt,
            label: 'Orders',
            onTap: () {
              log('🔘 [DriverHomeScreen] Orders button tapped');
              try {
                // Navigate to City orders screen (HomeScreen with bottom tabs: New, Accepted, Active, Completed)
                Get.off(() => const HomeScreen());
              } catch (e) {
                log('❌ [DriverHomeScreen] Error navigating to Orders: $e');
                ShowToastDialog.showToast('Unable to navigate to Orders');
              }
            },
          ),
          _buildActionButton(
            icon: Icons.my_location,
            label: 'Center',
            onTap: () async {
              log('🔘 [DriverHomeScreen] Center button tapped');
              if (Constant.currentLocation != null) {
                _mapController?.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    LatLng(
                      Constant.currentLocation!.latitude!,
                      Constant.currentLocation!.longitude!,
                    ),
                    15,
                  ),
                );
                ShowToastDialog.showToast('Centered on your location');
              } else {
                ShowToastDialog.showToast('Location not available');
              }
            },
          ),
          _buildActionButton(
            icon: Icons.account_balance_wallet,
            label: 'Earnings',
            onTap: () {
              log('🔘 [DriverHomeScreen] Earnings button tapped');
              try {
                // Navigate to earnings screen
                Get.to(() => const EarningsDashboardScreen());
              } catch (e) {
                log('❌ [DriverHomeScreen] Error navigating to Earnings: $e');
                ShowToastDialog.showToast('Unable to navigate to Earnings');
              }
            },
          ),
          _buildActionButton(
            icon: Icons.person,
            label: 'Profile',
            onTap: () {
              log('🔘 [DriverHomeScreen] Profile button tapped');
              try {
                // Navigate directly to ProfileScreen
                Get.to(() => const ProfileScreen());
              } catch (e) {
                log('❌ [DriverHomeScreen] Error navigating to Profile: $e');
                // Fallback: Try via dashboard controller
                try {
                  if (Get.isRegistered<DashBoardController>()) {
                    final dashboardController = Get.find<DashBoardController>();
                    dashboardController.onSelectItem(8); // Profile is at index 8
                    Get.back(); // Close DriverHomeScreen
                  } else {
                    Get.to(() => const ProfileScreen());
                  }
                } catch (e2) {
                  ShowToastDialog.showToast('Unable to navigate to Profile');
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 26,
                color: AppColors.primary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
