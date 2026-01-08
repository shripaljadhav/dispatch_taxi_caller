import 'package:customer/model/on_boarding_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnBoardingController extends GetxController {
  var selectedPageIndex = 0.obs;

  bool get isLastPage => selectedPageIndex.value == onBoardingList.length - 1;
  var pageController = PageController();

  @override
  void onInit() {
    // TODO: implement onInit
    getOnBoardingData();
    super.onInit();
  }

  RxBool isLoading = true.obs;
  RxList<OnBoardingModel> onBoardingList = <OnBoardingModel>[].obs;

  getOnBoardingData() async {
    try {
      // Load onboarding screens from API
      final response = await ApiService.instance.get('/onboarding', requireAuth: false);
      if (response.success && response.data != null) {
        final data = response.data is List ? response.data : (response.data as Map)['data'];
        onBoardingList.value = (data as List).map((item) => OnBoardingModel.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('❌ [OnBoardingController] Error loading onboarding: $e');
    } finally {
      isLoading.value = false;
    }
    update();
  }
}
