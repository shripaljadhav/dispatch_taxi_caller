import 'dart:io';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/documents_controller.dart';
import 'package:driver/model/api/driver_document_api_model.dart';
import 'package:driver/model/document_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/themes/text_field_them.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<DocumentsController>(
      init: DocumentsController(),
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
              'My Documents'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => _showUploadDialog(context, controller),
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
                  child: controller.documents.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.description, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No documents uploaded'.tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Upload your documents to get started'.tr,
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
                          itemCount: controller.documents.length,
                          itemBuilder: (context, index) {
                            final document = controller.documents[index];
                            return _buildDocumentCard(context, controller, document);
                          },
                        ),
                ),
        );
      },
    );
  }

  Widget _buildDocumentCard(
    BuildContext context,
    DocumentsController controller,
    DriverDocumentApiModel document,
  ) {
    final statusColor = _getStatusColor(document.status);
    final isExpiring = document.daysUntilExpiry != null && 
                      document.daysUntilExpiry! > 0 && 
                      document.daysUntilExpiry! <= 30;
    final isExpired = document.isExpired == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showDocumentDetails(context, document),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          document.documentName ?? document.documentTitle ?? 'Document',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (document.documentNumber != null && document.documentNumber!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              document.documentNumber!,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusLabel(document.status),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              if (document.expireAt != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      isExpired ? Icons.error : isExpiring ? Icons.warning : Icons.calendar_today,
                      size: 16,
                      color: isExpired ? Colors.red : isExpiring ? Colors.orange : Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isExpired
                          ? 'Expired on ${_formatDate(document.expireAt!)}'.tr
                          : isExpiring
                              ? 'Expires in ${document.daysUntilExpiry} days'.tr
                              : 'Expires on ${_formatDate(document.expireAt!)}'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isExpired ? Colors.red : isExpiring ? Colors.orange : Colors.grey[600],
                        fontWeight: isExpired || isExpiring ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ],
              if (document.verified == false && document.status != 'rejected') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.orange[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Document is under verification'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.orange[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'verified':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  String _getStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'verified':
        return 'Verified'.tr;
      case 'rejected':
        return 'Rejected'.tr;
      case 'pending':
      default:
        return 'Pending'.tr;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  void _showDocumentDetails(BuildContext context, DriverDocumentApiModel document) {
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
                  document.documentName ?? 'Document Details'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                if (document.documentNumber != null)
                  _buildDetailRow('Document Number'.tr, document.documentNumber!),
                if (document.status != null)
                  _buildDetailRow('Status'.tr, _getStatusLabel(document.status)),
                if (document.expireAt != null)
                  _buildDetailRow('Expiry Date'.tr, _formatDate(document.expireAt!)),
                if (document.frontImage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Front Image'.tr,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Image.network(
                    document.frontImage!,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ],
                if (document.backImage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Back Image'.tr,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Image.network(
                    document.backImage!,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ],
                const SizedBox(height: 20),
                ButtonThem.buildButton(
                  context,
                  title: 'Close'.tr,
                  onPress: () => Get.back(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog(BuildContext context, DocumentsController controller) {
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
                  'Upload Document'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Document Type Selection
                DropdownButtonFormField<DocumentModel>(
                  decoration: InputDecoration(
                    labelText: 'Document Type'.tr,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  value: controller.selectedDocument.value,
                  items: controller.documentTemplates
                      .where((doc) => doc.enable == true)
                      .map((doc) {
                    final title = doc.title?.isNotEmpty == true
                        ? (doc.title!.first.title ?? 'Document')
                        : 'Document';
                    return DropdownMenuItem(
                      value: doc,
                      child: Text(title ?? 'Document'),
                    );
                  }).toList(),
                  onChanged: (value) => controller.selectedDocument.value = value,
                ),
                
                const SizedBox(height: 16),
                
                // Document Number
                Builder(
                  builder: (context) {
                    final docNumberController = TextEditingController(text: controller.documentNumber.value);
                    docNumberController.addListener(() => controller.documentNumber.value = docNumberController.text);
                    return TextFieldThem.buildTextFiled(
                      context,
                      hintText: 'Document Number'.tr,
                      controller: docNumberController,
                    );
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Front Image
                _buildImagePicker(
                  context,
                  controller,
                  label: 'Front Image'.tr,
                  isFront: true,
                ),
                
                if (controller.selectedDocument.value?.backSide == true) ...[
                  const SizedBox(height: 16),
                  _buildImagePicker(
                    context,
                    controller,
                    label: 'Back Image'.tr,
                    isFront: false,
                  ),
                ],
                
                if (controller.selectedDocument.value?.expireAt == true) ...[
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 3650)),
                      );
                      if (date != null) {
                        controller.expireAt.value = DateFormat('yyyy-MM-dd').format(date);
                      }
                    },
                    child: Builder(
                      builder: (context) {
                        final expireController = TextEditingController(text: controller.expireAt.value);
                        expireController.addListener(() => controller.expireAt.value = expireController.text);
                        return TextFieldThem.buildTextFiled(
                          context,
                          hintText: 'Expiry Date'.tr,
                          controller: expireController,
                        );
                      },
                    ),
                  ),
                ],
                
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
                        title: 'Upload'.tr,
                        onPress: () async {
                          final success = await controller.uploadDocument();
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

  Widget _buildImagePicker(
    BuildContext context,
    DocumentsController controller, {
    required String label,
    required bool isFront,
  }) {
    final imagePath = isFront ? controller.frontImagePath.value : controller.backImagePath.value;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showImageSourceDialog(context, controller, isFront: isFront),
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: imagePath.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to add image'.tr,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  )
                : Image.file(
                    File(imagePath),
                    fit: BoxFit.cover,
                  ),
          ),
        ),
      ],
    );
  }

  void _showImageSourceDialog(
    BuildContext context,
    DocumentsController controller, {
    required bool isFront,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text('Choose from Gallery'.tr),
              onTap: () {
                Get.back();
                controller.pickImage(ImageSource.gallery, isFront: isFront);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text('Take Photo'.tr),
              onTap: () {
                Get.back();
                controller.pickImage(ImageSource.camera, isFront: isFront);
              },
            ),
          ],
        ),
      ),
    );
  }
}

