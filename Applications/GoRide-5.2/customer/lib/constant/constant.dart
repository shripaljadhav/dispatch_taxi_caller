// ignore_for_file: deprecated_member_use, non_constant_identifier_names

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using DateTime instead
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/ChatVideoContainer.dart';
import 'package:customer/model/admin_commission.dart';
import 'package:customer/model/airport_model.dart';
import 'package:customer/model/conversation_model.dart';
import 'package:customer/model/currency_model.dart';
import 'package:customer/model/language_description.dart';
import 'package:customer/model/language_model.dart';
import 'package:customer/model/language_name.dart';
import 'package:customer/model/language_privacy_policy.dart';
import 'package:customer/model/language_terms_condition.dart';
import 'package:customer/model/language_title.dart';
import 'package:customer/model/map_model.dart';
import 'package:customer/model/tax_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/utils/Preferences.dart';
// import 'package:firebase_storage/firebase_storage.dart'; // Removed - file uploads will use API
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

class Constant {
  static const String phoneLoginType = "phone";
  static const String googleLoginType = "google";
  static const String appleLoginType = "apple";
  static String mapAPIKey = "AIzaSyASwJDSk7sZuegXqDWHfjPT1uEiIvl3VM0"; // Hardcoded Google Maps API key
  static String senderId = '';
  static String jsonNotificationFileURL = '';
  static String radius = "10";
  static String distanceType = "";
  static CurrencyModel? currencyModel;
  static AdminCommission? adminCommission;
  static String? referralAmount = "0";
  static String? supportURL = "";
  static const commissionSubscriptionID = "J0RwvxCWhZzQQD7Kc2Ll";
  
  // Intercity Service IDs
  static const String freightServiceId = "Kn2VEnPI3ikF58uK8YqY"; // Freight/Cargo service
  static const String parcelServiceId = "647f350983ba2"; // Parcel delivery service
  static const String intercityServiceId1 = "647f340e35553"; // Intercity service type 1
  static const String intercityServiceId2 = "UmQ2bjWTnlwoKqdCIlTr"; // Intercity service type 2
  
  // Valid intercity service IDs (excluding freight)
  static const Set<String> validIntercityServiceIds = {
    parcelServiceId,
    intercityServiceId1,
    intercityServiceId2,
  };

  static List<LanguageTermsCondition> termsAndConditions = [];
  static List<LanguagePrivacyPolicy> privacyPolicy = [];
  static String appVersion = "";

  static String mapType = "google";
  static String selectedMapType = 'google'; // Changed from 'osm' to 'google' - using Google Maps
  static String driverLocationUpdate = "10";
  static String regionCode = "";
  static String regionCountry = "";
  static bool biddingEnabled = true; // Default to enabled for backward compatibility
  static int totalHoldingCharges = 0;

  static const String ridePlaced = "Ride Placed";
  static const String driverAccepted = "Driver Accepted";
  static const String driverArrived = "Driver Arrived";
  static const String rideActive = "Ride Active";
  static const String rideInProgress = "Ride InProgress";
  static const String rideStarted = "Ride Started";
  static const String rideComplete = "Ride Completed";
  static const String rideCanceled = "Ride Cancelled"; // Backend uses "Ride Cancelled"
  static const String rideRejected = "Ride Rejected";
  static const String rideHold = "Ride Hold";
  static const String rideHoldAccepted = "Ride Hold Accepted";

  static const globalUrl = "https://drogenidesoftwares.com/dispatch/admin/";
  static const userPlaceHolder =
      "https://firebasestorage.googleapis.com/v0/b/goride-1a752.appspot.com/o/placeholderImages%2Fuser-placeholder.jpeg?alt=media&token=34a73d67-ba1d-4fe4-a29f-271d3e3ca115";

  static Position? currentLocation;
  static String? country;
  static String? city;
  static List<TaxModel>? taxList;
  static List<AriPortModel>? airaPortList;

  static Widget loader() {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.darkModePrimary),
    );
  }

  static String localizationName(List<LanguageName>? name) {
    if (name!.firstWhere((element) => element.type == Constant.getLanguage().code).name!.isNotEmpty) {
      return name.firstWhere((element) => element.type == Constant.getLanguage().code).name!;
    } else {
      return name.firstWhere((element) => element.type == "en").name.toString();
    }
  }

  static String localizationDescription(List<LanguageDescription>? name) {
    if (name == null || name.isEmpty) {
      return '';
    }
    
    try {
      // Try to find description in current language
      final currentLangDesc = name.firstWhere(
        (element) => element.type == Constant.getLanguage().code,
        orElse: () => LanguageDescription(),
      );
      
      if (currentLangDesc.description != null && currentLangDesc.description!.isNotEmpty) {
        return currentLangDesc.description!;
      }
    } catch (e) {
      // Fall through to English
    }
    
    try {
      // Fallback to English
      final enDesc = name.firstWhere(
        (element) => element.type == "en",
        orElse: () => LanguageDescription(),
      );
      
      if (enDesc.description != null && enDesc.description!.isNotEmpty) {
        return enDesc.description!;
      }
    } catch (e) {
      // Fall through to first available
    }
    
    // Last resort: return first available description
    if (name.isNotEmpty && name.first.description != null && name.first.description!.isNotEmpty) {
      return name.first.description!;
    }
    
    return '';
  }

  static String localizationTitle(List<LanguageTitle>? name) {
    if (name == null || name.isEmpty) {
      return '';
    }
    
    try {
      // Try to find title in current language
      final currentLangTitle = name.firstWhere(
        (element) => element.type == Constant.getLanguage().code,
        orElse: () => LanguageTitle(),
      );
      
      if (currentLangTitle.title != null && currentLangTitle.title!.isNotEmpty) {
        return currentLangTitle.title!;
      }
    } catch (e) {
      // Fall through to English
    }
    
    try {
      // Fallback to English
      final enTitle = name.firstWhere(
        (element) => element.type == "en",
        orElse: () => LanguageTitle(),
      );
      
      if (enTitle.title != null && enTitle.title!.isNotEmpty) {
        return enTitle.title!;
      }
    } catch (e) {
      // Fall through to first available
    }
    
    // Last resort: return first available title
    if (name.isNotEmpty && name.first.title != null && name.first.title!.isNotEmpty) {
      return name.first.title!;
    }
    
    return '';
  }

  static String localizationPrivacyPolicy(List<LanguagePrivacyPolicy>? name) {
    if (name!.firstWhere((element) => element.type == Constant.getLanguage().code).privacyPolicy!.isNotEmpty) {
      return name.firstWhere((element) => element.type == Constant.getLanguage().code).privacyPolicy!;
    } else {
      return name.firstWhere((element) => element.type == "en").privacyPolicy.toString();
    }
  }

  static String localizationTermsCondition(List<LanguageTermsCondition>? name) {
    if (name!.firstWhere((element) => element.type == Constant.getLanguage().code).termsAndConditions!.isNotEmpty) {
      return name.firstWhere((element) => element.type == Constant.getLanguage().code).termsAndConditions!;
    } else {
      return name.firstWhere((element) => element.type == "en").termsAndConditions.toString();
    }
  }

  static Future<void> makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  static bool? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return false;
    }
    String trimmedValue = value.trim();
    String pattern = r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
    RegExp regex = RegExp(pattern);
    if (!regex.hasMatch(trimmedValue)) {
      return false;
    } else {
      return true;
    }
  }

  static bool isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int crossings = 0;
    for (int i = 0; i < polygon.length; i++) {
      int next = (i + 1) % polygon.length;
      if (polygon[i].latitude <= point.latitude && polygon[next].latitude > point.latitude || polygon[i].latitude > point.latitude && polygon[next].latitude <= point.latitude) {
        double edgeLong = polygon[next].longitude - polygon[i].longitude;
        double edgeLat = polygon[next].latitude - polygon[i].latitude;
        double interpol = (point.latitude - polygon[i].latitude) / edgeLat;
        if (point.longitude < polygon[i].longitude + interpol * edgeLong) {
          crossings++;
        }
      }
    }
    print("=====isPointInPolygon=${(crossings % 2 != 0)}");
    return (crossings % 2 != 0);
  }

  static Future<MapModel?> getDurationDistance(LatLng departureLatLong, LatLng destinationLatLong) async {
    String url = 'https://maps.googleapis.com/maps/api/distancematrix/json';
    http.Response restaurantToCustomerTime = await http.get(Uri.parse('$url?units=metric&origins=${departureLatLong.latitude},'
        '${departureLatLong.longitude}&destinations=${destinationLatLong.latitude},${destinationLatLong.longitude}&key=${Constant.mapAPIKey}'));

    log(restaurantToCustomerTime.body.toString());
    MapModel mapModel = MapModel.fromJson(jsonDecode(restaurantToCustomerTime.body));

    if (mapModel.status == 'OK' && mapModel.rows!.first.elements!.first.status == "OK") {
      return mapModel;
    } else {
      ShowToastDialog.showToast(mapModel.errorMessage);
    }
    return null;
  }

  static Future<Map<String, dynamic>> getDurationOsmDistance(LatLng departureLatLong, LatLng destinationLatLong) async {
    String url = 'http://router.project-osrm.org/route/v1/driving';
    String coordinates = '${departureLatLong.longitude},${departureLatLong.latitude};${destinationLatLong.longitude},${destinationLatLong.latitude}';

    http.Response response = await http.get(Uri.parse('$url/$coordinates?overview=false&steps=false'));

    log(response.body.toString());

    return jsonDecode(response.body);
  }

  static double amountCalculate(String amount, String distance) {
    double finalAmount = 0.0;
    log("------->");
    log(amount);
    log(distance);
    finalAmount = double.parse(amount) * double.parse(distance);
    return finalAmount;
  }

  static String getUuid() {
    return const Uuid().v4();
  }

  String formatTimestamp(dynamic timestamp) {
    var format = DateFormat('dd-MM-yyyy hh:mm aa'); // <- use skeleton here
    DateTime dateTime = timestamp is DateTime ? timestamp : (timestamp is Map ? DateTime.parse(timestamp['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000).toIso8601String() : timestamp.toString()) : DateTime.now());
    return format.format(dateTime);
  }

  static String dateAndTimeFormatTimestamp(dynamic timestamp) {
    var format = DateFormat('dd MMM yyyy hh:mm aa'); // <- use skeleton here
    DateTime dateTime = timestamp is DateTime ? timestamp : (timestamp is Map ? DateTime.parse(timestamp['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000).toIso8601String() : timestamp.toString()) : DateTime.now());
    return format.format(dateTime);
  }

  static String dateFormatTimestamp(dynamic timestamp) {
    var format = DateFormat('dd MMM yyyy'); // <- use skeleton here
    DateTime dateTime = timestamp is DateTime ? timestamp : (timestamp is Map ? DateTime.parse(timestamp['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000).toIso8601String() : timestamp.toString()) : DateTime.now());
    return format.format(dateTime);
  }

  double calculateTax({String? amount, TaxModel? taxModel}) {
    double taxAmount = 0.0;
    if (taxModel != null && taxModel.enable == true) {
      if (taxModel.type == "fix") {
        taxAmount = double.parse(taxModel.tax.toString());
      } else {
        taxAmount = (double.parse(amount.toString()) * double.parse(taxModel.tax!.toString())) / 100;
      }
    }
    return taxAmount;
  }

  static String amountShow({required String? amount}) {
    if (amount == null || amount.isEmpty) {
      return "0.00";
    }
    try {
      final parsedAmount = double.tryParse(amount.toString()) ?? 0.0;
      if (Constant.currencyModel!.symbolAtRight == true) {
        return "${parsedAmount.toStringAsFixed(Constant.currencyModel!.decimalDigits!)} ${Constant.currencyModel!.symbol.toString()}";
      } else {
        return "${Constant.currencyModel!.symbol.toString()} ${parsedAmount.toStringAsFixed(Constant.currencyModel!.decimalDigits!)}";
      }
    } catch (e) {
      return "0.00";
    }
  }

  static double calculateOrderAdminCommission({String? amount, AdminCommission? adminCommission}) {
    double taxAmount = 0.0;
    if (adminCommission != null) {
      if (adminCommission.type == "fix") {
        taxAmount = double.parse(adminCommission.amount.toString());
      } else {
        taxAmount = (double.parse(amount.toString()) * double.parse(adminCommission.amount!.toString())) / 100;
      }
    }
    return taxAmount;
  }

  static String calculateReview({required String? reviewCount, required String? reviewSum}) {
    if (reviewCount == "0.0" && reviewSum == "0.0") {
      return "0.0";
    }
    return (double.parse(reviewSum.toString()) / double.parse(reviewCount.toString())).toStringAsFixed(Constant.currencyModel!.decimalDigits!);
  }

  static bool IsNegative(double number) {
    return number < 0;
  }

  static LanguageModel getLanguage() {
    try {
      final String user = Preferences.getString(Preferences.languageCodeKey);
      if (user.isEmpty) {
        // Return default language (English) if no preference is set
        return LanguageModel(code: 'en', name: 'English', id: null);
      }
      
      // Try to parse JSON
      try {
        Map<String, dynamic> userMap = jsonDecode(user);
        return LanguageModel.fromJson(userMap);
      } catch (e) {
        // If JSON parsing fails, return default language
        debugPrint('⚠️ [Constant] Failed to parse language preference: $e');
        return LanguageModel(code: 'en', name: 'English', id: null);
      }
    } catch (e) {
      // If any error occurs, return default language
      debugPrint('⚠️ [Constant] Error getting language: $e');
      return LanguageModel(code: 'en', name: 'English', id: null);
    }
  }

  static String getReferralCode() {
    var rng = math.Random();
    return (rng.nextInt(900000) + 100000).toString();
  }

  bool hasValidUrl(String value) {
    String pattern = r'(http|https)://[\w-]+(\.[\w-]+)+([\w.,@?^=%&amp;:/~+#-]*[\w@?^=%&amp;/~+#-])?';
    RegExp regExp = RegExp(pattern);
    if (value.isEmpty) {
      return false;
    } else if (!regExp.hasMatch(value)) {
      return false;
    }
    return true;
  }

  static Future<String> uploadUserImageToFireStorage(File image, String filePath, String fileName) async {
    // TODO: Migrate to API-based file upload
    // For now, return empty string or throw error
    throw UnimplementedError('File upload should use API endpoint. Use ApiRepository().uploadFile() instead.');
  }

  Future<Url> uploadChatImageToFireStorage(File image) async {
    // TODO: Migrate to API-based file upload
    throw UnimplementedError('Chat image upload should use API endpoint. Use ApiRepository().uploadFile() instead.');
  }

  Future<ChatVideoContainer?> uploadChatVideoToFireStorage(File video) async {
    // TODO: Migrate to API-based file upload
    throw UnimplementedError('Chat video upload should use API endpoint. Use ApiRepository().uploadFile() instead.');
  }

  Future<String> uploadVideoThumbnailToFireStorage(File file) async {
    // TODO: Migrate to API-based file upload
    throw UnimplementedError('Thumbnail upload should use API endpoint. Use ApiRepository().uploadFile() instead.');
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }
}
