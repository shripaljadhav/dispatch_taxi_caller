import 'dart:io';

// import removed - not needed
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/document_model.dart';
import 'package:driver/model/driver_document_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class DetailsUploadController extends GetxController {
  Rx<DocumentModel> documentModel = DocumentModel().obs;

  Rx<TextEditingController> documentNumberController = TextEditingController().obs;
  Rx<TextEditingController> expireAtController = TextEditingController().obs;
  Rx<DateTime?> selectedDate = DateTime.now().obs;

  RxString frontImage = "".obs;
  RxString backImage = "".obs;

  RxBool isLoading = true.obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getArgument();
    super.onInit();
  }

  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      documentModel.value = argumentData['documentModel'];
    }
    getDocument();
    update();
  }

  Rx<Documents> documents = Documents().obs;

  getDocument() async {
    try {
      final response = await ApiService.instance.get<Map<String, dynamic>>(
        '/mobile/driver/documents',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (response.success && response.data != null) {
        final driverDoc = DriverDocumentModel.fromJson(response.data!);
        if (driverDoc.documents != null) {
          var contain = driverDoc.documents!.where((element) => element.documentId == documentModel.value.id);
          if (contain.isNotEmpty) {
            documents.value = driverDoc.documents!.firstWhere((itemToCheck) => itemToCheck.documentId == documentModel.value.id);

            documentNumberController.value.text = documents.value.documentNumber ?? '';
            frontImage.value = documents.value.frontImage ?? '';
            backImage.value = documents.value.backImage ?? '';
            if (documents.value.expireAt != null) {
              selectedDate.value = documents.value.expireAt!;
              expireAtController.value.text = DateFormat("dd-MM-yyyy").format(selectedDate.value!);
            }
          }
        }
      }
    } catch (e) {
      // Error loading document
    }
    
    isLoading.value = false;
  }

  final ImagePicker _imagePicker = ImagePicker();

  Future pickFile({required ImageSource source, required String type}) async {
    try {
      XFile? image = await _imagePicker.pickImage(source: source);
      if (image == null) return;
      Get.back();

      if (type == "front") {
        frontImage.value = image.path;
      } else {
        backImage.value = image.path;
      }
    } on PlatformException catch (e) {
      ShowToastDialog.showToast("Failed to Pick : \n $e");
    }
  }


  uploadDocument() async {
    ShowToastDialog.showLoader("Please wait".tr);
    
    try {
      final driverId = await ApiService.instance.getUserId();
      if (driverId == null || driverId.isEmpty) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Error: Driver ID not found");
        return;
      }
      
      String frontImageFileName = File(frontImage.value).path.split('/').last;
      String backImageFileName = File(backImage.value).path.split('/').last;

      if(frontImage.value.isNotEmpty && Constant().hasValidUrl(frontImage.value) == false){
        frontImage.value = await Constant.uploadUserImageToFireStorage(File(frontImage.value), "driverDocument/$driverId", frontImageFileName);
      }

      if(backImage.value.isNotEmpty && Constant().hasValidUrl(backImage.value) == false){
        backImage.value = await Constant.uploadUserImageToFireStorage(File(backImage.value), "driverDocument/$driverId", backImageFileName);
      }
      
      // Upload document via API
      final response = await ApiService.instance.post<Map<String, dynamic>>(
        '/mobile/driver/documents',
        body: {
          'document_id': documentModel.value.id,
          'document_number': documentNumberController.value.text,
          'front_image': frontImage.value,
          'back_image': backImage.value,
          if (documentModel.value.expireAt == true && selectedDate.value != null)
            'expire_at': selectedDate.value!.toIso8601String(),
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Document upload successfully");
        Get.back();
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Failed to upload document: ${response.message}");
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Error uploading document: $e");
    }
  }
}
