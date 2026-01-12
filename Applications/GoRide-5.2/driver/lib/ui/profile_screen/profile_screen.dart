import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/profile_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/themes/text_field_them.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/ui/documents/documents_screen.dart';
import 'package:driver/ui/reviews/driver_reviews_screen.dart';
import 'package:driver/ui/settings/request_filters_screen.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<ProfileController>(
        init: ProfileController(),
        builder: (controller) {
          return Scaffold(
              backgroundColor: AppColors.primary,
              body: Column(
                children: [
                  SizedBox(
                    height: Responsive.width(45, context),
                    width: Responsive.width(100, context),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned(
                          bottom: 50,
                          child: Center(
                            child: controller.profileImage.isEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(60),
                                    child: CachedNetworkImage(
                                      imageUrl: Constant.userPlaceHolder,
                                      fit: BoxFit.fill,
                                      height: Responsive.width(30, context),
                                      width: Responsive.width(30, context),
                                      placeholder: (context, url) => Constant.loader(context),
                                      errorWidget: (context, url, error) => Image.network(Constant.userPlaceHolder),
                                    ),
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(60),
                                    child: Constant().hasValidUrl(controller.profileImage.value) == false
                                        ? Image.file(
                                            File(controller.profileImage.value),
                                            height: Responsive.width(30, context),
                                            width: Responsive.width(30, context),
                                            fit: BoxFit.fill,
                                          )
                                        : CachedNetworkImage(
                                            imageUrl: controller.profileImage.value.toString(),
                                            fit: BoxFit.fill,
                                            height: Responsive.width(30, context),
                                            width: Responsive.width(30, context),
                                            placeholder: (context, url) => Constant.loader(context),
                                            errorWidget: (context, url, error) => Image.network(Constant.userPlaceHolder),
                                          ),
                                  ),
                          ),
                        ),
                        Positioned(
                          bottom: 50,
                          right: Responsive.width(36, context),
                          child: InkWell(
                            onTap: () {
                              buildBottomSheet(context, controller);
                            },
                            child: ClipOval(
                              child: Container(
                                color: Colors.white,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SvgPicture.asset(
                                    'assets/icons/ic_edit_profile.svg',
                                    width: 22,
                                    height: 22,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: controller.isLoading.value
                        ? Constant.loader(context)
                        : Container(
                            decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.background,
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Padding(
                                padding: const EdgeInsets.only(top: 20),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        TextFieldThem.buildTextFiled(context, hintText: 'Full name'.tr, controller: controller.fullNameController.value),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        TextFormField(
                                            validator: (value) => value != null && value.isNotEmpty ? null : 'Required',
                                            keyboardType: TextInputType.number,
                                            textCapitalization: TextCapitalization.sentences,
                                            controller: controller.phoneNumberController.value,
                                            textAlign: TextAlign.start,
                                            enabled: false,
                                            decoration: InputDecoration(
                                                isDense: true,
                                                filled: true,
                                                fillColor: themeChange.getThem() ? AppColors.darkTextField : AppColors.textField,
                                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                                prefixIcon: CountryCodePicker(
                                                  onChanged: (value) {
                                                    controller.countryCode.value = value.dialCode.toString();
                                                  },
                                                  dialogBackgroundColor: themeChange.getThem() ? AppColors.darkBackground : AppColors.background,
                                                  initialSelection: controller.countryCode.value,
                                                  comparator: (a, b) => b.name!.compareTo(a.name.toString()),
                                                  flagDecoration: const BoxDecoration(
                                                    borderRadius: BorderRadius.all(Radius.circular(2)),
                                                  ),
                                                ),
                                                disabledBorder: OutlineInputBorder(
                                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                                ),
                                                focusedBorder: OutlineInputBorder(
                                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                                ),
                                                enabledBorder: OutlineInputBorder(
                                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                                ),
                                                errorBorder: OutlineInputBorder(
                                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                                ),
                                                border: OutlineInputBorder(
                                                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                                                  borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                                ),
                                                hintText: "Phone number".tr)),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        TextFormField(
                                          controller: controller.emailController.value,
                                          enabled: true,
                                          keyboardType: TextInputType.emailAddress,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            filled: true,
                                            fillColor: themeChange.getThem() ? AppColors.darkTextField : AppColors.textField,
                                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                            hintText: 'Email'.tr,
                                            disabledBorder: OutlineInputBorder(
                                              borderRadius: const BorderRadius.all(Radius.circular(4)),
                                              borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: const BorderRadius.all(Radius.circular(4)),
                                              borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: const BorderRadius.all(Radius.circular(4)),
                                              borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderRadius: const BorderRadius.all(Radius.circular(4)),
                                              borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius: const BorderRadius.all(Radius.circular(4)),
                                              borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        // Request Filters Button
                                        ButtonThem.buildBorderButton(
                                          context,
                                          title: "Request Filters".tr,
                                          onPress: () {
                                            Get.to(() => const RequestFiltersScreen());
                                          },
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        // Manage Documents Button
                                        ButtonThem.buildBorderButton(
                                          context,
                                          title: "Manage Documents".tr,
                                          onPress: () {
                                            Get.to(() => const DocumentsScreen());
                                          },
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        // My Reviews Button
                                        ButtonThem.buildBorderButton(
                                          context,
                                          title: "My Reviews".tr,
                                          onPress: () {
                                            Get.to(() => const DriverReviewsScreen());
                                          },
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        ButtonThem.buildButton(
                                          context,
                                          title: "Update Profile".tr,
                                          onPress: () async {
                                            if (controller.fullNameController.value.text.isEmpty) {
                                              ShowToastDialog.showToast("Please enter full name");
                                            } else {
                                              ShowToastDialog.showLoader("Please wait".tr);
                                              if (controller.profileImage.value.isNotEmpty &&Constant().hasValidUrl(controller.profileImage.value) == false) {
                                                controller.profileImage.value = await ApiRepository().uploadFile(File(controller.profileImage.value)) ?? controller.profileImage.value;
                                              }

                                              // Handle email: validate and only send if valid
                                              final emailText = controller.emailController.value.text.trim();
                                              
                                              // Basic email validation
                                              bool isValidEmail = emailText.isNotEmpty && 
                                                                  emailText != 'null' && 
                                                                  emailText.contains('@') &&
                                                                  emailText.contains('.') &&
                                                                  emailText.length > 5;
                                              
                                              // If email is invalid but not empty, show error
                                              if (emailText.isNotEmpty && emailText != 'null' && !isValidEmail) {
                                                ShowToastDialog.closeLoader();
                                                ShowToastDialog.showToast("Please enter a valid email address".tr);
                                                return;
                                              }

                                              // Create update payload - only include email if valid
                                              final updateData = <String, dynamic>{
                                                'full_name': controller.fullNameController.value.text,
                                                'profile_pic': controller.profileImage.value.isNotEmpty && 
                                                               Constant().hasValidUrl(controller.profileImage.value) == false
                                                                 ? controller.profileImage.value
                                                                 : (controller.driverModel.value.profilePic ?? ''),
                                              };
                                              
                                              // Only add email if it's valid
                                              if (isValidEmail) {
                                                updateData['email'] = emailText;
                                              }
                                              // If email is empty/null, don't send it (backend will keep existing value)

                                              await ApiRepository().updateDriver(controller.driverModel.value.id.toString(), updateData).then((value) {
                                                ShowToastDialog.closeLoader();
                                                controller.getData();
                                                ShowToastDialog.showToast("Profile update successfully".tr);
                                              });
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ));
        });
  }

  buildBottomSheet(BuildContext context, ProfileController controller) {
    return showModalBottomSheet(
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            return SizedBox(
              height: Responsive.height(22, context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 15),
                    child: Text(
                      "Please Select".tr,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            IconButton(
                                onPressed: () => controller.pickFile(source: ImageSource.camera),
                                icon: const Icon(
                                  Icons.camera_alt,
                                  size: 32,
                                )),
                            Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Text("Camera".tr),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            IconButton(
                                onPressed: () => controller.pickFile(source: ImageSource.gallery),
                                icon: const Icon(
                                  Icons.photo_library_sharp,
                                  size: 32,
                                )),
                            Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Text("Gallery".tr),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ],
              ),
            );
          });
        });
  }
}
