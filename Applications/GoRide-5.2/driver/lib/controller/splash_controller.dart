import 'dart:async';
import 'dart:developer';

import 'package:driver/constant/constant.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/ui/auth_screen/login_screen.dart';
import 'package:driver/ui/dashboard_screen.dart';
import 'package:driver/ui/on_boarding_screen.dart';
import 'package:driver/ui/subscription_plan_screen/subscription_list_screen.dart';
import 'package:driver/utils/Preferences.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/auth_service.dart';
import 'package:driver/services/api_service.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  @override
  void onInit() {
    // TODO: implement onInit
    Timer(const Duration(seconds: 3), () => redirectScreen());
    super.onInit();
  }

  redirectScreen() async {
    if (Preferences.getBoolean(Preferences.isFinishOnBoardingKey) == false) {
      Get.offAll(const OnBoardingScreen());
    } else {
      bool isLogin = await ApiService.instance.isLoggedIn();
      if (isLogin == true) {
        // Load driver profile from API
        DriverUserModel? userModel = await _api.getCurrentDriver();
        
        if (userModel != null) {
          log('🔍 [SplashController] Checking subscription for driver...');
          log('🔍 [SplashController] subscriptionPlanId: ${userModel.subscriptionPlanId}');
          log('🔍 [SplashController] subscriptionPlan: ${userModel.subscriptionPlan?.id}');
          log('🔍 [SplashController] subscriptionExpiryDate: ${userModel.subscriptionExpiryDate}');
          log('🔍 [SplashController] subscriptionPlan.expiryDay: ${userModel.subscriptionPlan?.expiryDay}');
          
          bool isPlanExpire = false;
          bool hasValidSubscription = false;
          
          // Check if subscription is required
          bool subscriptionRequired = Constant.isSubscriptionModelApplied == true || 
                                     (Constant.adminCommission?.isEnabled == true);
          
          log('🔍 [SplashController] subscriptionRequired: $subscriptionRequired');
          log('🔍 [SplashController] isSubscriptionModelApplied: ${Constant.isSubscriptionModelApplied}');
          log('🔍 [SplashController] adminCommission.isEnabled: ${Constant.adminCommission?.isEnabled}');
          
          // If subscription is not required, skip check
          if (!subscriptionRequired) {
            log('✅ [SplashController] Subscription not required, going to dashboard');
            Get.offAll(const DashBoardScreen());
            return;
          }
          
          // Check subscription status
          if (userModel.subscriptionPlanId != null && userModel.subscriptionPlanId!.isNotEmpty) {
            log('🔍 [SplashController] Driver has subscriptionPlanId: ${userModel.subscriptionPlanId}');
            
            // Driver has a subscription plan assigned
            if (userModel.subscriptionPlan?.id != null) {
              log('🔍 [SplashController] Subscription plan object found: ${userModel.subscriptionPlan?.id}');
              
              // Check expiry date
              if (userModel.subscriptionExpiryDate == null) {
                log('🔍 [SplashController] No expiry date, checking if plan is unlimited...');
                log('🔍 [SplashController] Plan expiryDay value: ${userModel.subscriptionPlan?.expiryDay}');
                // No expiry date - check if plan has unlimited expiry
                // For unlimited plans (duration_value = -1), expiryDay should be '-1' and subscription_expires_at should be null
                if (userModel.subscriptionPlan?.expiryDay == '-1' || userModel.subscriptionPlan?.expiryDay == '-1') {
                  // Unlimited plan - never expires
                  log('✅ [SplashController] Unlimited plan detected (expiryDay=-1), subscription valid');
                  hasValidSubscription = true;
                  isPlanExpire = false;
                } else {
                  // Plan requires expiry but none set - expired
                  log('❌ [SplashController] Plan requires expiry but none set - expired');
                  log('🔍 [SplashController] expiryDay was: ${userModel.subscriptionPlan?.expiryDay}');
                  isPlanExpire = true;
                  hasValidSubscription = false;
                }
              } else {
                // Has expiry date - check if it's in the future
                try {
                  DateTime expiryDate = userModel.subscriptionExpiryDate!;
                  log('🔍 [SplashController] Expiry date: $expiryDate, Now: ${DateTime.now()}');
                  isPlanExpire = expiryDate.isBefore(DateTime.now());
                  hasValidSubscription = !isPlanExpire;
                  log('🔍 [SplashController] isPlanExpire: $isPlanExpire, hasValidSubscription: $hasValidSubscription');
                } catch (e) {
                  log('❌ [SplashController] Error parsing expiry date: $e');
                  // Error parsing date - treat as expired
                  isPlanExpire = true;
                  hasValidSubscription = false;
                }
              }
            } else {
              log('⚠️ [SplashController] Plan ID exists but plan object is null');
              // Plan ID exists but plan object is null - might be syncing
              // Check expiry date directly
              if (userModel.subscriptionExpiryDate != null) {
                try {
                  DateTime expiryDate = userModel.subscriptionExpiryDate!;
                  isPlanExpire = expiryDate.isBefore(DateTime.now());
                  hasValidSubscription = !isPlanExpire;
                  log('🔍 [SplashController] Checked expiry date directly: isPlanExpire=$isPlanExpire');
                } catch (e) {
                  log('❌ [SplashController] Error parsing expiry date: $e');
                  isPlanExpire = true;
                  hasValidSubscription = false;
                }
              } else {
                log('❌ [SplashController] No expiry and no plan object - treating as expired');
                // No expiry and no plan object - treat as expired
                isPlanExpire = true;
                hasValidSubscription = false;
              }
            }
          } else {
            log('❌ [SplashController] No subscription plan ID - expired');
            // No subscription plan ID - expired
            isPlanExpire = true;
            hasValidSubscription = false;
          }
          
          // Navigate based on subscription status
          log('🎯 [SplashController] Final decision: hasValidSubscription=$hasValidSubscription, isPlanExpire=$isPlanExpire');
          if (hasValidSubscription && !isPlanExpire) {
            // Valid subscription - go to dashboard
            log('✅ [SplashController] Valid subscription, navigating to dashboard');
            Get.offAll(const DashBoardScreen());
          } else {
            // No subscription or expired - show subscription screen
            log('❌ [SplashController] No valid subscription, showing subscription screen');
            Get.offAll(const SubscriptionListScreen(), arguments: {"isShow": true});
          }
        }
      } else {
        Get.offAll(const LoginScreen());
      }
    }
  }
}
