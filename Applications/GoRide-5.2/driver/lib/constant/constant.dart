import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using DateTime instead
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/ChatVideoContainer.dart';
import 'package:driver/model/admin_commission.dart';
import 'package:driver/model/conversation_model.dart';
import 'package:driver/model/currency_model.dart';
import 'package:driver/model/language_description.dart';
import 'package:driver/model/language_model.dart';
import 'package:driver/model/language_name.dart';
import 'package:driver/model/language_privacy_policy.dart';
import 'package:driver/model/language_terms_condition.dart';
import 'package:driver/model/language_title.dart';
import 'package:driver/model/map_model.dart' as mapModels;
import 'package:driver/model/order/location_lat_lng.dart';
import 'package:driver/model/tax_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/utils/Preferences.dart';
// import 'package:firebase_storage/firebase_storage.dart'; // Removed - file uploads will use API
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

class Constant {
  static const String phoneLoginType = "phone";
  static const String googleLoginType = "google";
  static const String appleLoginType = "apple";
  static LocationLatLng? currentLocation;

  static String mapAPIKey = "";
  static String senderId = '';
  static String jsonNotificationFileURL = '';
  static String radius = "";
  static String distanceType = "";
  static String minimumAmountToWithdrawal = "0.0";
  static String minimumDepositToRideAccept = "0.0";
  static List<LanguageTermsCondition> termsAndConditions = [];
  static List<LanguagePrivacyPolicy> privacyPolicy = [];
  static String? supportURL = "";
  static String appVersion = "";
  static String regionCode = "";
  static String regionCountry = "";
  static bool isVerifyDocument = false;
  static bool biddingEnabled = true; // Default to enabled for backward compatibility
  static bool isSubscriptionModelApplied = false;
  static AdminCommission? adminCommission;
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


  static String mapType = "google";
  static String selectedMapType = 'osm';
  static String driverLocationUpdate = "10";

  static CurrencyModel? currencyModel;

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

  static String? referralAmount = "0";

  static const globalUrl = "https://drogenidesoftwares.com/dispatch/admin/";

  static const userPlaceHolder =
      "https://firebasestorage.googleapis.com/v0/b/goride-1a752.appspot.com/o/placeholderImages%2Fuser-placeholder.jpeg?alt=media&token=34a73d67-ba1d-4fe4-a29f-271d3e3ca115";

  static Widget loader(BuildContext context) {
    // final themeChange = Provider.of<DarkThemeProvider>(context);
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

  static String localizationTitle(List<LanguageTitle>? name) {
    if (name == null || name.isEmpty) {
      return "Service"; // Default fallback
    }
    
    try {
      // Try to find title in current language
      final currentLangTitle = name.firstWhere(
        (element) => element.type == Constant.getLanguage().code && element.title != null && element.title!.isNotEmpty,
        orElse: () => LanguageTitle(),
      );
      
      if (currentLangTitle.title != null && currentLangTitle.title!.isNotEmpty) {
        return currentLangTitle.title!;
      }
      
      // Fallback to English
      final englishTitle = name.firstWhere(
        (element) => element.type == "en" && element.title != null && element.title!.isNotEmpty,
        orElse: () => LanguageTitle(),
      );
      
      if (englishTitle.title != null && englishTitle.title!.isNotEmpty) {
        return englishTitle.title!;
      }
      
      // Fallback to first available title
      final firstTitle = name.firstWhere(
        (element) => element.title != null && element.title!.isNotEmpty,
        orElse: () => LanguageTitle(),
      );
      
      if (firstTitle.title != null && firstTitle.title!.isNotEmpty) {
        return firstTitle.title!;
      }
    } catch (e) {
      // If any error occurs, return default
    }
    
    return "Service"; // Final fallback
  }

  static String localizationDescription(List<LanguageDescription>? name) {
    if (name == null || name.isEmpty) {
      return '';
    }
    try {
      final currentLang = Constant.getLanguage().code ?? 'en';
      final currentLangItem = name.firstWhere(
        (element) => element.type == currentLang && element.description != null && element.description!.isNotEmpty,
        orElse: () => LanguageDescription(),
      );
      if (currentLangItem.description != null && currentLangItem.description!.isNotEmpty) {
        return currentLangItem.description!;
      }
      // Fallback to English
      final englishItem = name.firstWhere(
        (element) => element.type == 'en' && element.description != null && element.description!.isNotEmpty,
        orElse: () => LanguageDescription(),
      );
      if (englishItem.description != null && englishItem.description!.isNotEmpty) {
        return englishItem.description!;
      }
      // Final fallback: return first available description
      final firstItem = name.firstWhere(
        (element) => element.description != null && element.description!.isNotEmpty,
        orElse: () => LanguageDescription(),
      );
      return firstItem.description ?? '';
    } catch (e) {
      return '';
    }
  }

  static String timestampToDateTime(dynamic timestamp) {
    DateTime dateTime = timestamp is DateTime ? timestamp : (timestamp is Map ? DateTime.parse(timestamp['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000).toIso8601String() : timestamp.toString()) : DateTime.now());
    return DateFormat('MMM dd,yyyy hh:mm aa').format(dateTime);
  }

  static Widget showEmptyView({required String message}) {
    return Center(
      child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red,fontWeight: FontWeight.w600, fontSize: 18)),
    );
  }

  static Future<void> makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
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

  static Future<mapModels.MapModel?> getDurationDistance(LatLng departureLatLong, LatLng destinationLatLong) async {
    String url = 'https://maps.googleapis.com/maps/api/distancematrix/json';
    http.Response restaurantToCustomerTime = await http.get(Uri.parse('$url?units=metric&origins=${departureLatLong.latitude},'
        '${departureLatLong.longitude}&destinations=${destinationLatLong.latitude},${destinationLatLong.longitude}&key=${Constant.mapAPIKey}'));
    mapModels.MapModel mapModel = mapModels.MapModel.fromJson(jsonDecode(restaurantToCustomerTime.body));

    if (mapModel.status == 'OK' && mapModel.rows!.first.elements!.first.status == "OK") {
      return mapModel;
    } else {
      ShowToastDialog.showToast(mapModel.errorMessage);
    }
    return null;
  }

  static double amountCalculate(String amount, String distance) {
    double finalAmount = 0.0;
    finalAmount = double.parse(amount) * double.parse(distance);
    return finalAmount;
  }

  static bool? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return false;
    }
    String trimmedValue = value.trim();
    String pattern =
        r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
    RegExp regex = RegExp(pattern);
    if (!regex.hasMatch(trimmedValue)) {
      return false;
    } else {
      return true;
    }
  }

  static Future<String> uploadUserImageToFireStorage(File image, String filePath, String fileName) async {
    // TODO: Migrate to API-based file upload
    throw UnimplementedError('File upload should use API endpoint. Use ApiRepository().uploadFile() instead.');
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

  static Future<DateTime?> selectFetureDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2200),
      builder: (context, child) {
        final themeChange = Provider.of<DarkThemeProvider>(context);
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary,
            colorScheme: ColorScheme.light(primary: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary),
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null) {
      return pickedDate;
    }
    return null;
  }

  static Future<DateTime?> selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        final themeChange = Provider.of<DarkThemeProvider>(context);
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary,
            colorScheme: ColorScheme.light(primary: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary),
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null) {
      return pickedDate;
    }
    return null;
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

  static double calculateAdminCommission({String? amount, AdminCommission? adminCommission}) {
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

  String formatTimestamp(dynamic timestamp) {
    var format = DateFormat('dd-MM-yyyy hh:mm aa'); // <- use skeleton here
    DateTime dateTime = timestamp is DateTime ? timestamp : (timestamp is Map ? DateTime.parse(timestamp['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000).toIso8601String() : timestamp.toString()) : DateTime.now());
    return format.format(dateTime);
  }

  static String getUuid() {
    return const Uuid().v4();
  }

  static String dateFormatTimestamp(dynamic timestamp) {
    var format = DateFormat('dd MMM yyyy'); // <- use skeleton here
    DateTime dateTime = timestamp is DateTime ? timestamp : (timestamp is Map ? DateTime.parse(timestamp['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000).toIso8601String() : timestamp.toString()) : DateTime.now());
    return format.format(dateTime);
  }

  static String dateAndTimeFormatTimestamp(dynamic timestamp) {
    var format = DateFormat('dd MMM yyyy hh:mm aa'); // <- use skeleton here
    DateTime dateTime = timestamp is DateTime ? timestamp : (timestamp is Map ? DateTime.parse(timestamp['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000).toIso8601String() : timestamp.toString()) : DateTime.now());
    return format.format(dateTime);
  }

  static bool IsNegative(double number) {
    return number < 0;
  }

  static String calculateReview({required String? reviewCount, required String? reviewSum}) {
    // Handle null or empty values
    if (reviewCount == null || reviewCount.isEmpty || reviewCount == "null" || reviewCount == "0.0") {
      return "0.0";
    }
    if (reviewSum == null || reviewSum.isEmpty || reviewSum == "null" || reviewSum == "0.0") {
      return "0.0";
    }

    try {
      final count = double.tryParse(reviewCount) ?? 0.0;
      final sum = double.tryParse(reviewSum) ?? 0.0;
      
      if (count <= 0) {
        return "0.0";
      }
      
      final rating = sum / count;
      final decimalDigits = Constant.currencyModel?.decimalDigits ?? 1;
      return rating.toStringAsFixed(decimalDigits);
    } catch (e) {
      return "0.0";
    }
  }

  static String amountShow({required String? amount}) {
    final double amountValue = double.tryParse(amount ?? '0') ?? 0.0;
    
    // CRITICAL FIX: Handle null currencyModel (can happen when notification arrives before initialization)
    if (Constant.currencyModel == null) {
      // Fallback to default USD formatting
      return "\$ ${amountValue.toStringAsFixed(2)}";
    }
    
    if (Constant.currencyModel!.symbolAtRight == true) {
      return "${amountValue.toStringAsFixed(Constant.currencyModel!.decimalDigits!)} ${Constant.currencyModel!.symbol.toString()}";
    } else {
      return "${Constant.currencyModel!.symbol.toString()} ${amountValue.toStringAsFixed(Constant.currencyModel!.decimalDigits!)}";
    }
  }

  static LanguageModel getLanguage() {
    try {
      final String user = Preferences.getString(Preferences.languageCodeKey);
      if (user.isEmpty) {
        return LanguageModel(code: 'en', name: 'English', id: null);
      }
      Map<String, dynamic> userMap = jsonDecode(user);
      return LanguageModel.fromJson(userMap);
    } catch (e) {
      // Return default English language if parsing fails
      return LanguageModel(code: 'en', name: 'English', id: null);
    }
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

  dynamic addDayInTimestamp({required String? days, required dynamic date}) {
    if (days?.isNotEmpty == true && days != '0') {
      DateTime dateTime = date is DateTime ? date : (date is Map ? DateTime.parse(date['_seconds'] != null ? DateTime.fromMillisecondsSinceEpoch(date['_seconds'] * 1000).toIso8601String() : date.toString()) : DateTime.now());
      DateTime newDateTime = dateTime.add(Duration(days: int.parse(days!)));
      return newDateTime;
    } else {
      return null;
    }
  }

}
extension StringExtension on String {
  String capitalizeString() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}

