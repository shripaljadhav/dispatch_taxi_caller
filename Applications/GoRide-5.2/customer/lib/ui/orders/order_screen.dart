// import removed - not needed
import 'package:customer/constant/constant.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/order_polling_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/ui/dashboard_screen.dart';
import 'package:customer/ui/orders/order_list_tab.dart';
import 'package:customer/ui/orders/order_search_screen.dart';
import 'package:customer/ui/orders/order_tab_config.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/utils/order_stream_adapter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:developer' as developer;

class OrderScreen extends StatefulWidget {
  final String? initialTabId; // For navigation from notifications
  final String? orderIdToTrack; // Order ID to track for auto-tab switching

  const OrderScreen({super.key, this.initialTabId, this.orderIdToTrack});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  String? _userId;
  String? _trackedOrderId;
  StreamSubscription<List<OrderModel>>? _allOrdersSubscription;

  @override
  void initState() {
    super.initState();
    _trackedOrderId = widget.orderIdToTrack;
    _initializeTabs();
  }

  Future<void> _initializeTabs() async {
    final userId = await ApiService.instance.getUserId();
    if (userId != null && mounted) {
      setState(() {
        _userId = userId;
      });

      // Set initial tab if provided
      final tabs = OrderTabConfig.tabs;
      _tabController = TabController(
        length: tabs.length,
        vsync: this,
        initialIndex: widget.initialTabId != null
            ? tabs.indexWhere((tab) => tab.id == widget.initialTabId) ?? 0
            : 0,
      );

      // Listen to all orders stream to detect status changes
      if (_trackedOrderId != null) {
        _listenToOrderStatusChanges(userId);
      }

      // Listen to tab changes - stop tracking if user manually switches tabs
      // _tabController is guaranteed to be non-null here since we just assigned it
      _tabController!.addListener(() {
        if (!_tabController!.indexIsChanging && _trackedOrderId != null) {
          // User manually switched tabs, stop auto-tracking
          developer.log('🔄 [OrderScreen] User manually switched tabs, stopping auto-tracking');
          _allOrdersSubscription?.cancel();
          _trackedOrderId = null;
        }
      });
    }
  }

  void _listenToOrderStatusChanges(String userId) {
    // Subscribe to "All" tab stream to monitor all orders
    final allOrdersStream = OrderStreamAdapter.getOrdersStream(
      userId: userId,
      statuses: [
        Constant.ridePlaced,
        Constant.driverAccepted,
        Constant.driverArrived,
        Constant.rideStarted,
        Constant.rideInProgress,
        Constant.rideActive,
        Constant.rideComplete,
      ],
      paymentStatus: null, // Monitor all orders regardless of payment status
      useApi: true,
    );

    _allOrdersSubscription = allOrdersStream.listen((orders) {
      if (_trackedOrderId != null && mounted) {
        final trackedOrder = orders.firstWhere(
          (order) => order.id == _trackedOrderId,
          orElse: () => OrderModel(),
        );

        if (trackedOrder.id != null && trackedOrder.status != null) {
          _switchToTabForStatus(trackedOrder.status!);
        }
      }
    });
  }

  void _switchToTabForStatus(String status) {
    if (_tabController == null) return;
    
    final targetTabIndex = OrderTabConfig.getTabIndexForStatus(status);

    // Only switch if different from current tab
    if (_tabController!.index != targetTabIndex && mounted) {
      final tabs = OrderTabConfig.tabs;
      developer.log('🔄 [OrderScreen] Auto-switching to tab: ${tabs[targetTabIndex].label} for status: $status');
      _tabController!.animateTo(targetTabIndex);
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _allOrdersSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    
    if (_userId == null) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Get.back();
              } else {
                Get.offAll(() => DashBoardScreen());
              }
            },
            tooltip: 'Back'.tr,
          ),
          title: Text(
            'My Rides'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
        ),
        body: Constant.loader(),
      );
    }

    final tabs = OrderTabConfig.tabs;
    
    // If tab controller not initialized yet, show loader
    if (_tabController == null) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Get.back();
              } else {
                Get.offAll(() => DashBoardScreen());
              }
            },
            tooltip: 'Back'.tr,
          ),
          title: Text(
            'My Rides'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
        ),
        body: Constant.loader(),
      );
    }
    
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Navigate back - if no previous route, go to dashboard/home
            if (Navigator.canPop(context)) {
              Get.back();
            } else {
              // If navigated via Get.offAll, go to dashboard
              Get.offAll(() => DashBoardScreen());
            }
          },
          tooltip: 'Back'.tr,
        ),
        title: Text(
          'My Rides'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => Get.to(OrderSearchScreen()),
            tooltip: 'Search orders'.tr,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: Responsive.width(2, context),
            width: Responsive.width(100, context),
            color: AppColors.primary,
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.background, borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TabBar(
                        controller: _tabController!,
                        isScrollable: true,
                        indicatorColor: AppColors.darkModePrimary,
                        labelColor: AppColors.darkModePrimary,
                        unselectedLabelColor: Colors.grey,
                        tabs: tabs.map((tab) => Tab(
                          child: Text(
                            tab.label.tr,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(),
                          ),
                        )).toList(),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController!,
                          children: tabs.map((tab) => OrderListTab(
                            tab: tab,
                            userId: _userId!,
                            themeChange: themeChange,
                          )).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
