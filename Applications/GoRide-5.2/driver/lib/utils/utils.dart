import 'dart:async';
import 'dart:developer' as developer;

import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/order/location_lat_lng.dart';
import 'package:geolocator/geolocator.dart';
import 'package:map_launcher/map_launcher.dart';

class Utils {
  static Future<Position> determinePosition() async {
    developer.log('📍 [determinePosition] Starting location request', name: 'Utils');
    
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    developer.log('📍 [determinePosition] Location services enabled: $serviceEnabled', name: 'Utils');
    
    if (!serviceEnabled) {
      developer.log('📍 [determinePosition] Location services disabled', name: 'Utils');
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    developer.log('📍 [determinePosition] Current permission status: $permission', name: 'Utils');
    
    if (permission == LocationPermission.denied) {
      developer.log('📍 [determinePosition] Permission denied, requesting permission...', name: 'Utils');
      permission = await Geolocator.requestPermission();
      developer.log('📍 [determinePosition] Permission request result: $permission', name: 'Utils');
      
      if (permission == LocationPermission.denied) {
        developer.log('📍 [determinePosition] Permission still denied after request', name: 'Utils');
        // Permissions are denied, next time you could try
        // requesting permissions again (this is also where
        // Android's shouldShowRequestPermissionRationale
        // returned true. According to Android guidelines
        // your App should show an explanatory UI now.
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      developer.log('📍 [determinePosition] Permission denied forever', name: 'Utils');
      // Permissions are denied forever, handle appropriately.
      return Future.error('Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    developer.log('📍 [determinePosition] Permission granted, getting current position...', name: 'Utils');

    try {
      Position? position = await Geolocator.getCurrentPosition();
      developer.log('📍 [determinePosition] Position obtained: lat=${position.latitude}, lng=${position.longitude}', name: 'Utils');
      
      Constant.currentLocation = LocationLatLng(latitude: position.latitude, longitude: position.longitude);
      return position;
    } catch (e) {
      developer.log('📍 [determinePosition] Error getting position: $e', name: 'Utils', error: e);
      return Future.error('Unable to get current location: $e');
    }
  }

  static Future<Position> getCurrentLocation() async {
    developer.log('📍 [getCurrentLocation] Starting location request', name: 'Utils');
    
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    developer.log('📍 [getCurrentLocation] Location services enabled: $serviceEnabled', name: 'Utils');
    
    if (!serviceEnabled) {
      developer.log('📍 [getCurrentLocation] Location services disabled, opening settings', name: 'Utils');
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      await Geolocator.openLocationSettings();
      return Future.error('Location services are disabled. Please enable location services in your device settings.');
    }

    // Check current permission status
    permission = await Geolocator.checkPermission();
    developer.log('📍 [getCurrentLocation] Current permission status: $permission', name: 'Utils');
    
    // Check if permission is denied forever first (can't request again)
    if (permission == LocationPermission.deniedForever) {
      developer.log('📍 [getCurrentLocation] Permission denied forever, opening app settings', name: 'Utils');
      // Permissions are denied forever, open app settings
      await Geolocator.openAppSettings();
      return Future.error('Location permissions are permanently denied. Please enable location permission from app settings.');
    }
    
    // If permission is denied (not forever), request it
    if (permission == LocationPermission.denied) {
      developer.log('📍 [getCurrentLocation] Permission denied, requesting permission...', name: 'Utils');
      permission = await Geolocator.requestPermission();
      developer.log('📍 [getCurrentLocation] Permission request result: $permission', name: 'Utils');
      
      if (permission == LocationPermission.denied) {
        developer.log('📍 [getCurrentLocation] Permission still denied after request', name: 'Utils');
        // Permission is still denied after request
        return Future.error('Location permissions are denied. Please grant location permission to use this feature.');
      }
      
      if (permission == LocationPermission.deniedForever) {
        developer.log('📍 [getCurrentLocation] Permission denied forever after request, opening app settings', name: 'Utils');
        // Permissions are denied forever after request, open app settings
        await Geolocator.openAppSettings();
        return Future.error('Location permissions are permanently denied. Please enable location permission from app settings.');
      }
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    developer.log('📍 [getCurrentLocation] Permission granted, getting current position...', name: 'Utils');
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      developer.log('📍 [getCurrentLocation] Position obtained: lat=${position.latitude}, lng=${position.longitude}', name: 'Utils');
      return position;
    } catch (e) {
      developer.log('📍 [getCurrentLocation] Error getting position: $e', name: 'Utils', error: e);
      return Future.error('Unable to get current location. Please check your GPS and try again.');
    }
  }


  static redirectMap({required String name, required double latitude, required double longLatitude}) async {
    if (Constant.mapType == "google") {
      bool? isAvailable = await MapLauncher.isMapAvailable(MapType.google);
      if (isAvailable == true) {
        await MapLauncher.showDirections(
          mapType: MapType.google,
          directionsMode: DirectionsMode.driving,
          destinationTitle: name,
          destination: Coords(latitude, longLatitude),
        );
      } else {
        ShowToastDialog.showToast("Google map is not installed");
      }
    } else if (Constant.mapType == "googleGo") {
      bool? isAvailable = await MapLauncher.isMapAvailable(MapType.googleGo);
      if (isAvailable == true) {
        await MapLauncher.showDirections(
          mapType: MapType.googleGo,
          directionsMode: DirectionsMode.driving,
          destinationTitle: name,
          destination: Coords(latitude, longLatitude),
        );
      } else {
        ShowToastDialog.showToast("Google Go map is not installed");
      }
    } else if (Constant.mapType == "waze") {
      bool? isAvailable = await MapLauncher.isMapAvailable(MapType.waze);
      if (isAvailable == true) {
        await MapLauncher.showDirections(
          mapType: MapType.waze,
          directionsMode: DirectionsMode.driving,
          destinationTitle: name,
          destination: Coords(latitude, longLatitude),
        );
      } else {
        ShowToastDialog.showToast("Waze is not installed");
      }
    } else if (Constant.mapType == "mapswithme") {
      bool? isAvailable = await MapLauncher.isMapAvailable(MapType.mapswithme);
      if (isAvailable == true) {
        await MapLauncher.showDirections(
          mapType: MapType.mapswithme,
          directionsMode: DirectionsMode.driving,
          destinationTitle: name,
          destination: Coords(latitude, longLatitude),
        );
      } else {
        ShowToastDialog.showToast("Mapswithme is not installed");
      }
    } else if (Constant.mapType == "yandexNavi") {
      bool? isAvailable = await MapLauncher.isMapAvailable(MapType.yandexNavi);
      if (isAvailable == true) {
        await MapLauncher.showDirections(
          mapType: MapType.yandexNavi,
          directionsMode: DirectionsMode.driving,
          destinationTitle: name,
          destination: Coords(latitude, longLatitude),
        );
      } else {
        ShowToastDialog.showToast("YandexNavi is not installed");
      }
    } else if (Constant.mapType == "yandexMaps") {
      bool? isAvailable = await MapLauncher.isMapAvailable(MapType.yandexMaps);
      if (isAvailable == true) {
        await MapLauncher.showDirections(
          mapType: MapType.yandexMaps,
          directionsMode: DirectionsMode.driving,
          destinationTitle: name,
          destination: Coords(latitude, longLatitude),
        );
      } else {
        ShowToastDialog.showToast("yandexMaps map is not installed");
      }
    }
  }


}

