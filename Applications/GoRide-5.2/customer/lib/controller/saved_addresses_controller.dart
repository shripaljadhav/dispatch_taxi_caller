import 'dart:developer';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/favorite_location_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/ui/saved_addresses/saved_addresses_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SavedAddressesController extends GetxController {
  RxList<FavoriteLocationModel> favoriteLocations = <FavoriteLocationModel>[].obs;
  RxBool isLoading = true.obs;
  RxBool isSaving = false.obs;

  // For adding/editing
  Rx<TextEditingController> nameController = TextEditingController().obs;
  Rx<TextEditingController> addressController = TextEditingController().obs;
  RxString selectedType = 'other'.obs; // 'home', 'work', 'other'
  Rx<LatLng?> selectedLocation = Rx<LatLng?>(null);
  RxInt? editingId; // null if creating new, id if editing

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  /// Load all favorite locations from API
  Future<void> loadFavorites() async {
    try {
      isLoading.value = true;
      final apiService = ApiService.instance;
      final userId = await apiService.getUserId();
      log('📥 [SavedAddresses] Loading favorites for user: $userId');
      final response = await apiService.get<List<dynamic>>(
        '/mobile/favorites',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((item) {
              return FavoriteLocationModel.fromJson(item as Map<String, dynamic>);
            }).toList();
          }
          return <FavoriteLocationModel>[];
        },
      );

      log('📥 [SavedAddresses] Load response: success=${response.success}, count=${response.data?.length ?? 0}');
      if (response.success && response.data != null) {
        favoriteLocations.value = (response.data! as List).map((item) => FavoriteLocationModel.fromJson(item as Map<String, dynamic>)).toList();
        log('✅ [SavedAddresses] Loaded ${favoriteLocations.value.length} favorites');
      } else {
        log('⚠️ [SavedAddresses] No favorites found or response failed');
        favoriteLocations.value = [];
      }
    } catch (e) {
      log('Error loading favorites: $e');
      ShowToastDialog.showToast('Failed to load saved addresses');
      favoriteLocations.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Create a new favorite location
  Future<void> createFavorite() async {
    if (nameController.value.text.isEmpty) {
      ShowToastDialog.showToast('Please enter a name');
      return;
    }
    if (addressController.value.text.isEmpty) {
      ShowToastDialog.showToast('Please enter an address');
      return;
    }
    if (selectedLocation.value == null) {
      ShowToastDialog.showToast('Please select a location on the map');
      return;
    }

    try {
      isSaving.value = true;
      final apiService = ApiService.instance;
      final favorite = FavoriteLocationModel(
        name: nameController.value.text.trim(),
        address: addressController.value.text.trim(),
        latitude: selectedLocation.value!.latitude,
        longitude: selectedLocation.value!.longitude,
        type: selectedType.value,
      );

      log('💾 [SavedAddresses] Saving favorite: ${favorite.toApiRequest()}');
      final response = await apiService.post<FavoriteLocationModel>(
        '/mobile/favorites',
        body: favorite.toApiRequest(),
        requireAuth: true,
        parser: (data) {
          return FavoriteLocationModel.fromJson(data as Map<String, dynamic>);
        },
      );

      log('💾 [SavedAddresses] Save response: success=${response.success}, message=${response.message}');
      if (response.success) {
        ShowToastDialog.showToast('Address saved successfully');
        await loadFavorites();
        Get.back();
        resetForm();
      } else {
        log('❌ [SavedAddresses] Save failed: ${response.message}');
        ShowToastDialog.showToast(response.message ?? 'Failed to save address');
      }
    } catch (e) {
      log('Error creating favorite: $e');
      ShowToastDialog.showToast('Failed to save address');
    } finally {
      isSaving.value = false;
    }
  }

  /// Update an existing favorite location
  Future<void> updateFavorite(int id) async {
    if (nameController.value.text.isEmpty) {
      ShowToastDialog.showToast('Please enter a name');
      return;
    }
    if (addressController.value.text.isEmpty) {
      ShowToastDialog.showToast('Please enter an address');
      return;
    }
    if (selectedLocation.value == null) {
      ShowToastDialog.showToast('Please select a location on the map');
      return;
    }

    try {
      isSaving.value = true;
      final apiService = ApiService.instance;
      final favorite = FavoriteLocationModel(
        name: nameController.value.text.trim(),
        address: addressController.value.text.trim(),
        latitude: selectedLocation.value!.latitude,
        longitude: selectedLocation.value!.longitude,
        type: selectedType.value,
      );

      final response = await apiService.put<FavoriteLocationModel>(
        '/mobile/favorites/$id',
        body: favorite.toApiRequest(),
        requireAuth: true,
        parser: (data) {
          return FavoriteLocationModel.fromJson(data as Map<String, dynamic>);
        },
      );

      if (response.success) {
        ShowToastDialog.showToast('Address updated successfully');
        await loadFavorites();
        Get.back();
        resetForm();
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to update address');
      }
    } catch (e) {
      log('Error updating favorite: $e');
      ShowToastDialog.showToast('Failed to update address');
    } finally {
      isSaving.value = false;
    }
  }

  /// Delete a favorite location
  Future<void> deleteFavorite(int id) async {
    try {
      final apiService = ApiService.instance;
      final response = await apiService.delete<void>(
        '/mobile/favorites/$id',
        requireAuth: true,
      );

      if (response.success) {
        ShowToastDialog.showToast('Address deleted successfully');
        await loadFavorites();
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to delete address');
      }
    } catch (e) {
      log('Error deleting favorite: $e');
      ShowToastDialog.showToast('Failed to delete address');
    }
  }

  /// Initialize form for editing
  void initEdit(FavoriteLocationModel favorite) {
    editingId = favorite.id != null ? RxInt(favorite.id!) : null;
    nameController.value.text = favorite.name ?? '';
    addressController.value.text = favorite.address ?? '';
    selectedType.value = favorite.type ?? 'other';
    if (favorite.latitude != null && favorite.longitude != null) {
      selectedLocation.value = LatLng(favorite.latitude!, favorite.longitude!);
    }
  }

  /// Reset form
  void resetForm() {
    editingId = null;
    nameController.value.clear();
    addressController.value.clear();
    selectedType.value = 'other';
    selectedLocation.value = null;
  }

  /// Get home address
  FavoriteLocationModel? getHomeAddress() {
    try {
      return favoriteLocations.firstWhere((fav) => fav.type == 'home');
    } catch (e) {
      return null;
    }
  }

  /// Get work address
  FavoriteLocationModel? getWorkAddress() {
    try {
      return favoriteLocations.firstWhere((fav) => fav.type == 'work');
    } catch (e) {
      return null;
    }
  }

  /// Get other addresses (not home/work)
  List<FavoriteLocationModel> getOtherAddresses() {
    return favoriteLocations.where((fav) => fav.type == 'other').toList();
  }

  @override
  void onClose() {
    nameController.value.dispose();
    addressController.value.dispose();
    super.onClose();
  }
}

