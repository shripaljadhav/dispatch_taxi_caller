import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
// import removed - not needed
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/rating_controller.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/widget/my_separator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<RatingController>(
        init: RatingController(),
        builder: (controller) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              title: Text("Review".tr),
              leading: InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: const Icon(
                    Icons.arrow_back,
                  )),
            ),
            backgroundColor: themeChange.getThem() ? AppColors.darkBackground : AppColors.primary,
            body: controller.isLoading.value == true
                ? Constant.loader()
                : Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20, top: 42, bottom: 20),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Column(
                                children: [
                                  const SizedBox(
                                    height: 80,
                                  ),
                                  Text(
                                    '${controller.driverModel.value.fullName}',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(letterSpacing: 0.8, fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        size: 22,
                                        color: AppColors.ratingColour,
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                          Constant.calculateReview(
                                              reviewCount: controller.driverModel.value.reviewsCount.toString(), reviewSum: controller.driverModel.value.reviewsSum.toString()),
                                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  if (controller.driverModel.value.vehicleInformation != null)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Text("${controller.driverModel.value.vehicleInformation?.vehicleNumber ?? ''}", style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Text(Constant.localizationName(controller.driverModel.value.vehicleInformation?.vehicleType),
                                            style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Text("${controller.driverModel.value.vehicleInformation?.vehicleColor ?? ''}", style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  const MySeparator(color: Colors.grey),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20),
                                    child: Text(
                                      'Rate for'.tr,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(letterSpacing: 0.8),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      "${controller.driverModel.value.fullName}",
                                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, letterSpacing: 2),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: RatingBar.builder(
                                      initialRating: controller.rating.value,
                                      minRating: 1,
                                      direction: Axis.horizontal,
                                      allowHalfRating: true,
                                      itemCount: 5,
                                      itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                                      itemBuilder: (context, _) => const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                      ),
                                      onRatingUpdate: (rating) {
                                        controller.rating(rating);
                                      },
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 30),
                                    child: TextFieldThem.buildTextFiled(context, hintText: 'Comment..'.tr, controller: controller.commentController.value, maxLine: 5),
                                  ),
                                  const SizedBox(height: 20),
                                  // Quick Rating Tags
                                  Text(
                                    'Quick Tags (Optional)'.tr,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: controller.availableTags.map((tag) {
                                      final isSelected = controller.selectedTags.contains(tag);
                                      return InkWell(
                                        onTap: () {
                                          if (isSelected) {
                                            controller.selectedTags.remove(tag);
                                          } else {
                                            controller.selectedTags.add(tag);
                                          }
                                          controller.update();
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: isSelected ? AppColors.primary : Colors.grey[200],
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: isSelected ? AppColors.primary : Colors.grey[300]!,
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (isSelected)
                                                const Icon(Icons.check, color: Colors.white, size: 16)
                                              else
                                                const Icon(Icons.add, color: Colors.grey, size: 16),
                                              const SizedBox(width: 4),
                                              Text(
                                                tag,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: isSelected ? Colors.white : Colors.black87,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 20),
                                  // Photo Upload Section
                                  Text(
                                    'Add Photos (Optional)'.tr,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Obx(() => Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      // Add Photo Button
                                      InkWell(
                                        onTap: () => controller.showImageSourceDialog(),
                                        child: Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.grey[300]!),
                                          ),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.add_photo_alternate, color: Colors.grey[600], size: 24),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Add'.tr,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 10,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Display uploaded photos
                                      ...controller.reviewPhotos.asMap().entries.map((entry) {
                                        final index = entry.key;
                                        final photo = entry.value;
                                        return Stack(
                                          children: [
                                            Container(
                                              width: 80,
                                              height: 80,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(8),
                                                image: DecorationImage(
                                                  image: FileImage(photo),
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: -4,
                                              right: -4,
                                              child: InkWell(
                                                onTap: () => controller.removePhoto(index),
                                                child: Container(
                                                  padding: const EdgeInsets.all(4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.red,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(Icons.close, color: Colors.white, size: 16),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      }),
                                    ],
                                  )),
                                  const SizedBox(height: 20),
                                  const MySeparator(color: Colors.grey),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20),
                                    child: Text(
                                      'Tip Driver (Optional)'.tr,
                                      style: GoogleFonts.poppins(letterSpacing: 0.8, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _buildTipButton(context, controller, '5%', '5%'),
                                        _buildTipButton(context, controller, '10%', '10%'),
                                        _buildTipButton(context, controller, '15%', '15%'),
                                        _buildTipButton(context, controller, 'custom', 'Custom'),
                                      ],
                                    ),
                                  ),
                                  if (controller.selectedTipType.value == 'custom')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: TextFieldThem.buildTextFiled(
                                        context,
                                        hintText: 'Enter custom tip amount',
                                        controller: controller.customTipController.value,
                                        keyBoardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                                        ],
                                      ),
                                    ),
                                  if (controller.tipAmount.value > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Text(
                                        'Tip Amount: ${Constant.amountShow(amount: controller.tipAmount.value.toStringAsFixed(2))}',
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  ButtonThem.buildButton(
                                    context,
                                    title: "Submit".tr,
                                    onPress: () async {
                                      if (controller.rating.value > 0 && controller.commentController.value.text.isNotEmpty) {
                                        ShowToastDialog.showLoader("Please wait".tr);

                                        final driverId = controller.type.value == "orderModel"
                                            ? controller.orderModel.value.driverId.toString()
                                            : controller.intercityOrderModel.value.driverId.toString();
                                        final driver = await ApiRepository().getDriver(driverId);
                                        if (driver != null) {
                                          DriverUserModel driverUserModel = driver;

                                          if (controller.reviewModel.value.id != null) {
                                            driverUserModel.reviewsSum =
                                                (double.parse(driverUserModel.reviewsSum.toString()) - double.parse(controller.reviewModel.value.rating.toString())).toString();
                                            driverUserModel.reviewsCount = (double.parse(driverUserModel.reviewsCount.toString()) - 1).toString();
                                          }
                                          driverUserModel.reviewsSum =
                                              (double.parse(driverUserModel.reviewsSum.toString()) + double.parse(controller.rating.value.toString())).toString();
                                          driverUserModel.reviewsCount = (double.parse(driverUserModel.reviewsCount.toString()) + 1).toString();
                                          await ApiRepository().updateDriver(driverId, driverUserModel.toJson());
                                        }

                                        controller.reviewModel.value.id =
                                            controller.type.value == "orderModel" ? controller.orderModel.value.id : controller.intercityOrderModel.value.id;
                                        controller.reviewModel.value.comment = controller.commentController.value.text;
                                        controller.reviewModel.value.rating = controller.rating.value.toString();
                                        controller.reviewModel.value.customerId = await ApiService.instance.getUserId() ?? '';
                                        controller.reviewModel.value.driverId =
                                            controller.type.value == "orderModel" ? controller.orderModel.value.driverId : controller.intercityOrderModel.value.driverId;
                                        controller.reviewModel.value.date = DateTime.now();
                                        controller.reviewModel.value.type = controller.type.value == "orderModel" ? "city" : "intercity";
                                        controller.reviewModel.value.tags = controller.selectedTags.isNotEmpty ? controller.selectedTags.toList() : null;

                                        // Upload photos if any
                                        if (controller.reviewPhotos.isNotEmpty) {
                                          final photoUrls = await controller.uploadPhotos();
                                          controller.reviewModel.value.photos = photoUrls;
                                        }
                                        
                                        // Submit review via API
                                        final orderId = controller.type.value == "orderModel"
                                            ? controller.orderModel.value.id
                                            : controller.intercityOrderModel.value.id;
                                        
                                        final success = await ApiRepository().submitReview(
                                          orderId: orderId.toString(),
                                          driverId: int.parse(driverId),
                                          rating: controller.rating.value,
                                          comment: controller.commentController.value.text,
                                        );
                                        if (success) {
                                          // Add tip if selected
                                          if (controller.tipAmount.value > 0) {
                                            await controller.addTip(orderId.toString());
                                          }
                                          ShowToastDialog.closeLoader();
                                          ShowToastDialog.showToast("Review submit successfully".tr);
                                          Get.back();
                                        } else {
                                          ShowToastDialog.closeLoader();
                                          ShowToastDialog.showToast("Failed to submit review".tr);
                                        }
                                      } else {
                                        ShowToastDialog.showToast("Please give rate in star and add feedback comment.".tr);
                                      }
                                    },
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.topCenter,
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(60),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.10),
                                    blurRadius: 5,
                                    offset: const Offset(0, 4), // changes position of shadow
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(60),
                                child: CachedNetworkImage(
                                  imageUrl: controller.driverModel.value.profilePic.toString(),
                                  height: 110,
                                  width: 110,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Constant.loader(),
                                  errorWidget: (context, url, error) => Image.network(Constant.userPlaceHolder),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          );
        });
  }

  Widget _buildTipButton(BuildContext context, RatingController controller, String type, String label) {
    final isSelected = controller.selectedTipType.value == type;
    return InkWell(
      onTap: () {
        if (type == 'custom') {
          controller.setTip('custom', null);
        } else {
          controller.setTip(type, null);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
