import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/saved_addresses_controller.dart';
import 'package:customer/model/favorite_location_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/widget/place_picker_osm.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:provider/provider.dart';

class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<SavedAddressesController>(
      init: SavedAddressesController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Text(
              'Saved Addresses'.tr,
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
          ),
          body: controller.isLoading.value
              ? Constant.loader()
              : Column(
                  children: [
                    // Home/Work Quick Actions
                    if (controller.getHomeAddress() == null || controller.getWorkAddress() == null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        color: Colors.white.withOpacity(0.1),
                        child: Row(
                          children: [
                            if (controller.getHomeAddress() == null)
                              Expanded(
                                child: _buildQuickActionButton(
                                  context,
                                  themeChange,
                                  'Home'.tr,
                                  Icons.home,
                                  () => _showAddAddressDialog(context, controller, 'home'),
                                ),
                              ),
                            if (controller.getHomeAddress() == null && controller.getWorkAddress() == null)
                              const SizedBox(width: 10),
                            if (controller.getWorkAddress() == null)
                              Expanded(
                                child: _buildQuickActionButton(
                                  context,
                                  themeChange,
                                  'Work'.tr,
                                  Icons.work,
                                  () => _showAddAddressDialog(context, controller, 'work'),
                                ),
                              ),
                          ],
                        ),
                      ),
                    // Addresses List
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.background,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(25),
                            topRight: Radius.circular(25),
                          ),
                        ),
                        child: controller.favoriteLocations.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.location_off,
                                      size: 64,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No saved addresses'.tr,
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey[600],
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tap + to add your first address'.tr,
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView(
                                padding: const EdgeInsets.all(16),
                                children: [
                                  // Home Address
                                  if (controller.getHomeAddress() != null)
                                    _buildAddressCard(
                                      context,
                                      themeChange,
                                      controller,
                                      controller.getHomeAddress()!,
                                      Icons.home,
                                      Colors.blue,
                                    ),
                                  // Work Address
                                  if (controller.getWorkAddress() != null)
                                    _buildAddressCard(
                                      context,
                                      themeChange,
                                      controller,
                                      controller.getWorkAddress()!,
                                      Icons.work,
                                      Colors.orange,
                                    ),
                                  // Other Addresses
                                  ...controller.getOtherAddresses().map(
                                        (address) => _buildAddressCard(
                                          context,
                                          themeChange,
                                          controller,
                                          address,
                                          Icons.location_on,
                                          Colors.grey,
                                        ),
                                      ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddAddressDialog(context, controller, 'other'),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    DarkThemeProvider themeChange,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: themeChange.getThem() ? AppColors.darkTextField : Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    SavedAddressesController controller,
    FavoriteLocationModel address,
    IconData icon,
    Color iconColor,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          address.name ?? '',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          address.address ?? '',
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert),
          itemBuilder: (context) => [
            PopupMenuItem(
              child: Row(
                children: [
                  const Icon(Icons.edit, size: 20),
                  const SizedBox(width: 8),
                  Text('Edit'.tr),
                ],
              ),
              onTap: () {
                Future.delayed(const Duration(milliseconds: 100), () {
                  _showEditAddressDialog(context, controller, address);
                });
              },
            ),
            PopupMenuItem(
              child: Row(
                children: [
                  const Icon(Icons.delete, size: 20, color: Colors.red),
                  const SizedBox(width: 8),
                  Text('Delete'.tr, style: const TextStyle(color: Colors.red)),
                ],
              ),
              onTap: () {
                Future.delayed(const Duration(milliseconds: 100), () {
                  _showDeleteConfirmation(context, controller, address);
                });
              },
            ),
          ],
        ),
        onTap: () {
          // Return address to previous screen
          Get.back(result: address);
        },
      ),
    );
  }

  void _showAddAddressDialog(
    BuildContext context,
    SavedAddressesController controller,
    String type,
  ) {
    controller.resetForm();
    controller.selectedType.value = type;
    _showAddressFormDialog(context, controller, null);
  }

  void _showEditAddressDialog(
    BuildContext context,
    SavedAddressesController controller,
    FavoriteLocationModel address,
  ) {
    controller.initEdit(address);
    _showAddressFormDialog(context, controller, address);
  }

  void _showAddressFormDialog(
    BuildContext context,
    SavedAddressesController controller,
    FavoriteLocationModel? address,
  ) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address == null ? 'Add Address'.tr : 'Edit Address'.tr,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 20),
                TextFieldThem.buildTextFiled(
                  context,
                  hintText: 'Name (e.g., Home, Work)'.tr,
                  controller: controller.nameController.value,
                ),
                const SizedBox(height: 16),
                TextFieldThem.buildTextFiled(
                  context,
                  hintText: 'Address'.tr,
                  controller: controller.addressController.value,
                  maxLine: 2,
                ),
                const SizedBox(height: 16),
                // Type Selection
                Text(
                  'Type'.tr,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildTypeChip(
                        context,
                        controller,
                        'home',
                        'Home'.tr,
                        Icons.home,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTypeChip(
                        context,
                        controller,
                        'work',
                        'Work'.tr,
                        Icons.work,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTypeChip(
                        context,
                        controller,
                        'other',
                        'Other'.tr,
                        Icons.location_on,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Location Picker Button
                ButtonThem.buildBorderButton(
                  context,
                  title: controller.selectedLocation.value == null
                      ? 'Select Location on Map'.tr
                      : 'Change Location'.tr,
                  iconVisibility: true,
                  iconAssetImage: 'assets/icons/ic_location.svg',
                  onPress: () async {
                    if (Constant.selectedMapType == 'osm') {
                      final result = await Get.to(() => const LocationPicker());
                      if (result != null) {
                        controller.addressController.value.text = result.displayName ?? '';
                        controller.selectedLocation.value = LatLng(result.lat, result.lon);
                      }
                    } else {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PlacePicker(
                            apiKey: Constant.mapAPIKey,
                            initialPosition: controller.selectedLocation.value ?? const LatLng(0, 0),
                            onPlacePicked: (result) {
                              Navigator.pop(context);
                              controller.addressController.value.text = result.formattedAddress ?? '';
                              controller.selectedLocation.value = LatLng(
                                result.geometry!.location.lat,
                                result.geometry!.location.lng,
                              );
                            },
                          ),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ButtonThem.buildBorderButton(
                        context,
                        title: 'Cancel'.tr,
                        onPress: () {
                          controller.resetForm();
                          Get.back();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ButtonThem.buildButton(
                        context,
                        title: address == null ? 'Save'.tr : 'Update'.tr,
                        onPress: () {
                          if (address == null) {
                            controller.createFavorite();
                          } else {
                            controller.updateFavorite(address.id!);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChip(
    BuildContext context,
    SavedAddressesController controller,
    String type,
    String label,
    IconData icon,
  ) {
    final isSelected = controller.selectedType.value == type;
    return InkWell(
      onTap: () => controller.selectedType.value = type,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : Colors.grey),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isSelected ? AppColors.primary : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    SavedAddressesController controller,
    FavoriteLocationModel address,
  ) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Address'.tr),
        content: Text('Are you sure you want to delete "${address.name}"?'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteFavorite(address.id!);
            },
            child: Text(
              'Delete'.tr,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

