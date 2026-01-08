import 'package:cached_network_image/cached_network_image.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/controller/dash_board_controller.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DashBoardScreen extends StatelessWidget {
  DashBoardScreen({super.key});
  
  final ApiRepository _api = ApiRepository();

  @override
  Widget build(BuildContext context) {
    return GetX<DashBoardController>(
        init: DashBoardController(),
        builder: (controller) {
          return Scaffold(
            // Hide AppBar for home screen (index 0) and order screen (index 2) - they have their own headers
            appBar: (controller.selectedDrawerIndex.value == 0 || controller.selectedDrawerIndex.value == 2)
                ? null
                : AppBar(
                    backgroundColor: AppColors.primary,
                    title: controller.selectedDrawerIndex.value != 8
                        ? Text(
                            controller.drawerItems[controller.selectedDrawerIndex.value].title,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          )
                        : const Text(""),
                    leading: Builder(builder: (context) {
                      return InkWell(
                        onTap: () {
                          Scaffold.of(context).openDrawer();
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10, right: 20, top: 20, bottom: 20),
                          child: SvgPicture.asset('assets/icons/ic_humber.svg'),
                        ),
                      );
                    }),
                    actions: [
                      FutureBuilder<String?>(
                          future: ApiService.instance.getUserId(),
                          builder: (context, userIdSnapshot) {
                            if (!userIdSnapshot.hasData || userIdSnapshot.data == null) {
                              return const SizedBox.shrink();
                            }
                            return FutureBuilder<UserModel?>(
                              future: ApiRepository().getCurrentUser(),
                          builder: (context, snapshot) {
                            switch (snapshot.connectionState) {
                              case ConnectionState.waiting:
                                return Constant.loader();
                              case ConnectionState.done:
                                if (snapshot.hasError) {
                                  return const SizedBox.shrink();
                                } else if (snapshot.data == null) {
                                  return const SizedBox.shrink();
                                } else {
                                  UserModel driverModel = snapshot.data!;
                                  return InkWell(
                                    onTap: () {
                                      controller.selectedDrawerIndex(8);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          height: 40,
                                          width: 36,
                                          imageUrl: driverModel.profilePic?.toString() ?? Constant.userPlaceHolder,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Constant.loader(),
                                          errorWidget: (context, url, error) => Image.network(
                                            Constant.userPlaceHolder,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              default:
                                return Text('Error'.tr);
                            }
                          });
                            },
                          )
                    ],
                  ),
            drawer: buildAppDrawer(context, controller),
            body: WillPopScope(onWillPop: controller.onWillPop, child: controller.getDrawerItemWidget(controller.selectedDrawerIndex.value)),
          );
        });
  }

  buildAppDrawer(BuildContext context, DashBoardController controller) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    RxList<DrawerItem> drawerItems = [
      DrawerItem('City'.tr, "assets/icons/ic_city.svg"),
      DrawerItem('OutStation'.tr, "assets/icons/ic_intercity.svg"),
      DrawerItem('Rides'.tr, "assets/icons/ic_order.svg"),
      DrawerItem('OutStation Rides'.tr, "assets/icons/ic_order.svg"),
      DrawerItem('My Wallet'.tr, "assets/icons/ic_wallet.svg"),
      DrawerItem('Analytics'.tr, "assets/icons/ic_settings.svg"),
      DrawerItem('Notifications'.tr, "assets/icons/ic_inbox.svg"),
      DrawerItem('Settings'.tr, "assets/icons/ic_settings.svg"),
      DrawerItem('Referral a friends'.tr, "assets/icons/ic_referral.svg"),
      DrawerItem('Inbox'.tr, "assets/icons/ic_inbox.svg"),
      DrawerItem('Profile'.tr, "assets/icons/ic_profile.svg"),
      DrawerItem('Contact us'.tr, "assets/icons/ic_contact_us.svg"),
      DrawerItem('FAQs'.tr, "assets/icons/ic_faq.svg"),
      DrawerItem('Log out'.tr, "assets/icons/ic_logout.svg"),
    ].obs;
    var drawerOptions = <Widget>[];
    for (var i = 0; i < drawerItems.length; i++) {
      var d = drawerItems[i];
      drawerOptions.add(InkWell(
        onTap: () {
          controller.onSelectItem(i);
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
                color: i == controller.selectedDrawerIndex.value ? Theme.of(context).colorScheme.primary : Colors.transparent,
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
      backgroundColor: Theme.of(context).colorScheme.background,
      child: ListView(
        children: [
          DrawerHeader(
            child: FutureBuilder<String?>(
                future: ApiService.instance.getUserId(),
                builder: (context, userIdSnapshot) {
                  if (!userIdSnapshot.hasData || userIdSnapshot.data == null) {
                    return Constant.loader();
                  }
                  return FutureBuilder<UserModel?>(
                    future: _api.getCurrentUser(),
                    builder: (context, snapshot) {
                  switch (snapshot.connectionState) {
                    case ConnectionState.waiting:
                      return Constant.loader();
                    case ConnectionState.done:
                      if (snapshot.hasError || snapshot.data == null) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(60),
                              child: Image.network(
                                Constant.userPlaceHolder,
                                height: Responsive.width(20, context),
                                width: Responsive.width(20, context),
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text('User'.tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                'Loading...'.tr,
                                style: GoogleFonts.poppins(),
                              ),
                            )
                          ],
                        );
                      } else {
                        UserModel driverModel = snapshot.data!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(60),
                              child: CachedNetworkImage(
                                height: Responsive.width(20, context),
                                width: Responsive.width(20, context),
                                imageUrl: driverModel.profilePic?.toString() ?? Constant.userPlaceHolder,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Constant.loader(),
                                errorWidget: (context, url, error) => Image.network(Constant.userPlaceHolder),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                driverModel.fullName?.toString() ?? 'User'.tr,
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                driverModel.email?.toString() ?? '',
                                style: GoogleFonts.poppins(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          ],
                        );
                      }
                    default:
                      return Text('Error'.tr);
                  }
                    },
                  );
                },
              ),
          ),
          Column(children: drawerOptions),
        ],
      ),
    );
  }
}
