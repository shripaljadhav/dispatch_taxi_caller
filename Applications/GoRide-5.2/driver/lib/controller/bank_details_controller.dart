import 'package:driver/model/bank_details_model.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BankDetailsController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  Rx<TextEditingController> bankNameController = TextEditingController().obs;
  Rx<TextEditingController> branchNameController = TextEditingController().obs;
  Rx<TextEditingController> holderNameController = TextEditingController().obs;
  Rx<TextEditingController> accountNumberController = TextEditingController().obs;
  Rx<TextEditingController> otherInformationController = TextEditingController().obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getBankDetails();
    super.onInit();
  }

  RxBool isLoading = true.obs;
  Rx<BankDetailsModel> bankDetailsModel = BankDetailsModel().obs;

  getBankDetails() async {
    try {
      // Load bank details from API
      final bankDetails = await _api.getBankDetails();
      if (bankDetails != null) {
        bankDetailsModel.value = bankDetails;
        bankNameController.value.text = bankDetailsModel.value.bankName.toString();
        branchNameController.value.text = bankDetailsModel.value.bankName.toString();
        holderNameController.value.text = bankDetailsModel.value.holderName.toString();
        accountNumberController.value.text = bankDetailsModel.value.accountNumber.toString();
        otherInformationController.value.text = bankDetailsModel.value.otherInformation.toString();
      }
    } catch (e) {
      debugPrint('❌ [BankDetailsController] Error loading bank details: $e');
    } finally {
      isLoading.value = false;
    }
    update();
  }
}
