// import removed - not needed
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/accepted_orders_controller.dart';
import 'package:driver/model/order/driverId_accept_reject.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/utils/order_stream_adapter.dart';
import 'package:driver/widget/location_view.dart';
import 'package:driver/widget/user_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:provider/provider.dart';

class AcceptedOrders extends StatelessWidget {
  const AcceptedOrders({Key? key}) : super(key: key);

  // Static helper methods for navigation
  static Future<List<MapType>> _getAvailableMapApps() async {
    final availableMaps = <MapType>[];
    try {
      final mapTypes = [
        MapType.google,
        MapType.googleGo,
        MapType.waze,
        MapType.apple,
      ];
      for (final mapType in mapTypes) {
        final isAvailable = await MapLauncher.isMapAvailable(mapType);
        if (isAvailable == true) {
          availableMaps.add(mapType);
        }
      }
    } catch (e) {
      // Handle error
    }
    return availableMaps;
  }

  static Future<void> _openNavigation(
    MapType mapType,
    String destinationName,
    double latitude,
    double longitude,
  ) async {
    try {
      await MapLauncher.showDirections(
        mapType: mapType,
        directionsMode: DirectionsMode.driving,
        destinationTitle: destinationName,
        destination: Coords(latitude, longitude),
      );
    } catch (e) {
      ShowToastDialog.showToast('Failed to open navigation'.tr);
    }
  }

  static IconData _getMapIcon(MapType mapType) {
    switch (mapType) {
      case MapType.google:
      case MapType.googleGo:
        return Icons.map;
      case MapType.waze:
        return Icons.navigation;
      case MapType.apple:
        return Icons.map_outlined;
      default:
        return Icons.map;
    }
  }

  static String _getMapName(MapType mapType) {
    switch (mapType) {
      case MapType.google:
        return 'Google Maps';
      case MapType.googleGo:
        return 'Google Maps Go';
      case MapType.waze:
        return 'Waze';
      case MapType.apple:
        return 'Apple Maps';
      default:
        return 'Maps';
    }
  }

  static Widget _buildNavigateButton(BuildContext context, OrderModel orderModel) {
    return FutureBuilder<List<MapType>>(
      future: _getAvailableMapApps(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final availableMaps = snapshot.data!;
        if (availableMaps.length == 1) {
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openNavigation(
                availableMaps.first,
                orderModel.sourceLocationName.toString(),
                orderModel.sourceLocationLAtLng?.latitude ?? 0.0,
                orderModel.sourceLocationLAtLng?.longitude ?? 0.0,
              ),
              icon: const Icon(Icons.navigation, color: Colors.white),
              label: Text('Navigate to Pickup'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          );
        } else {
          return PopupMenuButton<MapType>(
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: null,
                icon: const Icon(Icons.navigation, color: Colors.white),
                label: Text('Navigate to Pickup'.tr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            itemBuilder: (context) => availableMaps.map((mapType) {
              return PopupMenuItem<MapType>(
                value: mapType,
                child: Row(
                  children: [
                    Icon(_getMapIcon(mapType), size: 20),
                    const SizedBox(width: 8),
                    Text(_getMapName(mapType)),
                  ],
                ),
              );
            }).toList(),
            onSelected: (mapType) => _openNavigation(
              mapType,
              orderModel.sourceLocationName.toString(),
              orderModel.sourceLocationLAtLng?.latitude ?? 0.0,
              orderModel.sourceLocationLAtLng?.longitude ?? 0.0,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetBuilder<AcceptedOrdersController>(
        init: AcceptedOrdersController(),
        builder: (controller) {
          return FutureBuilder<String?>(
            future: ApiService.instance.getUserId(),
            builder: (context, userIdSnapshot) {
              if (!userIdSnapshot.hasData || userIdSnapshot.data == null) {
                return Constant.loader(context);
              }
              return StreamBuilder<List<OrderModel>>(
                stream: OrderStreamAdapter.getOrdersStream(
                  driverId: userIdSnapshot.data!,
                  statuses: null, // All statuses, we'll filter by acceptedDriverId
                  useApi: true,
                ).map((orders) {
                  // Filter orders where driver is in acceptedDriverId array
                  final driverId = userIdSnapshot.data!;
                  return orders.where((order) {
                    return order.acceptedDriverId != null && 
                           order.acceptedDriverId!.contains(driverId);
                  }).toList();
                }),
            builder: (BuildContext context, AsyncSnapshot<List<OrderModel>> snapshot) {
              log('📊 [AcceptedOrders] Stream state: ${snapshot.connectionState}, hasData: ${snapshot.hasData}, hasError: ${snapshot.hasError}');
              
              if (snapshot.hasError) {
                log('❌ [AcceptedOrders] Stream error: ${snapshot.error}');
                return Text('Something went wrong'.tr);
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                log('⏳ [AcceptedOrders] Waiting for data...');
                return Constant.loader(context);
              }
              final orders = snapshot.data ?? [];
              log('✅ [AcceptedOrders] Loaded ${orders.length} accepted orders');
              return orders.isEmpty
                  ? Center(
                      child: Text("No accepted ride found".tr),
                    )
                  : ListView.builder(
                      itemCount: orders.length,
                      scrollDirection: Axis.vertical,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        OrderModel orderModel = orders[index];
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: themeChange.getThem() ? AppColors.darkContainerBackground : AppColors.containerBackground,
                              borderRadius: const BorderRadius.all(Radius.circular(10)),
                              border: Border.all(color: themeChange.getThem() ? AppColors.darkContainerBorder : AppColors.containerBorder, width: 0.5),
                              boxShadow: themeChange.getThem()
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.5),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2), // changes position of shadow
                                      ),
                                    ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                              child: Column(
                                children: [
                                  UserView(
                                    userId: orderModel.userId,
                                    amount: orderModel.offerRate,
                                    distance: orderModel.distance,
                                    distanceType: orderModel.distanceType,
                                    isAcOrNonAc: (orderModel.service?.isAcNonAc == false) ? null : orderModel.isAcSelected,
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 5),
                                    child: Divider(),
                                  ),
                                  FutureBuilder<String?>(
                                      future: ApiService.instance.getUserId(),
                                      builder: (context, driverIdSnapshot) {
                                        if (!driverIdSnapshot.hasData || driverIdSnapshot.data == null) {
                                          return const SizedBox();
                                        }
                                        return FutureBuilder<DriverIdAcceptReject?>(
                                          future: ApiRepository().getAcceptedOrders(orderModel.id.toString(), driverIdSnapshot.data!),
                                          builder: (context, snapshot) {
                                            switch (snapshot.connectionState) {
                                              case ConnectionState.waiting:
                                                return Constant.loader(context);
                                              case ConnectionState.done:
                                                if (snapshot.hasError) {
                                                  return Text(snapshot.error.toString());
                                                } else {
                                                  if (snapshot.data == null) {
                                                    return const SizedBox();
                                                  }
                                                  DriverIdAcceptReject driverIdAcceptReject = snapshot.data!;
                                                  return Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: themeChange.getThem() ? AppColors.darkContainerBackground : AppColors.containerBackground,
                                                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                                                    border: Border.all(color: themeChange.getThem() ? AppColors.darkContainerBorder : AppColors.containerBorder, width: 0.5),
                                                    boxShadow: themeChange.getThem()
                                                        ? null
                                                        : [
                                                            BoxShadow(
                                                              color: Colors.black.withOpacity(0.10),
                                                              blurRadius: 5,
                                                              offset: const Offset(0, 4), // changes position of shadow
                                                            ),
                                                          ],
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      children: [
                                                        Expanded(child: Text("Offer Rate".tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w600))),
                                                        Text(Constant.amountShow(amount:driverIdAcceptReject.offerAmount.toString())),
                                                      ],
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
                                      ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  LocationView(
                                    sourceLocation: orderModel.sourceLocationName.toString(),
                                    destinationLocation: orderModel.destinationLocationName.toString(),
                                  ),
                                  const SizedBox(height: 16),
                                  // Navigate Button
                                  AcceptedOrders._buildNavigateButton(context, orderModel),
                                ],
                              ),
                            ),
                          ),
                        );
                      });
                },
              );
            },
          );
        },
      );
  }

}
