import 'package:driver/model/document_model.dart';
import 'package:driver/model/driver_document_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:get/get.dart';

class OnlineRegistrationController extends GetxController {
  RxBool isLoading = true.obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getDocument();
    super.onInit();
  }

  RxList documentList = <DocumentModel>[].obs;
  RxList driverDocumentList = <Documents>[].obs;

  getDocument() async {
    try {
      // Load document list from API
      final response = await ApiService.instance.get<List>(
        '/documents',
        requireAuth: false,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        documentList.value = (response.data as List)
            .map((json) => DocumentModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Error loading documents
    }

    try {
      // Load driver documents from API
      final response = await ApiService.instance.get<Map<String, dynamic>>(
        '/mobile/driver/documents',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (response.success && response.data != null) {
        final driverDoc = DriverDocumentModel.fromJson(response.data!);
        if (driverDoc.documents != null) {
          driverDocumentList.value = driverDoc.documents!;
        }
      }
    } catch (e) {
      // Error loading driver documents
    }
    
    isLoading.value = false;
    update();
  }
}
