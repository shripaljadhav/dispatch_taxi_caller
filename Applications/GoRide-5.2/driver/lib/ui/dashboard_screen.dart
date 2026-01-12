import 'package:cached_network_image/cached_network_image.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/dash_board_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/controller/driver_profile_controller.dart';
import 'package:driver/controller/earnings_controller.dart';
import 'package:driver/model/api/driver_api_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DashBoardScreen extends StatelessWidget {
  const DashBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<DashBoardController>(
        init: DashBoardController(),
        builder: (controller) {
          return Scaffold(
            appBar: controller.selectedDrawerIndex.value == 7 ? null : AppBar(
              backgroundColor: AppColors.primary,
              title: controller.selectedDrawerIndex.value == 0
                  ? Obx(() {
                      // Get or create controller instance
                      final profileController = Get.put<DriverProfileController>(
                        DriverProfileController(),
                        permanent: false,
                      );
                      
                      if (profileController.isLoading.value && profileController.driverProfile.value == null) {
                        return Constant.loader(context);
                      }

                      final driverModel = profileController.driverProfile.value;
                      if (driverModel == null) {
                        return Text('Something went wrong'.tr);
                      }
                      
                      // Show driver name and today's earnings in header
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            driverModel.fullName?.isNotEmpty == true 
                                ? driverModel.fullName! 
                                : 'Driver'.tr,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Obx(() {
                            final earningsController = Get.put<EarningsController>(
                              EarningsController(),
                              permanent: false,
                            );
                            // Load day earnings if not already loaded
                            if (earningsController.selectedPeriod.value != 'day' && 
                                !earningsController.isLoading.value) {
                              Future.microtask(() {
                                if (earningsController.selectedPeriod.value != 'day' && 
                                    !earningsController.isLoading.value) {
                                  earningsController.loadEarnings(period: 'day');
                                }
                              });
                            }
                            
                            final todayEarnings = earningsController.selectedPeriod.value == 'day'
                                ? earningsController.earningsData.value?.summary
                                : null;
                            
                            return Text(
                              "Today: ${todayEarnings != null ? Constant.amountShow(amount: todayEarnings.netEarnings.toString()) : Constant.amountShow(amount: '0')}",
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            );
                          }),
                        ],
                      );
                    })
                  : (controller.selectedDrawerIndex.value < controller.drawerItems.length)
                      ? Text(
                          controller
                              .drawerItems[controller.selectedDrawerIndex.value]
                              .title
                              .tr,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Dashboard'.tr,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                          ),
                        ),
              centerTitle: true,
              leading: Builder(builder: (context) {
                return InkWell(
                  onTap: () {
                    Scaffold.of(context).openDrawer();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(
                        left: 10, right: 20, top: 20, bottom: 20),
                    child: SvgPicture.asset('assets/icons/ic_humber.svg'),
                  ),
                );
              }),
            ),
            drawer: buildAppDrawer(context, controller),
            body: WillPopScope(
                onWillPop: controller.onWillPop,
                child: controller
                    .getDrawerItemWidget(controller.selectedDrawerIndex.value)),
          );
        });
  }

  Future<void> _showAlertDialog(BuildContext context, String type) async {
    final controllerDashBoard = Get.put(DashBoardController());

    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          // <-- SEE HERE
          title: Text('Information'.tr),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                    'To start earning with United Cab you need to fill in your personal information'
                        .tr),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('No'.tr),
              onPressed: () {
                Get.back();
              },
            ),
            TextButton(
              child: Text('Yes'.tr),
              onPressed: () {
                Get.back(); // Close the dialog first
                if (type == "document") {
                  if (Constant.isVerifyDocument == true) {
                    // Navigate to Online Registration (index 11)
                    controllerDashBoard.onSelectItem(11);
                  } else {
                    // Navigate to Vehicle Information (index 11)
                    controllerDashBoard.onSelectItem(11);
                  }
                } else {
                  if (Constant.isVerifyDocument == true) {
                    // Navigate to Vehicle Information (index 12)
                    controllerDashBoard.onSelectItem(12);
                  } else {
                    // Navigate to Vehicle Information (index 11)
                    controllerDashBoard.onSelectItem(11);
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  buildAppDrawer(BuildContext context, DashBoardController controller) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    // Use controller's drawerItems to ensure consistency
    var drawerOptions = <Widget>[];
    for (var i = 0; i < controller.drawerItems.length; i++) {
      var d = controller.drawerItems[i];
      drawerOptions.add(InkWell(
        onTap: () {
          controller.onSelectItem(i);
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
                color: i == controller.selectedDrawerIndex.value
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                borderRadius: const BorderRadius.all(Radius.circular(10))),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SvgPicture.asset(
                  d.icon,
                  width: 20,
                  color: i == controller.selectedDrawerIndex.value
                      ? themeChange.getThem()
                          ? Colors.black
                          : Colors.white
                      : themeChange.getThem()
                          ? Colors.white
                          : AppColors.drawerIcon,
                ),
                const SizedBox(
                  width: 20,
                ),
                Text(
                  d.title,
                  style: GoogleFonts.poppins(
                      color: i == controller.selectedDrawerIndex.value
                          ? themeChange.getThem()
                              ? Colors.black
                              : Colors.white
                          : themeChange.getThem()
                              ? Colors.white
                              : Colors.black,
                      fontWeight: FontWeight.w500),
                )
              ],
            ),
          ),
        ),
      ));
    }
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            child: FutureBuilder<DriverUserModel?>(
                future: _getDriverProfileForDrawer(),
                builder: (context, snapshot) {
                  switch (snapshot.connectionState) {
                    case ConnectionState.waiting:
                      return Constant.loader(context);
                    case ConnectionState.done:
                      if (snapshot.hasError) {
                        return Text(snapshot.error.toString());
                      } else {
                        DriverUserModel driverModel = snapshot.data!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(60),
                              child: _buildProfileImage(context, driverModel.profilePic),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(driverModel.fullName.toString(),
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500)),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                driverModel.email.toString(),
                                style: GoogleFonts.poppins(),
                              ),
                            )
                          ],
                        );
                      }
                    default:
                      return Text('Error'.tr);
                  }
                }),
          ),
          Column(children: drawerOptions),
        ],
      ),
    );
  }

  /// Get driver profile using API only (no Firebase)
  Future<DriverUserModel?> _getDriverProfileForDrawer() async {
    try {
      final apiService = ApiService.instance;
      final driverId = await apiService.getUserId();
      if (driverId == null || driverId.isEmpty) {
        return null;
      }

      final response = await apiService.get<DriverUserModel?>(
        '/drivers/$driverId',
        requireAuth: true,
        parser: (data) {
          try {
            final apiModel = DriverApiModel.fromJson(data as Map<String, dynamic>);
            return apiModel.toDriverUserModel();
          } catch (e) {
            return null;
          }
        },
      );

      if (response.success && response.data != null) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Build profile image widget with null handling
  Widget _buildProfileImage(BuildContext context, String? imageUrl) {
    final url = imageUrl?.toString().trim();
    if (url == null || url.isEmpty || url == 'null') {
      return Image.network(
        Constant.userPlaceHolder,
        height: Responsive.width(20, context),
        width: Responsive.width(20, context),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: Responsive.width(20, context),
          width: Responsive.width(20, context),
          color: Colors.grey[300],
          child: const Icon(Icons.person, color: Colors.grey),
        ),
      );
    }

    return CachedNetworkImage(
      height: Responsive.width(20, context),
      width: Responsive.width(20, context),
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => Constant.loader(context),
      errorWidget: (context, url, error) => Image.network(
        Constant.userPlaceHolder,
        height: Responsive.width(20, context),
        width: Responsive.width(20, context),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: Responsive.width(20, context),
          width: Responsive.width(20, context),
          color: Colors.grey[300],
          child: const Icon(Icons.person, color: Colors.grey),
        ),
      ),
    );
  }
}
