import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/ui/auth_screen/login_screen.dart';
import 'package:driver/ui/bank_details/bank_details_screen.dart';
import 'package:driver/ui/chat_screen/inbox_screen.dart';
import 'package:driver/ui/freight/freight_screen.dart';
import 'package:driver/ui/notifications/notifications_screen.dart';
import 'package:driver/ui/driver_home_screen.dart'; // NEW: Map-based home screen
import 'package:driver/ui/intercity_screen/home_intercity_screen.dart';
import 'package:driver/ui/online_registration/online_registartion_screen.dart';
import 'package:driver/ui/earnings/earnings_dashboard_screen.dart';
import 'package:driver/ui/performance/performance_screen.dart';
import 'package:driver/ui/profile_screen/profile_screen.dart';
import 'package:driver/ui/settings_screen/setting_screen.dart';
import 'package:driver/ui/shift/shift_management_screen.dart';
import 'package:driver/ui/subscription_plan_screen/subscription_history.dart';
import 'package:driver/ui/subscription_plan_screen/subscription_list_screen.dart';
import 'package:driver/ui/vehicle_information/vehicle_information_screen.dart';
import 'package:driver/ui/wallet/wallet_screen.dart';
import 'package:driver/utils/utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashBoardController extends GetxController {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  RxList<DrawerItem> drawerItems = <DrawerItem>[].obs;

  getDrawerItemWidget(int pos) {
    // Ola/Uber Style - Simplified, No Duplicates
    // Each feature appears in ONE place only
    if (Constant.isSubscriptionModelApplied == true) {
      switch (pos) {
        case 0:
          return const DriverHomeScreen(); // City - Map-based home
        case 1:
          return const HomeIntercityScreen(); // OutStation
        case 2:
          return const FreightScreen(); // Freight
        case 3:
          return const EarningsDashboardScreen(); // Earnings - Main CTA: Cash Out
        case 4:
          return const WalletScreen(); // Wallet - Main CTA: Add Money, Transfer to Bank (includes Bank Details)
        case 5:
          // TODO: Create SafetyScreen with Emergency SOS button
          // For now, show placeholder
          return Center(child: Text('Safety Screen - Coming Soon\nEmergency SOS feature will be here'.tr));
        case 6:
          // TODO: Create HelpSupportScreen with FAQs, Report Issue, Chat
          // For now, use InboxScreen as fallback
          return const InboxScreen(); // Help & Support - Main CTA: Report Issue, Chat
        case 7:
          return const ProfileScreen(); // Profile - Main CTA: Upload Photo, Edit Info (includes Vehicle Info, Performance)
        case 8:
          return const SettingScreen(); // Settings - Main CTA: Navigation Preference (includes Notifications, Shift Management)
        case 9:
          // TODO: Create ReferralScreen with Share Link, Stats
          // For now, show placeholder
          return Center(child: Text('Refer & Earn - Coming Soon\nShare referral link to earn bonuses'.tr));
        case 10:
          if (Constant.isVerifyDocument == true) {
            return const OnlineRegistrationScreen();
          } else {
            // Skip to next index
            return const SubscriptionListScreen();
          }
        case 11:
          return Constant.isVerifyDocument == true ? const SubscriptionListScreen() : const SubscriptionHistory();
        case 12:
          return Constant.isVerifyDocument == true ? const SubscriptionHistory() : const Text("Error");
        default:
          return const Text("Error");
      }
    } else {
      switch (pos) {
        case 0:
          return const DriverHomeScreen(); // City - Map-based home
        case 1:
          return const HomeIntercityScreen(); // OutStation
        case 2:
          return const FreightScreen(); // Freight
        case 3:
          return const EarningsDashboardScreen(); // Earnings - Main CTA: Cash Out
        case 4:
          return const WalletScreen(); // Wallet - Main CTA: Add Money, Transfer to Bank (includes Bank Details)
        case 5:
          // TODO: Create SafetyScreen with Emergency SOS button
          return Center(child: Text('Safety Screen - Coming Soon\nEmergency SOS feature will be here'.tr));
        case 6:
          // TODO: Create HelpSupportScreen with FAQs, Report Issue, Chat
          return const InboxScreen(); // Help & Support - Main CTA: Report Issue, Chat
        case 7:
          return const ProfileScreen(); // Profile - Main CTA: Upload Photo, Edit Info (includes Vehicle Info, Performance)
        case 8:
          return const SettingScreen(); // Settings - Main CTA: Navigation Preference (includes Notifications, Shift Management)
        case 9:
          // TODO: Create ReferralScreen with Share Link, Stats
          return Center(child: Text('Refer & Earn - Coming Soon\nShare referral link to earn bonuses'.tr));
        case 10:
          if (Constant.isVerifyDocument == true) {
            return const OnlineRegistrationScreen();
          } else {
            return const SubscriptionHistory();
          }
        case 11:
          return Constant.isVerifyDocument == true ? const SubscriptionHistory() : const Text("Error");
        default:
          return const Text("Error");
      }
    }
  }

  RxInt selectedDrawerIndex = 0.obs;

  onSelectItem(int index) async {
    // Ola/Uber Style - Simplified logout index calculation
    // Logout is always at the last index in drawerItems
    final logoutIndex = drawerItems.length - 1;
    if (index == logoutIndex) {
      await FirebaseAuth.instance.signOut();
      Get.offAll(const LoginScreen());
    } else {
      selectedDrawerIndex.value = index;
    }

    Get.back();
  }

  @override
  void onInit() {
    // TODO: implement onInit
    setDrawerList();
    getLocation();
    super.onInit();
  }

  setDrawerList() {
    // Ola/Uber Style Simplified Menu - No Duplicates
    // Each feature in ONE place only
    if (Constant.isSubscriptionModelApplied == true) {
      drawerItems.value = [
        DrawerItem('City'.tr, "assets/icons/ic_city.svg"), // index 0
        DrawerItem('OutStation'.tr, "assets/icons/ic_intercity.svg"), // index 1
        DrawerItem('Freight'.tr, "assets/icons/ic_freight.svg"), // index 2
        DrawerItem('Earnings'.tr, "assets/icons/ic_wallet.svg"), // index 3 - Main CTA: Cash Out
        DrawerItem('Wallet'.tr, "assets/icons/ic_wallet.svg"), // index 4 - Main CTA: Add Money, Transfer to Bank
        DrawerItem('Safety'.tr, "assets/icons/ic_settings.svg"), // index 5 - Main CTA: Emergency SOS (NEW - to be created)
        DrawerItem('Help & Support'.tr, "assets/icons/ic_inbox.svg"), // index 6 - Main CTA: Report Issue, Chat (NEW - to be created)
        DrawerItem('Profile'.tr, "assets/icons/ic_profile.svg"), // index 7 - Main CTA: Upload Photo, Edit Info (includes Vehicle Info, Performance)
        DrawerItem('Settings'.tr, "assets/icons/ic_settings.svg"), // index 8 - Main CTA: Navigation Preference (includes Notifications, Shift Management)
        DrawerItem('Refer & Earn'.tr, "assets/icons/ic_settings.svg"), // index 9 - Main CTA: Share Link (NEW - to be created)
        if (Constant.isVerifyDocument == true) DrawerItem('Online Registration'.tr, "assets/icons/ic_document.svg"), // index 10 (if verify doc)
        DrawerItem('Subscription'.tr, "assets/icons/ic_subscription.svg"), // index 10/11
        DrawerItem('Subscription History'.tr, "assets/icons/ic_subscription_history.svg"), // index 11/12
        DrawerItem('Log out'.tr, "assets/icons/ic_logout.svg"), // index 12/13/14
      ];
    } else {
      drawerItems.value = [
        DrawerItem('City'.tr, "assets/icons/ic_city.svg"), // index 0
        DrawerItem('OutStation'.tr, "assets/icons/ic_intercity.svg"), // index 1
        DrawerItem('Freight'.tr, "assets/icons/ic_freight.svg"), // index 2
        DrawerItem('Earnings'.tr, "assets/icons/ic_wallet.svg"), // index 3 - Main CTA: Cash Out
        DrawerItem('Wallet'.tr, "assets/icons/ic_wallet.svg"), // index 4 - Main CTA: Add Money, Transfer to Bank
        DrawerItem('Safety'.tr, "assets/icons/ic_settings.svg"), // index 5 - Main CTA: Emergency SOS (NEW - to be created)
        DrawerItem('Help & Support'.tr, "assets/icons/ic_inbox.svg"), // index 6 - Main CTA: Report Issue, Chat (NEW - to be created)
        DrawerItem('Profile'.tr, "assets/icons/ic_profile.svg"), // index 7 - Main CTA: Upload Photo, Edit Info (includes Vehicle Info, Performance)
        DrawerItem('Settings'.tr, "assets/icons/ic_settings.svg"), // index 8 - Main CTA: Navigation Preference (includes Notifications, Shift Management)
        DrawerItem('Refer & Earn'.tr, "assets/icons/ic_settings.svg"), // index 9 - Main CTA: Share Link (NEW - to be created)
        if (Constant.isVerifyDocument == true) DrawerItem('Online Registration'.tr, "assets/icons/ic_document.svg"), // index 10 (if verify doc)
        DrawerItem('Subscription History'.tr, "assets/icons/ic_subscription_history.svg"), // index 10/11
        DrawerItem('Log out'.tr, "assets/icons/ic_logout.svg"), // index 11/12/13
      ];
    }
  }

  getLocation() async {
    await Utils.determinePosition();
  }

  Rx<DateTime> currentBackPressTime = DateTime.now().obs;

  Future<bool> onWillPop() {
    DateTime now = DateTime.now();
    if (now.difference(currentBackPressTime.value) > const Duration(seconds: 2)) {
      currentBackPressTime.value = now;
      ShowToastDialog.showToast(
        "Double press to exit",
      );
      return Future.value(false);
    }
    return Future.value(true);
  }
}

class DrawerItem {
  String title;
  String icon;

  DrawerItem(this.title, this.icon);
}
