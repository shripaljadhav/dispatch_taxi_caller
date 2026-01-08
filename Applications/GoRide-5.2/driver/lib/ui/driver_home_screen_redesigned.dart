import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/dash_board_controller.dart';
import 'package:driver/controller/home_controller.dart';
import 'package:driver/controller/earnings_controller.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/ui/earnings/earnings_dashboard_screen.dart';
import 'package:driver/services/api_repository.dart';
import 'dart:async';
import 'dart:developer';

/// Redesigned Driver Home Screen - Uber/Ola Style
/// Following the gap analysis plan recommendations
/// 
/// Key Features:
/// - Large central Online/Offline button (focal point)
/// - Mini earnings in top bar
/// - Clean bottom navigation
/// - Swipeable earnings card
/// - Map-based view
class DriverHomeScreenRedesigned extends StatefulWidget {
  const DriverHomeScreenRedesigned({Key? key}) : super(key: key);

  @override
  State<DriverHomeScreenRedesigned> createState() => _DriverHomeScreenRedesignedState();
}

class _DriverHomeScreenRedesignedState extends State<DriverHomeScreenRedesigned>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  GoogleMapController? _mapController;
  Timer? _pollingTimer;
  late final HomeController _homeController;
  late final EarningsController _earningsController;
  late AnimationController _pulseAnimationController;
  late Animation<double> _pulseAnimation;
  bool _isInitialized = false;
  bool _showEarningsCard = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Initialize controllers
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

    // Pulse animation for online button
    _pulseAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _pulseAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _pulseAnimationController.repeat(reverse: true);
    
    // Load earnings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_earningsController.selectedPeriod.value != 'day') {
        _earningsController.loadEarnings(period: 'day');
      }
      _isInitialized = true;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh data when app comes to foreground
      _earningsController.loadEarnings(period: 'day');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollingTimer?.cancel();
    _pulseAnimationController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _toggleOnlineStatus(bool value) async {
    if (value) {
      // Going online - check validations
      ShowToastDialog.showLoader("Please wait".tr);
      
      if (_homeController.driverModel.value.documentVerification == false &&
          Constant.isVerifyDocument == true) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Document verification pending".tr);
        return;
      } else if (_homeController.driverModel.value.vehicleInformation == null ||
          _homeController.driverModel.value.serviceId == null) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Complete vehicle information first".tr);
        return;
      }
    }

    // Update online status via API
    try {
      _homeController.driverModel.value.isOnline = value;
      await ApiRepository().updateDriver(_homeController.driverModel.value.id.toString(), _homeController.driverModel.value.toJson());
      _homeController.driverModel.refresh();
      
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(
        value ? "You're now online".tr : "You're now offline".tr,
      );
    } catch (e) {
      log('❌ Error updating online status: $e');
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Failed to update status".tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Map
          GoogleMap(
            onMapCreated: (controller) => _mapController = controller,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                Constant.currentLocation?.latitude ?? 18.664432,
                Constant.currentLocation?.longitude ?? 73.8880295,
              ),
              zoom: 14,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
          ),

          // Overlay Content
          SafeArea(
            child: Column(
              children: [
                // Top Bar - Mini Earnings
                _buildTopBar(),
                
                Expanded(
                  child: Stack(
                    children: [
                      // Center Map
                      Container(),
                      
                      // Central Status Button
                      Center(
                        child: _buildCentralStatusButton(),
                      ),
                      
                      // Swipeable Earnings Card (only when expanded)
                      if (_showEarningsCard)
                        Positioned(
                          top: 80,
                          left: 16,
                          right: 16,
                          child: _buildEarningsCard(),
                        ),
                    ],
                  ),
                ),
                
                // Bottom Navigation
                _buildBottomNavigation(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Top Bar - Mini Earnings Summary (Uber-style)
  Widget _buildTopBar() {
    return Obx(() {
      final todayEarnings = _earningsController.selectedPeriod.value == 'day'
          ? _earningsController.earningsData.value?.summary
          : null;
      final earnings = todayEarnings?.netEarnings ?? 0.0;
      final trips = todayEarnings?.totalOrders ?? 0;

      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Menu Button
            InkWell(
              onTap: () {
                if (Get.isRegistered<DashBoardController>()) {
                  Get.find<DashBoardController>().scaffoldKey.currentState?.openDrawer();
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: const Icon(Icons.menu, size: 24),
            ),
            
            const SizedBox(width: 16),
            
            // Earnings Display
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _showEarningsCard = !_showEarningsCard;
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bolt,
                      color: Colors.amber[700],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Constant.amountShow(amount: earnings.toString()),
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'today'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _showEarningsCard ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      size: 20,
                      color: Colors.grey[600],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Settings Button
            InkWell(
              onTap: () {
                if (Get.isRegistered<DashBoardController>()) {
                  Get.find<DashBoardController>().onSelectItem(8); // Profile/Settings
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: const Icon(Icons.settings, size: 24),
            ),
          ],
        ),
      );
    });
  }

  /// Central Status Button - Large Focal Point (Ola-style)
  Widget _buildCentralStatusButton() {
    return Obx(() {
      final isOnline = _homeController.driverModel.value.isOnline == true;

      return AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: isOnline ? _pulseAnimation.value : 1.0,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: (isOnline ? Colors.green : Colors.grey).withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _toggleOnlineStatus(!isOnline),
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Status Icon
                        Icon(
                          isOnline ? Icons.check_circle : Icons.cancel,
                          size: 60,
                          color: isOnline ? Colors.green : Colors.grey[400],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Status Text
                        Text(
                          isOnline ? 'ONLINE' : 'OFFLINE',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isOnline ? Colors.green : Colors.grey[600],
                            letterSpacing: 1.2,
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Subtitle
                        Text(
                          isOnline ? 'Waiting for rides...' : 'Tap to go online',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  /// Swipeable Earnings Card
  Widget _buildEarningsCard() {
    return Obx(() {
      final todayEarnings = _earningsController.earningsData.value?.summary;
      final earnings = todayEarnings?.netEarnings ?? 0.0;
      final trips = todayEarnings?.totalOrders ?? 0;
      final hours = todayEarnings?.totalHours ?? 0.0;

      return Dismissible(
        key: const Key('earnings_card'),
        direction: DismissDirection.up,
        onDismissed: (_) {
          setState(() {
            _showEarningsCard = false;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today\'s Earnings'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _showEarningsCard = false;
                      });
                    },
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
              
              Text(
                Constant.amountShow(amount: earnings.toString()),
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Stats Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildEarningsStat(
                    icon: Icons.directions_car,
                    label: 'Trips',
                    value: trips.toString(),
                  ),
                  _buildEarningsStat(
                    icon: Icons.access_time,
                    label: 'Hours',
                    value: hours.toStringAsFixed(1),
                  ),
                  _buildEarningsStat(
                    icon: Icons.trending_up,
                    label: 'Per Trip',
                    value: trips > 0
                        ? Constant.amountShow(amount: (earnings / trips).toStringAsFixed(0))
                        : Constant.amountShow(amount: '0'),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // View Details Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.to(() => const EarningsDashboardScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'View Details'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildEarningsStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  /// Bottom Navigation - Clean and Functional
  Widget _buildBottomNavigation() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavButton(
            icon: Icons.list_alt,
            label: 'Orders',
            onTap: () {
              log('🔘 Orders button tapped');
              try {
                if (Get.isRegistered<DashBoardController>()) {
                  Get.find<DashBoardController>().onSelectItem(1);
                } else {
                  Get.back();
                }
              } catch (e) {
                log('❌ Error navigating to Orders: $e');
              }
            },
          ),
          _buildNavButton(
            icon: Icons.my_location,
            label: 'Center',
            onTap: () async {
              log('🔘 Center button tapped');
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
                ShowToastDialog.showToast('Centered on your location'.tr);
              } else {
                ShowToastDialog.showToast('Location not available'.tr);
              }
            },
          ),
          _buildNavButton(
            icon: Icons.account_balance_wallet,
            label: 'Earnings',
            onTap: () {
              log('🔘 Earnings button tapped');
              Get.to(() => const EarningsDashboardScreen());
            },
          ),
          _buildNavButton(
            icon: Icons.person,
            label: 'Profile',
            onTap: () {
              log('🔘 Profile button tapped');
              try {
                if (Get.isRegistered<DashBoardController>()) {
                  Get.find<DashBoardController>().onSelectItem(8);
                }
              } catch (e) {
                log('❌ Error navigating to Profile: $e');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 26,
                color: AppColors.primary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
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



