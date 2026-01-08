import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/controller/home_controller.dart';
import 'package:customer/model/airport_model.dart';
import 'package:customer/model/contact_model.dart';
import 'package:customer/model/favorite_location_model.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/scheduled_ride_model.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/ui/booking/booking_flow_screen.dart';
import 'package:customer/ui/saved_addresses/saved_addresses_screen.dart';
import 'package:customer/ui/scheduled_rides/scheduled_rides_screen.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/widget/place_picker_osm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dash/flutter_dash.dart';
import 'package:flutter_google_maps_webservices/places.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return SafeArea(
      child: GetX<HomeController>(
          init: HomeController(),
          builder: (controller) {
            // Ensure location is fetched when screen becomes visible
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (controller.currentLocation.value.isEmpty) {
                controller.getLocation();
              }
            });
            return Scaffold(
              backgroundColor: AppColors.primary,
              body: controller.isLoading.value
                  ? Constant.loader()
                  : Column(
                      children: [
                        // Top Header - Redesigned to match image
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          color: AppColors.primary, // Ensure background color
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Hamburger Menu + Profile Picture + Greeting (matching reference)
                                  Expanded(
                                    child: Row(
                                      children: [
                                        // Hamburger Menu Icon - Make it properly clickable
                                        Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: () {
                                              debugPrint(
                                                  '🍔 [HomeScreen] Hamburger menu tapped');
                                              try {
                                                // Try multiple methods to find and open the drawer
                                                // Method 1: Find Scaffold in ancestor tree
                                                final scaffoldState = context
                                                    .findAncestorStateOfType<
                                                        ScaffoldState>();
                                                if (scaffoldState != null) {
                                                  scaffoldState.openDrawer();
                                                  debugPrint(
                                                      '✅ [HomeScreen] Drawer opened via ScaffoldState');
                                                  return;
                                                }

                                                // Method 2: Try to find via BuildContext
                                                final rootContext = context
                                                    .findRootAncestorStateOfType<
                                                        ScaffoldState>();
                                                if (rootContext != null) {
                                                  rootContext.openDrawer();
                                                  debugPrint(
                                                      '✅ [HomeScreen] Drawer opened via root ScaffoldState');
                                                  return;
                                                }

                                                // Method 3: Use Navigator to find Scaffold
                                                final navigator =
                                                    Navigator.of(context);
                                                final scaffoldContext = navigator
                                                    .context
                                                    .findAncestorStateOfType<
                                                        ScaffoldState>();
                                                if (scaffoldContext != null) {
                                                  scaffoldContext.openDrawer();
                                                  debugPrint(
                                                      '✅ [HomeScreen] Drawer opened via Navigator context');
                                                  return;
                                                }

                                                debugPrint(
                                                    '⚠️ [HomeScreen] Could not find Scaffold, drawer may not be accessible from this context');
                                              } catch (e, stackTrace) {
                                                debugPrint(
                                                    '❌ [HomeScreen] Error opening drawer: $e');
                                                debugPrint(
                                                    '❌ [HomeScreen] Stack trace: $stackTrace');
                                              }
                                            },
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              child: Icon(
                                                Icons.menu,
                                                color: Colors.white,
                                                size: 24,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        // Profile Picture - Make it clickable to navigate to profile
                                        Obx(
                                          () => Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              onTap: () {
                                                controller.dashboardController
                                                    .selectedDrawerIndex(
                                                        10); // Navigate to profile (index 10)
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                              child: ClipOval(
                                                child: CachedNetworkImage(
                                                  imageUrl: controller.userModel
                                                          .value.profilePic
                                                          ?.toString() ??
                                                      Constant.userPlaceHolder,
                                                  width: 50,
                                                  height: 50,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      Container(
                                                    width: 50,
                                                    height: 50,
                                                    color: Colors.white
                                                        .withOpacity(0.3),
                                                    child: const Icon(
                                                        Icons.person,
                                                        color: Colors.white),
                                                  ),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          Container(
                                                    width: 50,
                                                    height: 50,
                                                    color: Colors.white
                                                        .withOpacity(0.3),
                                                    child: const Icon(
                                                        Icons.person,
                                                        color: Colors.white),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // Greeting Text
                                        Flexible(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Obx(
                                                () => Text(
                                                  "Hello, ${controller.userModel.value.fullName?.split(' ').first ?? 'User'} 👋",
                                                  style: GoogleFonts.poppins(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 18,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "Your current location".tr,
                                                style: GoogleFonts.poppins(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Wallet Balance Button (matching reference image)
                                  Obx(
                                    () => GestureDetector(
                                      onTap: () {
                                        controller.dashboardController
                                            .selectedDrawerIndex(
                                                4); // Navigate to wallet (index 4)
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: Colors.white
                                                  .withOpacity(0.3)),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.account_balance_wallet,
                                                color: Colors.white, size: 18),
                                            const SizedBox(width: 6),
                                            Text(
                                              Constant.amountShow(
                                                  amount: controller.userModel
                                                          .value.walletAmount
                                                          ?.toString() ??
                                                      '0.0'),
                                              style: GoogleFonts.poppins(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Current Location with Dropdown - Make it properly clickable
                              GestureDetector(
                                onTap: () {
                                  // Allow user to change current location
                                  if (Constant.selectedMapType == 'osm') {
                                    Get.to(() => const LocationPicker())
                                        ?.then((value) async {
                                      if (value != null) {
                                        debugPrint(
                                            '📍 [HomeScreen] Current location changed via dropdown');
                                        // When current location changes, update BOTH source and currentLocation
                                        controller.sourceLocationController
                                            .value.text = value.displayName!;
                                        controller.sourceLocationLAtLng.value =
                                            LocationLatLng(
                                                latitude: value.lat,
                                                longitude: value.lon);
                                        controller.currentLocation.value =
                                            value.displayName!;
                                        // Update Constant.currentLocation for map
                                        Constant.currentLocation = Position(
                                          latitude: value.lat,
                                          longitude: value.lon,
                                          timestamp: DateTime.now(),
                                          accuracy: 0,
                                          altitude: 0,
                                          altitudeAccuracy: 0,
                                          heading: 0,
                                          headingAccuracy: 0,
                                          speed: 0,
                                          speedAccuracy: 0,
                                        );
                                        await controller
                                            .calculateDurationAndDistance();
                                        controller.calculateAmount();
                                        debugPrint(
                                            '✅ [HomeScreen] Current location and source updated');
                                      }
                                    });
                                  } else {
                                    // For Google Maps, use place picker
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) {
                                          // Ensure API key is available before showing PlacePicker
                                          if (Constant.mapAPIKey.isEmpty) {
                                            Navigator.pop(context);
                                            ShowToastDialog.showToast('Map API key not loaded. Please try again.'.tr);
                                            return const SizedBox.shrink();
                                          }
                                          return PlacePicker(
                                            apiKey: Constant.mapAPIKey,
                                            initialPosition: LatLng(
                                              Constant.currentLocation
                                                      ?.latitude ??
                                                  0.0,
                                              Constant.currentLocation
                                                      ?.longitude ??
                                                  0.0,
                                            ),
                                            onPlacePicked: (result) {
                                              debugPrint(
                                                  '📍 [HomeScreen] Current location changed via Google Maps picker');
                                              // When current location changes, update BOTH source and currentLocation
                                              controller.sourceLocationController
                                                      .value.text =
                                                  result.formattedAddress ?? '';
                                              controller.sourceLocationLAtLng
                                                  .value = LocationLatLng(
                                                latitude: result
                                                        .geometry?.location.lat ??
                                                    0.0,
                                                longitude: result
                                                        .geometry?.location.lng ??
                                                    0.0,
                                              );
                                              controller.currentLocation.value =
                                                  result.formattedAddress ?? '';
                                              // Update Constant.currentLocation for map
                                              if (result.geometry?.location !=
                                                  null) {
                                                Constant.currentLocation =
                                                    Position(
                                                  latitude: result
                                                      .geometry!.location.lat,
                                                  longitude: result
                                                      .geometry!.location.lng,
                                                  timestamp: DateTime.now(),
                                                  accuracy: 0,
                                                  altitude: 0,
                                                  altitudeAccuracy: 0,
                                                  heading: 0,
                                                  headingAccuracy: 0,
                                                  speed: 0,
                                                  speedAccuracy: 0,
                                                );
                                              }
                                              Navigator.of(context).pop();
                                              controller
                                                  .calculateDurationAndDistance();
                                              controller.calculateAmount();
                                              debugPrint(
                                                  '✅ [HomeScreen] Current location and source updated from Google Maps');
                                            },
                                            region: Constant.regionCode != "all" && Constant.regionCode.isNotEmpty
                                                ? Constant.regionCode
                                                : null,
                                            useCurrentLocation: true,
                                            autocompleteComponents: Constant.regionCode != "all" && Constant.regionCode.isNotEmpty
                                                ? [Component(Component.country, Constant.regionCode)]
                                                : [],
                                            selectInitialPosition: true,
                                            usePlaceDetailSearch: true,
                                            zoomGesturesEnabled: true,
                                            zoomControlsEnabled: true,
                                            resizeToAvoidBottomInset: false,
                                          );
                                        },
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.3)),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.location_on,
                                          color: Colors.white, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Obx(
                                          () => Text(
                                            controller.currentLocation.value
                                                    .isEmpty
                                                ? "Getting your location...".tr
                                                : controller
                                                    .currentLocation.value,
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(Icons.arrow_drop_down,
                                          color: Colors.white, size: 24),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Map View (60-70% of screen) - Matching reference image
                        Expanded(
                          flex: 7,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.background,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(25),
                                topRight: Radius.circular(25),
                              ),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return Stack(
                                  children: <Widget>[
                                    // Map View
                                    Constant.selectedMapType == 'osm'
                                        ? Container(
                                            // OSM Map would go here
                                            color: Colors.grey[200],
                                            child: Center(
                                              child: Text(
                                                'Map View'.tr,
                                                style: GoogleFonts.poppins(),
                                              ),
                                            ),
                                          )
                                        : Constant.mapAPIKey.isEmpty
                                            ? Container(
                                                color: Colors.grey[200],
                                                child: Center(
                                                  child: Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      const CircularProgressIndicator(),
                                                      const SizedBox(height: 16),
                                                      Text(
                                                        'Loading map...'.tr,
                                                        style: GoogleFonts.poppins(),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : Obx(() => GoogleMap(
                                                key: ValueKey(Constant.mapAPIKey), // Force rebuild when API key changes
                                                myLocationEnabled: true,
                                                myLocationButtonEnabled: false,
                                                zoomControlsEnabled: false,
                                                mapType: MapType.normal,
                                                initialCameraPosition:
                                                    CameraPosition(
                                                  target: LatLng(
                                                    Constant.currentLocation
                                                            ?.latitude ??
                                                        0.0,
                                                    Constant.currentLocation
                                                            ?.longitude ??
                                                        0.0,
                                                  ),
                                                  zoom: 15,
                                                ),
                                                markers: _buildMapMarkers(controller),
                                                onMapCreated: (GoogleMapController
                                                    mapController) {
                                                  // Store controller if needed
                                                },
                                              )),
                                    // Map controls (top right)
                                    Positioned(
                                      top: 16,
                                      right: 16,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withOpacity(0.1),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: IconButton(
                                          icon: const Icon(Icons.my_location,
                                              color: AppColors.primary),
                                          onPressed: () {
                                            // Re-center map on user location
                                          },
                                        ),
                                      ),
                                    ),
                                    // Bottom Booking Card (Collapsible) - Connected to bottom
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: SizedBox(
                                        height: constraints.maxHeight,
                                        child: DraggableScrollableSheet(
                                          initialChildSize: 0.35, // Start smaller, closer to bottom
                                          minChildSize: 0.25, // Minimum size - stays connected to bottom
                                          maxChildSize: 0.95, // Maximum size when dragged up
                                          snap: true, // Enable snapping behavior
                                          snapSizes: const [0.25, 0.5, 0.75, 0.95], // Snap points
                                          builder: (context, scrollController) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(0.95),
                                                borderRadius: const BorderRadius.only(
                                                  topLeft: Radius.circular(25),
                                                  topRight: Radius.circular(25),
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.1),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, -2),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                children: [
                                                  // Drag Handle - Always visible at top
                                                  Container(
                                                    margin: const EdgeInsets.only(top: 8, bottom: 8),
                                                    child: Center(
                                                      child: Container(
                                                        width: 40,
                                                        height: 4,
                                                        decoration: BoxDecoration(
                                                          color: Colors.grey[300],
                                                          borderRadius: BorderRadius.circular(2),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  // Scrollable content
                                                  Expanded(
                                                    child: SingleChildScrollView(
                                                      controller: scrollController,
                                                      child: Padding(
                                                        padding: EdgeInsets.only(
                                                          left: 20,
                                                          right: 20,
                                                          top: 0,
                                                          bottom: 20 + MediaQuery.of(context).padding.bottom,
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            // "Where to?" Section
                                                            Row(
                                                        children: [
                                                          Container(
                                                            width: 48,
                                                            height: 48,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Colors
                                                                  .grey[200],
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            child: Icon(
                                                                Icons.search,
                                                                color: Colors
                                                                    .grey[700],
                                                                size: 24),
                                                          ),
                                                          const SizedBox(
                                                              width: 12),
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Text(
                                                                  "Where to?"
                                                                      .tr,
                                                                  style: GoogleFonts
                                                                      .poppins(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                    fontSize:
                                                                        24,
                                                                    color: Colors
                                                                        .black87,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    height: 2),
                                                                Text(
                                                                  "Book a ride"
                                                                      .tr,
                                                                  style: GoogleFonts
                                                                      .poppins(
                                                                    fontSize:
                                                                        12,
                                                                    color: Colors
                                                                            .grey[
                                                                        600],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                            ],
                                                          ),
                                                            const SizedBox(height: 20),
                                                            // Simple Destination Input Field - Navigate to BookingFlowScreen
                                                            InkWell(
                                                        onTap: () {
                                                          // Navigate to the redesigned booking flow screen
                                                            Get.to(() =>
                                                              BookingFlowScreen());
                                                        },
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey[50],
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                            border: Border.all(
                                                                  color: Colors
                                                                  .grey[300]!,
                                                              width: 1,
                                                            ),
                                                          ),
                                                                  child: Row(
                                                                  children: [
                                                              Icon(
                                                                  Icons
                                                                      .location_on,
                                                                  color: AppColors
                                                                      .primary,
                                                                size: 24,
                                                          ),
                                                          const SizedBox(
                                                              width: 12),
                                                          Expanded(
                                                                child: Text(
                                                                  "Enter destination"
                                                                          .tr,
                                                                      style: GoogleFonts
                                                                          .poppins(
                                                                        fontSize:
                                                                        16,
                                                                        color: Colors
                                                                        .grey[
                                                                            600],
                                                                  ),
                                                                ),
                                                              ),
                                                                            Icon(
                                                              Icons
                                                                    .arrow_forward_ios,
                                                                color: Colors
                                                                    .grey[400],
                                                                size: 16,
                                                              ),
                                                            ],
                                                          ),
                                                          ),
                                                        ),
                                                            const SizedBox(height: 20),
                                                            // Navigate to Booking Flow Button
                                                            ButtonThem.buildButton(
                                                              context,
                                                              title: "BOOK RIDE".tr,
                                                              btnWidthRatio: 1.0,
                                                              onPress: () {
                                                                // Navigate to the redesigned booking flow screen
                                                                Get.to(() => BookingFlowScreen());
                                                              },
                                                            ),
                                                            const SizedBox(height: 20), // Bottom padding
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ], // closes Stack children
                                ); // closes Stack and return statement
                              },
                            ), // closes LayoutBuilder
                          ), // closes Container
                        ), // closes Expanded
                      ],
                    ),
            );
          }),
    );
  }

  paymentMethodDialog(BuildContext context, HomeController controller) {
    return showModalBottomSheet(
        backgroundColor: Theme.of(context).colorScheme.background,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(15), topLeft: Radius.circular(15))),
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        builder: (context) {
          final themeChange = Provider.of<DarkThemeProvider>(context);

          return FractionallySizedBox(
            heightFactor: 0.9,
            child: StatefulBuilder(builder: (context, setState) {
              return Obx(
                () => Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10.0, vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            InkWell(
                                onTap: () {
                                  Get.back();
                                },
                                child: const Icon(Icons.arrow_back_ios)),
                            const Expanded(
                                child: Center(
                                    child: Text(
                              "Select Payment Method",
                            ))),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Visibility(
                                visible: controller
                                        .paymentModel.value.cash!.enable ==
                                    true,
                                child: Obx(
                                  () => Column(
                                    children: [
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          controller
                                                  .selectedPaymentMethod.value =
                                              controller
                                                  .paymentModel.value.cash!.name
                                                  .toString();
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(10)),
                                            border: Border.all(
                                                color: controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller.paymentModel
                                                            .value.cash!.name
                                                            .toString()
                                                    ? themeChange.getThem()
                                                        ? AppColors
                                                            .darkModePrimary
                                                        : AppColors.primary
                                                    : AppColors.textFieldBorder,
                                                width: 1),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: 40,
                                                  width: 80,
                                                  decoration:
                                                      const BoxDecoration(
                                                          color: AppColors
                                                              .lightGray,
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          5))),
                                                  child: const Padding(
                                                    padding:
                                                        EdgeInsets.all(8.0),
                                                    child: Icon(Icons.money,
                                                        color: Colors.black),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 10,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    controller.paymentModel
                                                        .value.cash!.name
                                                        .toString(),
                                                    style:
                                                        GoogleFonts.poppins(),
                                                  ),
                                                ),
                                                Radio(
                                                  value: controller.paymentModel
                                                      .value.cash!.name
                                                      .toString(),
                                                  groupValue: controller
                                                      .selectedPaymentMethod
                                                      .value,
                                                  activeColor:
                                                      themeChange.getThem()
                                                          ? AppColors
                                                              .darkModePrimary
                                                          : AppColors.primary,
                                                  onChanged: (value) {
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value =
                                                        controller.paymentModel
                                                            .value.cash!.name
                                                            .toString();
                                                  },
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Visibility(
                                visible: controller
                                        .paymentModel.value.wallet!.enable ==
                                    true,
                                child: Obx(
                                  () => Column(
                                    children: [
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          controller
                                                  .selectedPaymentMethod.value =
                                              controller.paymentModel.value
                                                  .wallet!.name
                                                  .toString();
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(10)),
                                            border: Border.all(
                                                color: controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller.paymentModel
                                                            .value.wallet!.name
                                                            .toString()
                                                    ? themeChange.getThem()
                                                        ? AppColors
                                                            .darkModePrimary
                                                        : AppColors.primary
                                                    : AppColors.textFieldBorder,
                                                width: 1),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: 40,
                                                  width: 80,
                                                  decoration:
                                                      const BoxDecoration(
                                                          color: AppColors
                                                              .lightGray,
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          5))),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    child: SvgPicture.asset(
                                                        'assets/icons/ic_wallet.svg',
                                                        color:
                                                            AppColors.primary),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 10,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    controller.paymentModel
                                                        .value.wallet!.name
                                                        .toString(),
                                                    style:
                                                        GoogleFonts.poppins(),
                                                  ),
                                                ),
                                                Radio(
                                                  value: controller.paymentModel
                                                      .value.wallet!.name
                                                      .toString(),
                                                  groupValue: controller
                                                      .selectedPaymentMethod
                                                      .value,
                                                  activeColor:
                                                      themeChange.getThem()
                                                          ? AppColors
                                                              .darkModePrimary
                                                          : AppColors.primary,
                                                  onChanged: (value) {
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value =
                                                        controller.paymentModel
                                                            .value.wallet!.name
                                                            .toString();
                                                  },
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Visibility(
                                visible: controller
                                        .paymentModel.value.strip!.enable ==
                                    true,
                                child: Obx(
                                  () => Column(
                                    children: [
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          controller
                                                  .selectedPaymentMethod.value =
                                              controller.paymentModel.value
                                                  .strip!.name
                                                  .toString();
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(10)),
                                            border: Border.all(
                                                color: controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller.paymentModel
                                                            .value.strip!.name
                                                            .toString()
                                                    ? themeChange.getThem()
                                                        ? AppColors
                                                            .darkModePrimary
                                                        : AppColors.primary
                                                    : AppColors.textFieldBorder,
                                                width: 1),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: 40,
                                                  width: 80,
                                                  decoration:
                                                      const BoxDecoration(
                                                          color: AppColors
                                                              .lightGray,
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          5))),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    child: Image.asset(
                                                        'assets/images/stripe.png'),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 10,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    controller.paymentModel
                                                        .value.strip!.name
                                                        .toString(),
                                                    style:
                                                        GoogleFonts.poppins(),
                                                  ),
                                                ),
                                                Radio(
                                                  value: controller.paymentModel
                                                      .value.strip!.name
                                                      .toString(),
                                                  groupValue: controller
                                                      .selectedPaymentMethod
                                                      .value,
                                                  activeColor:
                                                      themeChange.getThem()
                                                          ? AppColors
                                                              .darkModePrimary
                                                          : AppColors.primary,
                                                  onChanged: (value) {
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value =
                                                        controller.paymentModel
                                                            .value.strip!.name
                                                            .toString();
                                                  },
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Visibility(
                                visible: controller
                                        .paymentModel.value.paypal!.enable ==
                                    true,
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller
                                                .paymentModel.value.paypal!.name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          border: Border.all(
                                              color: controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller.paymentModel
                                                          .value.paypal!.name
                                                          .toString()
                                                  ? themeChange.getThem()
                                                      ? AppColors
                                                          .darkModePrimary
                                                      : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                    color: AppColors.lightGray,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Image.asset(
                                                      'assets/images/paypal.png'),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  controller.paymentModel.value
                                                      .paypal!.name
                                                      .toString(),
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value: controller.paymentModel
                                                    .value.paypal!.name
                                                    .toString(),
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor: themeChange
                                                        .getThem()
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value =
                                                      controller.paymentModel
                                                          .value.paypal!.name
                                                          .toString();
                                                },
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: controller
                                        .paymentModel.value.payStack!.enable ==
                                    true,
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller.paymentModel.value
                                                .payStack!.name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          border: Border.all(
                                              color: controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller.paymentModel
                                                          .value.payStack!.name
                                                          .toString()
                                                  ? themeChange.getThem()
                                                      ? AppColors
                                                          .darkModePrimary
                                                      : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                    color: AppColors.lightGray,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Image.asset(
                                                      'assets/images/paystack.png'),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  controller.paymentModel.value
                                                      .payStack!.name
                                                      .toString(),
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value: controller.paymentModel
                                                    .value.payStack!.name
                                                    .toString(),
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor: themeChange
                                                        .getThem()
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value =
                                                      controller.paymentModel
                                                          .value.payStack!.name
                                                          .toString();
                                                },
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: controller.paymentModel.value
                                        .mercadoPago!.enable ==
                                    true,
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller.paymentModel.value
                                                .mercadoPago!.name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          border: Border.all(
                                              color: controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller
                                                          .paymentModel
                                                          .value
                                                          .mercadoPago!
                                                          .name
                                                          .toString()
                                                  ? themeChange.getThem()
                                                      ? AppColors
                                                          .darkModePrimary
                                                      : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                    color: AppColors.lightGray,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Image.asset(
                                                      'assets/images/mercadopago.png'),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  controller.paymentModel.value
                                                      .mercadoPago!.name
                                                      .toString(),
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value: controller.paymentModel
                                                    .value.mercadoPago!.name
                                                    .toString(),
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor: themeChange
                                                        .getThem()
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value =
                                                      controller
                                                          .paymentModel
                                                          .value
                                                          .mercadoPago!
                                                          .name
                                                          .toString();
                                                },
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: controller.paymentModel.value
                                        .flutterWave!.enable ==
                                    true,
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller.paymentModel.value
                                                .flutterWave!.name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          border: Border.all(
                                              color: controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller
                                                          .paymentModel
                                                          .value
                                                          .flutterWave!
                                                          .name
                                                          .toString()
                                                  ? themeChange.getThem()
                                                      ? AppColors
                                                          .darkModePrimary
                                                      : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                    color: AppColors.lightGray,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Image.asset(
                                                      'assets/images/flutterwave.png'),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  controller.paymentModel.value
                                                      .flutterWave!.name
                                                      .toString(),
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value: controller.paymentModel
                                                    .value.flutterWave!.name
                                                    .toString(),
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor: themeChange
                                                        .getThem()
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value =
                                                      controller
                                                          .paymentModel
                                                          .value
                                                          .flutterWave!
                                                          .name
                                                          .toString();
                                                },
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: controller
                                        .paymentModel.value.payfast!.enable ==
                                    true,
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller.paymentModel.value
                                                .payfast!.name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          border: Border.all(
                                              color: controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller.paymentModel
                                                          .value.payfast!.name
                                                          .toString()
                                                  ? themeChange.getThem()
                                                      ? AppColors
                                                          .darkModePrimary
                                                      : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                    color: AppColors.lightGray,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Image.asset(
                                                      'assets/images/payfast.png'),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  controller.paymentModel.value
                                                      .payfast!.name
                                                      .toString(),
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value: controller.paymentModel
                                                    .value.payfast!.name
                                                    .toString(),
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor: themeChange
                                                        .getThem()
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value =
                                                      controller.paymentModel
                                                          .value.payfast!.name
                                                          .toString();
                                                },
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: controller
                                        .paymentModel.value.paytm!.enable ==
                                    true,
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller
                                                .paymentModel.value.paytm!.name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          border: Border.all(
                                              color: controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller.paymentModel
                                                          .value.paytm!.name
                                                          .toString()
                                                  ? themeChange.getThem()
                                                      ? AppColors
                                                          .darkModePrimary
                                                      : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                    color: AppColors.lightGray,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Image.asset(
                                                      'assets/images/paytam.png'),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  controller.paymentModel.value
                                                      .paytm!.name
                                                      .toString(),
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value: controller.paymentModel
                                                    .value.paytm!.name
                                                    .toString(),
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor: themeChange
                                                        .getThem()
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value =
                                                      controller.paymentModel
                                                          .value.paytm!.name
                                                          .toString();
                                                },
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: controller
                                        .paymentModel.value.razorpay!.enable ==
                                    true,
                                child: Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller.paymentModel.value
                                                .razorpay!.name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          border: Border.all(
                                              color: controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller.paymentModel
                                                          .value.razorpay!.name
                                                          .toString()
                                                  ? themeChange.getThem()
                                                      ? AppColors
                                                          .darkModePrimary
                                                      : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                    color: AppColors.lightGray,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                5))),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Image.asset(
                                                      'assets/images/razorpay.png'),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  controller.paymentModel.value
                                                      .razorpay!.name
                                                      .toString(),
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value: controller.paymentModel
                                                    .value.razorpay!.name
                                                    .toString(),
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor: themeChange
                                                        .getThem()
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value =
                                                      controller.paymentModel
                                                          .value.razorpay!.name
                                                          .toString();
                                                },
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              controller.paymentModel.value.midtrans != null &&
                                      controller.paymentModel.value.midtrans!
                                              .enable ==
                                          true
                                  ? Column(
                                      children: [
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            controller.selectedPaymentMethod
                                                    .value =
                                                controller.paymentModel.value
                                                    .midtrans!.name
                                                    .toString();
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(10)),
                                              border: Border.all(
                                                  color: controller
                                                              .selectedPaymentMethod
                                                              .value ==
                                                          controller
                                                              .paymentModel
                                                              .value
                                                              .midtrans!
                                                              .name
                                                              .toString()
                                                      ? themeChange.getThem()
                                                          ? AppColors
                                                              .darkModePrimary
                                                          : AppColors.primary
                                                      : AppColors
                                                          .textFieldBorder,
                                                  width: 1),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 10),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    height: 40,
                                                    width: 80,
                                                    decoration:
                                                        const BoxDecoration(
                                                            color: AppColors
                                                                .lightGray,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            5))),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8.0),
                                                      child: Image.asset(
                                                          'assets/images/midtrans.png'),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: 10,
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      controller.paymentModel
                                                          .value.midtrans!.name
                                                          .toString(),
                                                      style:
                                                          GoogleFonts.poppins(),
                                                    ),
                                                  ),
                                                  Radio(
                                                    value: controller
                                                        .paymentModel
                                                        .value
                                                        .midtrans!
                                                        .name
                                                        .toString(),
                                                    groupValue: controller
                                                        .selectedPaymentMethod
                                                        .value,
                                                    activeColor:
                                                        themeChange.getThem()
                                                            ? AppColors
                                                                .darkModePrimary
                                                            : AppColors.primary,
                                                    onChanged: (value) {
                                                      controller
                                                              .selectedPaymentMethod
                                                              .value =
                                                          controller
                                                              .paymentModel
                                                              .value
                                                              .midtrans!
                                                              .name
                                                              .toString();
                                                    },
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox(),
                              controller.paymentModel.value.xendit != null &&
                                      controller.paymentModel.value.xendit!
                                              .enable ==
                                          true
                                  ? Column(
                                      children: [
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            controller.selectedPaymentMethod
                                                    .value =
                                                controller.paymentModel.value
                                                    .xendit!.name
                                                    .toString();
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(10)),
                                              border: Border.all(
                                                  color: controller
                                                              .selectedPaymentMethod
                                                              .value ==
                                                          controller
                                                              .paymentModel
                                                              .value
                                                              .xendit!
                                                              .name
                                                              .toString()
                                                      ? themeChange.getThem()
                                                          ? AppColors
                                                              .darkModePrimary
                                                          : AppColors.primary
                                                      : AppColors
                                                          .textFieldBorder,
                                                  width: 1),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 10),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    height: 40,
                                                    width: 80,
                                                    decoration:
                                                        const BoxDecoration(
                                                            color: AppColors
                                                                .lightGray,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            5))),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8.0),
                                                      child: Image.asset(
                                                          'assets/images/xendit.png'),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: 10,
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      controller.paymentModel
                                                          .value.xendit!.name
                                                          .toString(),
                                                      style:
                                                          GoogleFonts.poppins(),
                                                    ),
                                                  ),
                                                  Radio(
                                                    value: controller
                                                        .paymentModel
                                                        .value
                                                        .xendit!
                                                        .name
                                                        .toString(),
                                                    groupValue: controller
                                                        .selectedPaymentMethod
                                                        .value,
                                                    activeColor:
                                                        themeChange.getThem()
                                                            ? AppColors
                                                                .darkModePrimary
                                                            : AppColors.primary,
                                                    onChanged: (value) {
                                                      controller
                                                              .selectedPaymentMethod
                                                              .value =
                                                          controller
                                                              .paymentModel
                                                              .value
                                                              .xendit!
                                                              .name
                                                              .toString();
                                                    },
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox(),
                              controller.paymentModel.value.orangePay != null &&
                                      controller.paymentModel.value.orangePay!
                                              .enable ==
                                          true
                                  ? Column(
                                      children: [
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            controller.selectedPaymentMethod
                                                    .value =
                                                controller.paymentModel.value
                                                    .orangePay!.name
                                                    .toString();
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(10)),
                                              border: Border.all(
                                                  color: controller
                                                              .selectedPaymentMethod
                                                              .value ==
                                                          controller
                                                              .paymentModel
                                                              .value
                                                              .orangePay!
                                                              .name
                                                              .toString()
                                                      ? themeChange.getThem()
                                                          ? AppColors
                                                              .darkModePrimary
                                                          : AppColors.primary
                                                      : AppColors
                                                          .textFieldBorder,
                                                  width: 1),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 10),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    height: 40,
                                                    width: 80,
                                                    decoration:
                                                        const BoxDecoration(
                                                            color: AppColors
                                                                .lightGray,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            5))),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8.0),
                                                      child: Image.asset(
                                                          'assets/images/orange_money.png'),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: 10,
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      controller.paymentModel
                                                          .value.orangePay!.name
                                                          .toString(),
                                                      style:
                                                          GoogleFonts.poppins(),
                                                    ),
                                                  ),
                                                  Radio(
                                                    value: controller
                                                        .paymentModel
                                                        .value
                                                        .orangePay!
                                                        .name
                                                        .toString(),
                                                    groupValue: controller
                                                        .selectedPaymentMethod
                                                        .value,
                                                    activeColor:
                                                        themeChange.getThem()
                                                            ? AppColors
                                                                .darkModePrimary
                                                            : AppColors.primary,
                                                    onChanged: (value) {
                                                      controller
                                                              .selectedPaymentMethod
                                                              .value =
                                                          controller
                                                              .paymentModel
                                                              .value
                                                              .orangePay!
                                                              .name
                                                              .toString();
                                                    },
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      ButtonThem.buildButton(
                        context,
                        title: "Pay",
                        onPress: () async {
                          Get.back();
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                ),
              );
            }),
          );
        });
  }

  someOneTakingDialog(BuildContext context, HomeController controller) {
    return showModalBottomSheet(
        backgroundColor: Theme.of(context).colorScheme.background,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(15), topLeft: Radius.circular(15))),
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        builder: (context) {
          final themeChange = Provider.of<DarkThemeProvider>(context);
          return StatefulBuilder(builder: (context, setState) {
            return Obx(
              () => Container(
                constraints:
                    BoxConstraints(maxHeight: Responsive.height(90, context)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10.0, vertical: 10),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Someone else taking this ride?",
                          style: GoogleFonts.poppins(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "Choose a contact and share a code to conform that ride.",
                          style: GoogleFonts.poppins(),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        InkWell(
                          onTap: () {
                            controller.selectedTakingRide.value = ContactModel(
                                fullName: "Myself", contactNumber: "");
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(10)),
                              border: Border.all(
                                  color: controller.selectedTakingRide.value
                                              .fullName ==
                                          "Myself"
                                      ? themeChange.getThem()
                                          ? AppColors.darkModePrimary
                                          : AppColors.primary
                                      : AppColors.textFieldBorder,
                                  width: 1),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              child: Row(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child:
                                        Icon(Icons.person, color: Colors.black),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  Expanded(
                                    child: Text(
                                      "Myself",
                                      style: GoogleFonts.poppins(),
                                    ),
                                  ),
                                  Radio(
                                    value: "Myself",
                                    groupValue: controller
                                        .selectedTakingRide.value.fullName,
                                    activeColor: themeChange.getThem()
                                        ? AppColors.darkModePrimary
                                        : AppColors.primary,
                                    onChanged: (value) {
                                      controller.selectedTakingRide.value =
                                          ContactModel(
                                              fullName: "Myself",
                                              contactNumber: "");
                                    },
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        ListView.builder(
                          itemCount: controller.contactList.length,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            ContactModel contactModel =
                                controller.contactList[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: InkWell(
                                onTap: () {
                                  controller.selectedTakingRide.value =
                                      contactModel;
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(10)),
                                    border: Border.all(
                                        color: controller.selectedTakingRide
                                                    .value.fullName ==
                                                contactModel.fullName
                                            ? themeChange.getThem()
                                                ? AppColors.darkModePrimary
                                                : AppColors.primary
                                            : AppColors.textFieldBorder,
                                        width: 1),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    child: Row(
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Icon(Icons.person,
                                              color: Colors.black),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Expanded(
                                          child: Text(
                                            contactModel.fullName.toString(),
                                            style: GoogleFonts.poppins(),
                                          ),
                                        ),
                                        Radio(
                                          value:
                                              contactModel.fullName.toString(),
                                          groupValue: controller
                                              .selectedTakingRide
                                              .value
                                              .fullName,
                                          activeColor: themeChange.getThem()
                                              ? AppColors.darkModePrimary
                                              : AppColors.primary,
                                          onChanged: (value) {
                                            controller.selectedTakingRide
                                                .value = contactModel;
                                          },
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        InkWell(
                          onTap: () async {
                            try {
                              final FlutterNativeContactPicker contactPicker =
                                  FlutterNativeContactPicker();
                              Contact? contact =
                                  await contactPicker.selectContact();
                              ContactModel contactModel = ContactModel();
                              contactModel.fullName = contact!.fullName ?? "";
                              contactModel.contactNumber =
                                  contact.selectedPhoneNumber;

                              if (!controller.contactList
                                  .contains(contactModel)) {
                                controller.contactList.add(contactModel);
                                controller.setContact();
                              }
                            } catch (e) {
                              rethrow;
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            child: Row(
                              children: [
                                const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child:
                                      Icon(Icons.contacts, color: Colors.black),
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Expanded(
                                  child: Text(
                                    "Choose another contact",
                                    style: GoogleFonts.poppins(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        ButtonThem.buildButton(
                          context,
                          title:
                              "Book for ${controller.selectedTakingRide.value.fullName}",
                          onPress: () async {
                            Get.back();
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
            );
          });
        });
  }

  ariPortDialog(
      BuildContext context, HomeController controller, bool isSource) {
    return showModalBottomSheet(
        backgroundColor: Theme.of(context).colorScheme.background,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(15), topLeft: Radius.circular(15))),
        context: context,
        isScrollControlled: true,
        isDismissible: true,
        builder: (context) {
          final themeChange = Provider.of<DarkThemeProvider>(context);

          return StatefulBuilder(builder: (context, setState) {
            return Container(
              constraints:
                  BoxConstraints(maxHeight: Responsive.height(90, context)),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Do you want to travel for AirPort?",
                        style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        "Choose a single AirPort",
                        style: GoogleFonts.poppins(),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      ListView.builder(
                        itemCount: Constant.airaPortList!.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          AriPortModel airPortModel =
                              Constant.airaPortList![index];
                          return Obx(
                            () => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: InkWell(
                                onTap: () {
                                  controller.selectedAirPort.value =
                                      airPortModel;
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(10)),
                                    border: Border.all(
                                        color: controller
                                                    .selectedAirPort.value.id ==
                                                airPortModel.id
                                            ? themeChange.getThem()
                                                ? AppColors.darkModePrimary
                                                : AppColors.primary
                                            : AppColors.textFieldBorder,
                                        width: 1),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    child: Row(
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Icon(Icons.airplanemode_active,
                                              color: Colors.black),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Expanded(
                                          child: Text(
                                            airPortModel.airportName.toString(),
                                            style: GoogleFonts.poppins(),
                                          ),
                                        ),
                                        Radio(
                                          value: airPortModel.id.toString(),
                                          groupValue: controller
                                              .selectedAirPort.value.id,
                                          activeColor: themeChange.getThem()
                                              ? AppColors.darkModePrimary
                                              : AppColors.primary,
                                          onChanged: (value) {
                                            controller.selectedAirPort.value =
                                                airPortModel;
                                          },
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      ButtonThem.buildButton(
                        context,
                        title: "Book",
                        onPress: () async {
                          if (controller.selectedAirPort.value.id != null) {
                            // Safe parsing for airport coordinates
                            double? airportLat = double.tryParse(controller
                                .selectedAirPort.value.airportLat
                                .toString());
                            double? airportLng = double.tryParse(controller
                                .selectedAirPort.value.airportLng
                                .toString());

                            if (airportLat == null || airportLng == null) {
                              ShowToastDialog.showToast(
                                  "Invalid airport coordinates".tr);
                              return;
                            }

                            if (isSource) {
                              controller.sourceLocationController.value.text =
                                  controller.selectedAirPort.value.airportName
                                      .toString();
                              controller.sourceLocationLAtLng.value =
                                  LocationLatLng(
                                      latitude: airportLat,
                                      longitude: airportLng);
                              await controller.calculateDurationAndDistance();
                              controller.calculateAmount();
                            } else {
                              controller.destinationLocationController.value
                                      .text =
                                  controller.selectedAirPort.value.airportName
                                      .toString();
                              controller.destinationLocationLAtLng.value =
                                  LocationLatLng(
                                      latitude: airportLat,
                                      longitude: airportLng);
                              await controller.calculateDurationAndDistance();
                              controller.calculateAmount();
                            }
                            Get.back();
                          } else {
                            ShowToastDialog.showToast(
                                "Please select one airport".tr);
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
            );
          });
        });
  }

  showAlertDialog(BuildContext context) {
    // set up the button
    Widget okButton = TextButton(
      child: const Text("OK"),
      onPressed: () {
        Get.back();
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: const Text("Warning"),
      content: const Text(
          "You are not able book new ride please complete previous ride payment"),
      actions: [
        okButton,
      ],
    );
    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

// warningDailog() {
//   return Dialog(
//     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), //this right here
//     child: SizedBox(
//       height: 300.0,
//       width: 300.0,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: <Widget>[
//           const Padding(
//             padding: EdgeInsets.all(15.0),
//             child: Text(
//               'Warning!',
//               style: TextStyle(color: Colors.red),
//             ),
//           ),
//           const Padding(
//             padding: EdgeInsets.all(15.0),
//             child: Text(
//               'You are not able book new ride please complete previous ride payment',
//               style: TextStyle(color: Colors.red),
//             ),
//           ),
//           const Padding(padding: EdgeInsets.only(top: 50.0)),
//           TextButton(
//               onPressed: () {
//                 Get.back();
//               },
//               child: const Text(
//                 'Ok',
//                 style: TextStyle(color: Colors.purple, fontSize: 18.0),
//               ))
//         ],
//       ),
//     ),
//   );
// }

  /// Build saved address card for carousel
  Widget _buildSavedAddressCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    HomeController controller,
    FavoriteLocationModel address,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () {
          // Set as destination when tapped
          controller.selectSavedAddress(address, isSource: false);
        },
        child: Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: iconColor, size: 28),
                const SizedBox(height: 8),
                Text(
                  address.name ?? '',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  address.address ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build ride option card (Scheduled, Intercity, Corporate)
  Widget _buildRideOptionCard(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Build "Manage Addresses" card
  Widget _buildManageAddressesCard(
    BuildContext context,
    DarkThemeProvider themeChange,
  ) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () {
          Get.to(() => const SavedAddressesScreen());
        },
        child: Card(
          elevation: 2,
          color: AppColors.primary.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.primary, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_location, color: AppColors.primary, size: 28),
                const SizedBox(height: 8),
                Text(
                  'Manage'.tr,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Addresses'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.primary.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build upcoming scheduled ride card
  Widget _buildUpcomingRideCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    HomeController controller,
    ScheduledRideModel ride,
  ) {
    DateTime? scheduledDate;
    if (ride.scheduledTime != null) {
      try {
        scheduledDate = DateTime.parse(ride.scheduledTime!);
      } catch (e) {
        scheduledDate = null;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Icon(Icons.schedule, color: AppColors.primary),
        title: Text(
          scheduledDate != null
              ? DateFormat('MMM dd, hh:mm a').format(scheduledDate)
              : 'Scheduled Ride'.tr,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${ride.pickupLocation ?? ''} → ${ride.dropoffLocation ?? ''}',
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: () {
          Get.to(() => const ScheduledRidesScreen());
        },
      ),
    );
  }

  /// Build service image widget - uses image from API first, then icon as fallback
  Widget _buildServiceImage(ServiceModel service, bool isSelected) {
    // Try image first, then icon, then default icon
    String? imageUrl;
    if (service.image != null && service.image!.isNotEmpty) {
      imageUrl = service.image;
    }
    // Note: ServiceModel doesn't have icon field, but if API adds it later, we can use it here

    if (imageUrl != null && imageUrl.isNotEmpty) {
      // Check if it's a base64 data URI
      if (imageUrl.startsWith('data:image/')) {
        try {
          // Extract base64 data
          final base64String = imageUrl.split(',')[1];
          final imageBytes = base64Decode(base64String);
          return SizedBox(
            width: 40,
            height: 40,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                imageBytes,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 40,
                  height: 40,
                  color: Colors.grey[200],
                  child: Icon(
                    Icons.directions_car,
                    color: isSelected ? AppColors.primary : Colors.grey[600],
                    size: 20,
                  ),
                ),
              ),
            ),
          );
        } catch (e) {
          // If base64 decode fails, fall through to default icon
        }
      } else {
        // Regular URL - use CachedNetworkImage
        return SizedBox(
          width: 40,
          height: 40,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 40,
                height: 40,
                color: Colors.grey[200],
                child: Icon(
                  Icons.directions_car,
                  color: isSelected ? AppColors.primary : Colors.grey[600],
                  size: 20,
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: 40,
                height: 40,
                color: Colors.grey[200],
                child: Icon(
                  Icons.directions_car,
                  color: isSelected ? AppColors.primary : Colors.grey[600],
                  size: 20,
                ),
              ),
            ),
          ),
        );
      }
    }

    // Fallback to default icon
    return Icon(
      Icons.directions_car,
      color: isSelected ? AppColors.primary : Colors.grey[600],
      size: 28,
    );
  }

  /// Show fare breakdown dialog (Ola/Uber style)
  void _showFareBreakdown(BuildContext context, HomeController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Title
            Text(
              'Fare Breakdown'.tr,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            // Fare breakdown items
            Obx(
              () {
                if (controller.amount.value.isEmpty ||
                    controller.selectedType.value.id == null) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'Please select source and destination to see fare breakdown'
                            .tr,
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final distanceValue =
                    double.tryParse(controller.distance.value) ?? 0.0;
                final basicFareValue =
                    double.tryParse(controller.basicFareCharge.value) ?? 0.0;
                final basicFareKm =
                    double.tryParse(controller.basicFare.value) ?? 0.0;
                final perKmCharge = double.tryParse(
                        controller.selectedType.value.kmCharge ?? '0') ??
                    0.0;
                final perMinuteCharge = double.tryParse(
                        controller.selectedType.value.perMinuteCharge ?? '0') ??
                    0.0;
                final durationMinutes =
                    controller.convertToMinutes(controller.duration.value);

                double distanceCharge = 0.0;
                if (distanceValue > basicFareKm) {
                  distanceCharge = (distanceValue - basicFareKm) * perKmCharge;
                }

                double timeCharge = durationMinutes * perMinuteCharge;
                double acCharge = 0.0;
                if (controller.selectedType.value.isAcNonAc == true &&
                    controller.isAcSelected.value) {
                  acCharge = double.tryParse(controller.acCharge.value) ?? 0.0;
                }

                double subtotal =
                    basicFareValue + distanceCharge + timeCharge + acCharge;
                double nightCharge = 0.0;
                if (controller.currentTime
                        .isAfter(controller.startNightTimeString) &&
                    controller.currentTime
                        .isBefore(controller.endNightTimeString)) {
                  nightCharge = subtotal *
                      (double.tryParse(controller.nightCharge.value) ?? 0.0);
                }

                double total = subtotal + nightCharge;

                return Builder(
                  builder: (builderContext) => Column(
                    children: [
                      _buildFareBreakdownRow(
                        builderContext,
                        'Base Fare'.tr,
                        Constant.amountShow(
                            amount: basicFareValue.toStringAsFixed(
                                Constant.currencyModel?.decimalDigits ?? 2)),
                      ),
                      if (distanceCharge > 0)
                        _buildFareBreakdownRow(
                          builderContext,
                          'Distance Charge (${(distanceValue - basicFareKm).toStringAsFixed(1)} ${Constant.distanceType})'
                              .tr,
                          Constant.amountShow(
                              amount: distanceCharge.toStringAsFixed(
                                  Constant.currencyModel?.decimalDigits ?? 2)),
                        ),
                      if (timeCharge > 0)
                        _buildFareBreakdownRow(
                          builderContext,
                          'Time Charge (${durationMinutes.toStringAsFixed(0)} min)'
                              .tr,
                          Constant.amountShow(
                              amount: timeCharge.toStringAsFixed(
                                  Constant.currencyModel?.decimalDigits ?? 2)),
                        ),
                      if (acCharge > 0)
                        _buildFareBreakdownRow(
                          builderContext,
                          'AC Charge'.tr,
                          Constant.amountShow(
                              amount: acCharge.toStringAsFixed(
                                  Constant.currencyModel?.decimalDigits ?? 2)),
                        ),
                      if (nightCharge > 0)
                        _buildFareBreakdownRow(
                          builderContext,
                          'Night Charge'.tr,
                          Constant.amountShow(
                              amount: nightCharge.toStringAsFixed(
                                  Constant.currencyModel?.decimalDigits ?? 2)),
                        ),
                      const Divider(height: 24),
                      _buildFareBreakdownRow(
                        builderContext,
                        'Total Fare'.tr,
                        Constant.amountShow(
                            amount: total.toStringAsFixed(
                                Constant.currencyModel?.decimalDigits ?? 2)),
                        isTotal: true,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: Colors.blue[700], size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Final fare may vary based on actual route and traffic conditions'
                                    .tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Set<Marker> _buildMapMarkers(HomeController controller) {
    final markers = <Marker>{};
    
    // User location marker
    if (Constant.currentLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: LatLng(
            Constant.currentLocation!.latitude,
            Constant.currentLocation!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueBlue,
          ),
        ),
      );
    }
    
    // Real driver locations with car icons - use Obx to react to changes
    for (var driver in controller.nearbyDrivers) {
      if (driver.location != null &&
          driver.location!.latitude != null &&
          driver.location!.longitude != null &&
          driver.isOnline == true) {
        // Use car icon if available, otherwise fallback to yellow marker
        final icon = controller.driverCarIcon ?? 
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);
        
        markers.add(
          Marker(
            markerId: MarkerId('driver_${driver.id ?? driver.id}'),
            position: LatLng(
              driver.location!.latitude!,
              driver.location!.longitude!,
            ),
            icon: icon,
            rotation: driver.rotation ?? 0.0,
            // Enable smooth animation for marker movement
            anchor: const Offset(0.5, 0.5), // Center the icon
            flat: true, // Make marker flat (rotate with map)
            consumeTapEvents: true,
            infoWindow: InfoWindow(
              title: driver.fullName ?? 'Driver',
              snippet: driver.vehicleInformation?.vehicleNumber ?? '',
            ),
          ),
        );
      }
    }
    
    return markers;
  }

  Widget _buildFareBreakdownRow(
      BuildContext context, String label, String amount,
      {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.black87 : Colors.grey[700],
            ),
          ),
          Text(
            amount,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? AppColors.primary : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
