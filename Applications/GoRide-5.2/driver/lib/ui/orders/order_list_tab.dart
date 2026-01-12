import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/active_order_controller.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/order_polling_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/ui/chat_screen/chat_screen.dart';
import 'package:driver/ui/home_screens/order_detail_screen.dart';
import 'package:driver/ui/orders/order_tab_config.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/utils/order_stream_adapter.dart';
import 'package:driver/utils/utils.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

/// Reusable widget for displaying orders in a tab with pull-to-refresh (Driver App)
class OrderListTab extends StatelessWidget {
  final OrderTab tab;
  final String driverId;
  final DarkThemeProvider themeChange;

  const OrderListTab({
    Key? key,
    required this.tab,
    required this.driverId,
    required this.themeChange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrderModel>>(
      stream: OrderStreamAdapter.getOrdersStream(
        driverId: driverId,
        statuses: tab.statuses,
        paymentStatus: tab.paymentStatus,
        useApi: true,
      ),
      builder: (BuildContext context, AsyncSnapshot<List<OrderModel>> snapshot) {
        developer.log('🔍 [OrderListTab] ${tab.label} - Stream state: hasData=${snapshot.hasData}, dataLength=${snapshot.data?.length ?? 0}, connectionState=${snapshot.connectionState}');
        
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text('Something went wrong'.tr, style: GoogleFonts.poppins()),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _refreshOrders(context),
                  child: Text('Retry'.tr),
                ),
              ],
            ),
          );
        }

        // Show loader only if waiting AND no data
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return Constant.loader(context);
        }

        final orders = snapshot.data ?? [];

        return RefreshIndicator(
          onRefresh: () => _refreshOrders(context),
          child: orders.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  itemCount: orders.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    return _buildOrderCard(context, orders[index]);
                  },
                ),
        );
      },
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // Enable pull-to-refresh even when empty
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No ${tab.label.toLowerCase()} rides found'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pull down to refresh'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build order card widget
  Widget _buildOrderCard(BuildContext context, OrderModel orderModel) {
    final _api = ApiRepository();
    
    return InkWell(
      onTap: () {
        Get.to(() => OrderDetailScreen(orderModel: orderModel));
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Container(
          decoration: BoxDecoration(
            color: themeChange.getThem() ? AppColors.darkContainerBackground : AppColors.containerBackground,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            border: Border.all(
              color: themeChange.getThem() ? AppColors.darkContainerBorder : AppColors.containerBorder,
              width: 0.5,
            ),
            boxShadow: themeChange.getThem()
                ? null
                : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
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
                const SizedBox(height: 10),
                // Action buttons based on order status
                _buildActionButtons(context, orderModel, _api),
                const SizedBox(height: 5),
                // Status and date info
                Container(
                  decoration: BoxDecoration(
                    color: themeChange.getThem() ? AppColors.darkGray : AppColors.gray,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            orderModel.status.toString(),
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          Constant().formatTimestamp(orderModel.createdDate),
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build action buttons based on order status
  Widget _buildActionButtons(BuildContext context, OrderModel orderModel, ApiRepository api) {
    return GetBuilder<ActiveOrderController>(
      init: ActiveOrderController(),
      builder: (controller) {
        // Determine which button to show based on status
        if (orderModel.status == Constant.driverAccepted || orderModel.status == 'Driver Accepted') {
          return ButtonThem.buildButton(
            context,
            title: "Arrive at Pickup".tr,
            btnHeight: 44,
            onPress: () => _handleArriveAtPickup(context, orderModel, api, controller),
          );
        } else if (orderModel.status == Constant.driverArrived || orderModel.status == 'Driver Arrived') {
          return ButtonThem.buildBorderButton(
            context,
            title: "Start Ride".tr,
            btnHeight: 44,
            onPress: () => _showOTPDialog(context, orderModel, controller),
          );
        } else if (orderModel.status == Constant.rideStarted || 
                   orderModel.status == Constant.rideInProgress || 
                   orderModel.status == 'Ride Started') {
          return ButtonThem.buildBorderButton(
            context,
            title: "Complete Ride".tr,
            btnHeight: 44,
            iconVisibility: false,
            onPress: () => _handleCompleteRide(context, orderModel, api, controller),
          );
        } else if (orderModel.status == Constant.rideComplete) {
          // Completed orders - show review button if applicable
          return const SizedBox.shrink();
        } else {
          // Other statuses - show pickup button
          return ButtonThem.buildBorderButton(
            context,
            title: "Pickup Customer".tr,
            btnHeight: 44,
            onPress: () => _showOTPDialog(context, orderModel, controller),
          );
        }
      },
    );
  }

  /// Handle arrive at pickup
  Future<void> _handleArriveAtPickup(BuildContext context, OrderModel orderModel, ApiRepository api, ActiveOrderController controller) async {
    developer.log('🚗 [OrderListTab] Arrive at Pickup clicked for order ${orderModel.id}');
    ShowToastDialog.showLoader("Please wait...".tr);
    final success = await api.arriveOrder(orderModel.id!);
    
    if (success) {
      developer.log('✅ [OrderListTab] Arrive order API call successful');
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Arrived at pickup location".tr);
      await _refreshOrders(context);
    } else {
      developer.log('❌ [OrderListTab] Arrive order API call failed');
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Failed to update arrival status".tr);
    }
  }

  /// Handle complete ride
  Future<void> _handleCompleteRide(BuildContext context, OrderModel orderModel, ApiRepository api, ActiveOrderController controller) async {
    developer.log('🏁 [OrderListTab] Complete Ride clicked for order ${orderModel.id}');
    ShowToastDialog.showLoader("Please wait...".tr);
    final success = await api.completeRide(orderModel.id!);
    
    if (success) {
      developer.log('✅ [OrderListTab] Complete ride API call successful');
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Ride Complete successfully".tr);
      controller.homeController.selectedIndex.value = 3; // Navigate to earnings
      await _refreshOrders(context);
    } else {
      developer.log('❌ [OrderListTab] Complete ride API call failed');
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Failed to complete ride".tr);
    }
  }

  /// Show OTP dialog for starting ride
  void _showOTPDialog(BuildContext context, OrderModel orderModel, ActiveOrderController controller) {
    // Navigate to order detail screen which has the OTP dialog
    Get.to(() => OrderDetailScreen(orderModel: orderModel));
  }

  /// Refresh orders for this tab
  Future<void> _refreshOrders(BuildContext context) async {
    try {
      await OrderPollingService.instance.forceRefresh(
        driverId: driverId,
        statuses: tab.statuses,
        paymentStatus: tab.paymentStatus,
      );
      developer.log('✅ [OrderListTab] Orders refreshed for ${tab.label}');
    } catch (e) {
      developer.log('❌ [OrderListTab] Error refreshing orders: $e');
      ShowToastDialog.showToast("Failed to refresh orders".tr);
    }
  }
}

