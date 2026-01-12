// HomeScreen with status-based tabs and pull-to-refresh
import 'package:driver/constant/constant.dart';
import 'package:driver/controller/home_controller.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/ui/dashboard_screen.dart';
import 'package:driver/ui/orders/order_list_tab.dart';
import 'package:driver/ui/orders/order_tab_config.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    // Initialize controller but don't wait for it - tabs load their own data
    Get.put(HomeController(), permanent: false);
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
              // If navigated via Get.off, go to dashboard
              Get.offAll(() => const DashBoardScreen());
            }
          },
          tooltip: 'Back'.tr,
        ),
        title: Text(
          'My Orders'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 2,
            width: double.infinity,
            color: AppColors.primary,
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.background,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: FutureBuilder<String?>(
                    future: ApiService.instance.getUserId(),
                    builder: (context, userIdSnapshot) {
                      if (!userIdSnapshot.hasData || userIdSnapshot.data == null) {
                        return Constant.loader(context);
                      }

                      final tabs = OrderTabConfig.tabs;
                      return DefaultTabController(
                        length: tabs.length,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TabBar(
                              isScrollable: true, // Allow horizontal scrolling for many tabs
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
                                children: tabs.map((tab) => OrderListTab(
                                  tab: tab,
                                  driverId: userIdSnapshot.data!,
                                  themeChange: themeChange,
                                )).toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
