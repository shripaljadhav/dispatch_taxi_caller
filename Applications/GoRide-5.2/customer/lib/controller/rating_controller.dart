import 'dart:io';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/intercity_order_model.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../model/review_model.dart';

class RatingController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  RxBool isLoading = true.obs;
  RxDouble rating = 1.0.obs;
  Rx<TextEditingController> commentController = TextEditingController().obs;
  RxDouble tipAmount = 0.0.obs;
  RxString selectedTipType = ''.obs; // '5%', '10%', '15%', 'custom'
  Rx<TextEditingController> customTipController = TextEditingController().obs;
  RxList<String> selectedTags = <String>[].obs; // Quick rating tags
  RxList<File> reviewPhotos = <File>[].obs; // Photos uploaded for review

  Rx<ReviewModel> reviewModel = ReviewModel().obs;
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  
  // Available quick rating tags
  final List<String> availableTags = [
    'Clean car',
    'Polite driver',
    'Safe driving',
    'AC working',
    'Late arrival',
  ];
  
  final ImagePicker _imagePicker = ImagePicker();
  
  final ApiService _apiService = ApiService.instance;

  @override
  void onInit() {
    super.onInit();
    // Listen to custom tip input changes
    customTipController.value.addListener(() {
      if (selectedTipType.value == 'custom') {
        final value = customTipController.value.text;
        final amount = double.tryParse(value);
        if (amount != null && amount > 0) {
          tipAmount.value = amount;
        } else {
          tipAmount.value = 0.0;
        }
      }
    });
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
    final driverId = type.value == "orderModel" ? orderModel.value.driverId.toString() : intercityOrderModel.value.driverId.toString();
    final driver = await _api.getDriverById(driverId);
    if (driver != null) {
      driverModel.value = driver;
    }
    
    // Load review from API
    final orderId = type.value == "orderModel" ? orderModel.value.id.toString() : intercityOrderModel.value.id.toString();
    ReviewModel? review = await _api.getReviewByOrderId(orderId);
    if (review != null) {
      reviewModel.value = review;
      rating.value = double.parse(reviewModel.value.rating.toString());
      commentController.value.text = reviewModel.value.comment.toString();
      if (review.tags != null) {
        selectedTags.value = List<String>.from(review.tags!);
      }
    }
    isLoading.value = false;
    update();
  }

  void setTip(String tipType, double? customAmount) {
    selectedTipType.value = tipType;
    final baseAmountString = this.type.value == "orderModel" 
        ? (orderModel.value.finalRate ?? "0") 
        : (intercityOrderModel.value.finalRate ?? "0");
    final baseAmount = double.tryParse(baseAmountString.toString()) ?? 0.0;
    
    if (tipType == 'custom' && customAmount != null) {
      tipAmount.value = customAmount;
    } else if (tipType == '5%') {
      tipAmount.value = baseAmount * 0.05;
    } else if (tipType == '10%') {
      tipAmount.value = baseAmount * 0.10;
    } else if (tipType == '15%') {
      tipAmount.value = baseAmount * 0.15;
    } else {
      tipAmount.value = 0.0;
    }
    update();
  }

  Future<bool> addTip(String orderId) async {
    if (tipAmount.value <= 0) return true; // No tip, skip
    
    try {
      final response = await _apiService.post<Map<String, dynamic>>(
        '/mobile/orders/$orderId/tip',
        body: {'tip_amount': tipAmount.value},
      );
      return response.success;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add tip: $e');
      return false;
    }
  }

  /// Pick image from gallery or camera
  Future<void> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      
      if (image != null) {
        reviewPhotos.add(File(image.path));
        update();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image: $e');
    }
  }

  /// Remove photo from list
  void removePhoto(int index) {
    if (index >= 0 && index < reviewPhotos.length) {
      reviewPhotos.removeAt(index);
      update();
    }
  }

  /// Show image source selection dialog
  Future<void> showImageSourceDialog() async {
    return Get.dialog(
      AlertDialog(
        title: Text('Select Image Source'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text('Gallery'.tr),
              onTap: () {
                Get.back();
                pickImage(source: ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text('Camera'.tr),
              onTap: () {
                Get.back();
                pickImage(source: ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Upload photos using API
  Future<List<String>> uploadPhotos() async {
    if (reviewPhotos.isEmpty) return [];
    
    List<String> uploadedUrls = [];
    try {
      final api = ApiRepository();
      for (var photo in reviewPhotos) {
        // Upload using API
        final url = await api.uploadProfileImage(photo);
        if (url != null) {
          uploadedUrls.add(url);
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload photos: $e');
    }
    return uploadedUrls;
  }
}
