import 'package:driver/model/subscription_history.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubscriptionHistoryController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  RxBool isLoading = true.obs;
  RxList<SubscriptionHistoryModel> subscriptionHistoryList = <SubscriptionHistoryModel>[].obs;

  @override
  void onInit() {
    getAllSubscriptionList();
    super.onInit();
  }

  getAllSubscriptionList() async {
    try {
      final history = await _api.getSubscriptionHistory();
      subscriptionHistoryList.value = history.map((h) => SubscriptionHistoryModel.fromJson(h)).toList();
    } catch (e) {
      debugPrint('❌ Error loading subscription history: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
