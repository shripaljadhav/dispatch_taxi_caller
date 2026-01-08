import 'package:country_code_picker/country_code_picker.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/emergency_contacts/emergency_contacts_controller.dart';
import 'package:customer/model/emergency_contact_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<EmergencyContactsController>(
      init: EmergencyContactsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            title: Text(
              'Emergency Contacts'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => _showAddEditDialog(context, controller),
              ),
            ],
          ),
          body: controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.background,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: controller.contacts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.emergency, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No emergency contacts'.tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Add a contact to get started'.tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: controller.contacts.length,
                          itemBuilder: (context, index) {
                            final contact = controller.contacts[index];
                            return _buildContactCard(context, controller, contact);
                          },
                        ),
                ),
        );
      },
    );
  }

  Widget _buildContactCard(
    BuildContext context,
    EmergencyContactsController controller,
    EmergencyContactModel contact,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: contact.isPrimary == true
              ? AppColors.primary.withOpacity(0.1)
              : Colors.grey[200],
          child: Icon(
            Icons.person,
            color: contact.isPrimary == true ? AppColors.primary : Colors.grey[600],
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                contact.name ?? '',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            if (contact.isPrimary == true)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Primary'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              contact.fullPhoneNumber,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            if (contact.relationship != null && contact.relationship!.isNotEmpty)
              Text(
                contact.relationship!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: Text('Edit'.tr),
              onTap: () {
                Future.delayed(const Duration(milliseconds: 100), () {
                  controller.setEditData(contact);
                  _showAddEditDialog(context, controller);
                });
              },
            ),
            PopupMenuItem(
              child: Text('Delete'.tr, style: const TextStyle(color: Colors.red)),
              onTap: () {
                Future.delayed(const Duration(milliseconds: 100), () {
                  _showDeleteDialog(context, controller, contact);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, EmergencyContactsController controller) {
    Get.dialog(
      Dialog(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (controller.editingId.value == null) ? 'Add Emergency Contact'.tr : 'Edit Emergency Contact'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Builder(
                  builder: (context) {
                    final nameController = TextEditingController(text: controller.name.value);
                    nameController.addListener(() => controller.name.value = nameController.text);
                    return TextFieldThem.buildTextFiled(
                      context,
                      hintText: 'Name'.tr,
                      controller: nameController,
                    );
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CountryCodePicker(
                      onChanged: (code) {
                        controller.countryCode.value = code.dialCode ?? '+1';
                      },
                      initialSelection: controller.countryCode.value.replaceFirst('+', ''),
                      favorite: const ['+1', 'US'],
                      showCountryOnly: false,
                      showOnlyCountryWhenClosed: false,
                      alignLeft: false,
                    ),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final phoneController = TextEditingController(text: controller.phoneNumber.value);
                          phoneController.addListener(() => controller.phoneNumber.value = phoneController.text);
                          return TextFieldThem.buildTextFiled(
                            context,
                            hintText: 'Phone Number'.tr,
                            keyBoardType: TextInputType.phone,
                            controller: phoneController,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (context) {
                    final relationshipController = TextEditingController(text: controller.relationship.value);
                    relationshipController.addListener(() => controller.relationship.value = relationshipController.text);
                    return TextFieldThem.buildTextFiled(
                      context,
                      hintText: 'Relationship (Optional)'.tr,
                      controller: relationshipController,
                    );
                  },
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  title: Text('Set as Primary Contact'.tr),
                  value: controller.isPrimary.value,
                  onChanged: (value) => controller.togglePrimary(),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ButtonThem.buildBorderButton(
                        context,
                        title: 'Cancel'.tr,
                        onPress: () {
                          controller.clearFields();
                          Get.back();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ButtonThem.buildButton(
                        context,
                        title: 'Save'.tr,
                        onPress: () async {
                          final success = await controller.saveContact();
                          if (success) {
                            Get.back();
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

  void _showDeleteDialog(
    BuildContext context,
    EmergencyContactsController controller,
    EmergencyContactModel contact,
  ) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Contact'.tr),
        content: Text('Are you sure you want to delete ${contact.name}?'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await controller.deleteContact(contact.id!);
            },
            child: Text('Delete'.tr, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

