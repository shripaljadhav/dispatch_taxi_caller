import 'package:driver/model/intercity_order_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/review_model.dart';

class RatingController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  RxBool isLoading = true.obs;
  RxDouble rating = 0.0.obs;
  Rx<TextEditingController> commentController = TextEditingController().obs;

  Rx<ReviewModel> reviewModel = ReviewModel().obs;
  Rx<UserModel> userModel = UserModel().obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getArgument();
  }

  Rx<OrderModel> orderModel = OrderModel().obs;
  Rx<InterCityOrderModel> intercityOrderModel = InterCityOrderModel().obs;

  RxString type = "".obs;

  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      type.value = argumentData['type'];
      if (type.value == "orderModel") {
        orderModel.value = argumentData['orderModel'];
      } else {
        intercityOrderModel.value = argumentData['interCityOrderModel'];
      }
    }
    final userId = type.value == "orderModel" ? orderModel.value.userId.toString() : intercityOrderModel.value.userId.toString();
    final customer = await _api.getCustomerById(userId);
    if (customer != null) {
      userModel.value = customer;
    }
    
    final orderId = type.value == "orderModel" ? orderModel.value.id.toString() : intercityOrderModel.value.id.toString();
    final review = await _api.getReviewByOrderId(orderId);
    if (review != null) {
      reviewModel.value = ReviewModel.fromJson(review);
      rating.value = double.parse(reviewModel.value.rating.toString());
      commentController.value.text = reviewModel.value.comment.toString();
    }
    isLoading.value = false;
    update();
  }
}
