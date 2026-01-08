import 'dart:developer';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/emergency_contact_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:get/get.dart';

class EmergencyContactsController extends GetxController {
  final ApiService _apiService = ApiService.instance;

  RxList<EmergencyContactModel> contacts = <EmergencyContactModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isSaving = false.obs;

  // Form fields
  RxString name = ''.obs;
  RxString phoneNumber = ''.obs;
  RxString countryCode = '+1'.obs;
  RxString relationship = ''.obs;
  RxBool isPrimary = false.obs;
  var editingId = Rx<int?>(null);

  @override
  void onInit() {
    super.onInit();
    loadContacts();
  }

  /// Load emergency contacts from API
  Future<void> loadContacts() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get<List<EmergencyContactModel>>(
        '/mobile/emergency-contacts',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((e) => EmergencyContactModel.fromJson(e as Map<String, dynamic>)).toList();
          }
          return <EmergencyContactModel>[];
        },
      );

      if (response.success && response.data != null) {
        contacts.value = response.data!;
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to load emergency contacts');
      }
    } catch (e) {
      log('Error loading emergency contacts: $e');
      ShowToastDialog.showToast('Failed to load emergency contacts');
    } finally {
      isLoading.value = false;
    }
  }

  /// Save or update emergency contact
  Future<bool> saveContact() async {
    if (name.value.isEmpty || phoneNumber.value.isEmpty) {
      ShowToastDialog.showToast('Please fill in all required fields');
      return false;
    }

    try {
      isSaving.value = true;

      final contactData = {
        'name': name.value,
        'phone_number': phoneNumber.value,
        'country_code': countryCode.value,
        'relationship': relationship.value.isEmpty ? null : relationship.value,
        'is_primary': isPrimary.value,
      };

      final currentEditingId = editingId.value;
      if (currentEditingId != null) {
        // Update existing contact
        final response = await _apiService.put<EmergencyContactModel>(
          '/mobile/emergency-contacts/$currentEditingId',
          body: contactData,
          requireAuth: true,
          parser: (data) => EmergencyContactModel.fromJson(data as Map<String, dynamic>),
        );

        if (response.success) {
          ShowToastDialog.showToast('Emergency contact updated successfully');
          await loadContacts();
          clearFields();
          return true;
        } else {
          ShowToastDialog.showToast(response.message ?? 'Failed to update emergency contact');
          return false;
        }
      } else {
        // Create new contact
        final response = await _apiService.post<EmergencyContactModel>(
          '/mobile/emergency-contacts',
          body: contactData,
          requireAuth: true,
          parser: (data) => EmergencyContactModel.fromJson(data as Map<String, dynamic>),
        );

        if (response.success) {
          ShowToastDialog.showToast('Emergency contact added successfully');
          await loadContacts();
          clearFields();
          return true;
        } else {
          ShowToastDialog.showToast(response.message ?? 'Failed to add emergency contact');
          return false;
        }
      }
    } catch (e) {
      log('Error saving emergency contact: $e');
      ShowToastDialog.showToast('Failed to save emergency contact');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  /// Delete emergency contact
  Future<void> deleteContact(int id) async {
    try {
      final response = await _apiService.delete<Map<String, dynamic>>(
        '/mobile/emergency-contacts/$id',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        ShowToastDialog.showToast('Emergency contact deleted successfully');
        await loadContacts();
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to delete emergency contact');
      }
    } catch (e) {
      log('Error deleting emergency contact: $e');
      ShowToastDialog.showToast('Failed to delete emergency contact');
    }
  }

  /// Set contact for editing
  void setEditData(EmergencyContactModel contact) {
    editingId.value = contact.id;
    name.value = contact.name ?? '';
    phoneNumber.value = contact.phoneNumber ?? '';
    countryCode.value = contact.countryCode ?? '+1';
    relationship.value = contact.relationship ?? '';
    isPrimary.value = contact.isPrimary ?? false;
  }

  /// Clear form fields
  void clearFields() {
    editingId.value = null;
    name.value = '';
    phoneNumber.value = '';
    countryCode.value = '+1';
    relationship.value = '';
    isPrimary.value = false;
  }

  /// Toggle primary status
  void togglePrimary() {
    isPrimary.value = !isPrimary.value;
  }
}

