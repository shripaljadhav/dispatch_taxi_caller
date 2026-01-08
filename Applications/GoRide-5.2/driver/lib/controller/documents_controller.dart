import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/api/driver_document_api_model.dart';
import 'package:driver/model/document_model.dart';
import 'package:driver/model/language_title.dart';
import 'package:driver/services/api_service.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class DocumentsController extends GetxController {
  final ApiService _apiService = ApiService.instance;

  RxList<DriverDocumentApiModel> documents = <DriverDocumentApiModel>[].obs;
  RxList<DocumentModel> documentTemplates = <DocumentModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isUploading = false.obs;

  // Selected document for upload/edit
  Rx<DocumentModel?> selectedDocument = Rx<DocumentModel?>(null);
  RxString documentNumber = ''.obs;
  RxString frontImagePath = ''.obs;
  RxString backImagePath = ''.obs;
  RxString expireAt = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadDocuments();
    loadDocumentTemplates();
  }

  /// Load driver documents from API
  Future<void> loadDocuments() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get<List<DriverDocumentApiModel>>(
        '/mobile/driver/documents',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((e) => DriverDocumentApiModel.fromJson(e as Map<String, dynamic>)).toList();
          }
          return <DriverDocumentApiModel>[];
        },
      );

      if (response.success && response.data != null) {
        documents.value = response.data!;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to load documents');
      }
    } catch (e) {
      log('Error loading documents: $e');
      ShowToastDialog.showToast('Failed to load documents');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load document templates
  Future<void> loadDocumentTemplates() async {
    try {
      // Try to get from API first
      final response = await _apiService.get<List<dynamic>>(
        '/documents',
        queryParams: {'enable': '1', 'is_deleted': '0'},
        requireAuth: false,
        parser: (data) {
          if (data is List) {
            return data;
          }
          return <dynamic>[];
        },
      );

      if (response.success && response.data != null) {
        // Convert API response to DocumentModel
        documentTemplates.value = response.data!.map((e) {
          final json = e as Map<String, dynamic>;
          // Convert API format to DocumentModel format
          return DocumentModel(
            id: json['id']?.toString() ?? json['firebase_id']?.toString(),
            enable: json['is_enabled'] as bool? ?? json['enable'] as bool?,
            frontSide: json['front_side_required'] as bool? ?? json['frontSide'] as bool?,
            backSide: json['back_side_required'] as bool? ?? json['backSide'] as bool?,
            expireAt: json['expiry_date_required'] as bool? ?? json['expireAt'] as bool?,
            title: json['title_translations'] != null
                ? (json['title_translations'] as List).map((t) {
                    if (t is Map) {
                      return LanguageTitle(type: t['type'] ?? t['language_code'] ?? 'en', title: t['title'] ?? '');
                    }
                    return LanguageTitle(type: 'en', title: t.toString());
                  }).toList()
                : json['title'] != null
                    ? [LanguageTitle(type: 'en', title: json['title'].toString())]
                    : null,
          );
        }).toList();
      } else {
        log('Failed to load document templates from API');
      }
    } catch (e) {
      log('Error loading document templates: $e');
    }
  }

  /// Pick image from gallery or camera
  Future<void> pickImage(ImageSource source, {required bool isFront}) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source, imageQuality: 85);

      if (image != null) {
        // Compress image
        final compressedImage = await _compressImage(File(image.path));
        
        if (isFront) {
          frontImagePath.value = compressedImage.path;
        } else {
          backImagePath.value = compressedImage.path;
        }
      }
    } catch (e) {
      log('Error picking image: $e');
      ShowToastDialog.showToast('Failed to pick image');
    }
  }

  /// Compress image (simple implementation without external package)
  Future<File> _compressImage(File file) async {
    // For now, return file as-is
    // Can be enhanced with image compression library if needed
    return file;
  }

  /// Convert image to base64
  Future<String> _imageToBase64(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64String = base64Encode(bytes);
    return 'data:image/jpeg;base64,$base64String';
  }

  /// Upload document
  Future<bool> uploadDocument() async {
    if (selectedDocument.value == null) {
      ShowToastDialog.showToast('Please select a document type');
      return false;
    }

    if (documentNumber.value.isEmpty) {
      ShowToastDialog.showToast('Please enter document number');
      return false;
    }

    if (frontImagePath.value.isEmpty) {
      ShowToastDialog.showToast('Please upload front image');
      return false;
    }

    try {
      isUploading.value = true;
      ShowToastDialog.showLoader('Uploading document...');

      // Convert images to base64
      final frontImageBase64 = await _imageToBase64(File(frontImagePath.value));
      String? backImageBase64;
      if (backImagePath.value.isNotEmpty) {
        backImageBase64 = await _imageToBase64(File(backImagePath.value));
      }

      final requestData = {
        'document_id': selectedDocument.value!.id,
        'document_number': documentNumber.value,
        'front_image': frontImageBase64,
        if (backImageBase64 != null) 'back_image': backImageBase64,
        if (expireAt.value.isNotEmpty) 'expire_at': expireAt.value,
      };

      final response = await _apiService.post<DriverDocumentApiModel>(
        '/mobile/driver/documents',
        body: requestData,
        requireAuth: true,
        parser: (data) => DriverDocumentApiModel.fromJson(data as Map<String, dynamic>),
      );

      ShowToastDialog.closeLoader();
      isUploading.value = false;

      if (response.success) {
        ShowToastDialog.showToast('Document uploaded successfully. Waiting for verification.');
        clearFields();
        await loadDocuments();
        return true;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to upload document');
        return false;
      }
    } catch (e) {
      log('Error uploading document: $e');
      ShowToastDialog.closeLoader();
      isUploading.value = false;
      ShowToastDialog.showToast('Failed to upload document');
      return false;
    }
  }

  /// Set document for editing
  void setEditData(DriverDocumentApiModel document) {
    selectedDocument.value = documentTemplates.firstWhereOrNull(
      (template) => template.id == document.documentId?.toString(),
    );
    documentNumber.value = document.documentNumber ?? '';
    frontImagePath.value = document.frontImage ?? '';
    backImagePath.value = document.backImage ?? '';
    expireAt.value = document.expireAt ?? '';
  }

  /// Clear form fields
  void clearFields() {
    selectedDocument.value = null;
    documentNumber.value = '';
    frontImagePath.value = '';
    backImagePath.value = '';
    expireAt.value = '';
  }

  /// Get document status color
  String getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'verified':
        return 'green';
      case 'rejected':
        return 'red';
      case 'pending':
      default:
        return 'orange';
    }
  }
}

