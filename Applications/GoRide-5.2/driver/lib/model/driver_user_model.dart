// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility
import 'package:driver/model/driver_rules_model.dart';
import 'package:driver/model/language_name.dart';
import 'package:driver/model/order/location_lat_lng.dart';
import 'package:driver/model/order/positions.dart';
import 'package:driver/model/subscription_plan_model.dart';

class DriverUserModel {
  String? phoneNumber;
  String? loginType;
  String? countryCode;
  String? profilePic;
  bool? documentVerification;
  String? fullName;
  bool? isOnline;
  String? id;
  String? serviceId;
  String? fcmToken;
  String? email;
  VehicleInformation? vehicleInformation;
  String? reviewsCount;
  String? reviewsSum;
  String? walletAmount;
  LocationLatLng? location;
  double? rotation;
  Positions? position;
  dynamic createdAt; // Can be DateTime, Timestamp, or Map
  List<dynamic>? zoneIds;
  String? subscriptionTotalOrders;
  String? subscriptionPlanId;
  dynamic subscriptionExpiryDate; // Can be DateTime, Timestamp, or Map
  SubscriptionPlanModel? subscriptionPlan;

  DriverUserModel(
      {this.phoneNumber,
      this.loginType,
      this.countryCode,
      this.profilePic,
      this.documentVerification,
      this.fullName,
      this.isOnline,
      this.id,
      this.serviceId,
      this.fcmToken,
      this.email,
      this.location,
      this.vehicleInformation,
      this.reviewsCount,
      this.reviewsSum,
      this.rotation,
      this.position,
      this.walletAmount,
      this.createdAt,
      this.zoneIds,
      this.subscriptionTotalOrders,
      this.subscriptionPlanId,
      this.subscriptionExpiryDate,
      this.subscriptionPlan});

  DriverUserModel.fromJson(Map<String, dynamic> json) {
    // Convert all String? fields to handle int/String/bool types from API
    phoneNumber = json['phoneNumber']?.toString();
    loginType = json['loginType']?.toString();
    countryCode = json['countryCode']?.toString();
    profilePic = json['profilePic']?.toString() ?? '';
    documentVerification = json['documentVerification'] is bool 
        ? json['documentVerification'] 
        : (json['documentVerification'] == 1 || json['documentVerification'] == '1' || json['documentVerification'] == true);
    fullName = json['fullName']?.toString();
    isOnline = json['isOnline'] is bool 
        ? json['isOnline'] 
        : (json['isOnline'] == 1 || json['isOnline'] == '1' || json['isOnline'] == true);
    id = json['id']?.toString();
    serviceId = json['serviceId']?.toString();
    fcmToken = json['fcmToken']?.toString();
    email = json['email']?.toString();
    vehicleInformation = json['vehicleInformation'] != null
        ? VehicleInformation.fromJson(json['vehicleInformation'] as Map<String, dynamic>)
        : null;
    reviewsCount = json['reviewsCount']?.toString() ?? '0.0';
    reviewsSum = json['reviewsSum']?.toString() ?? '0.0';
    rotation = json['rotation'] is double 
        ? json['rotation'] 
        : (json['rotation'] is int 
            ? json['rotation'].toDouble() 
            : (json['rotation'] is String 
                ? double.tryParse(json['rotation']) 
                : null));
    walletAmount = json['walletAmount']?.toString() ?? "0.0";
    location = json['location'] != null
        ? LocationLatLng.fromJson(json['location'] as Map<String, dynamic>)
        : null;
    position =
        json['position'] != null ? Positions.fromJson(json['position'] as Map<String, dynamic>) : null;
    createdAt = json['createdAt'];
    zoneIds = json['zoneIds'];
    subscriptionTotalOrders = json['subscriptionTotalOrders']?.toString();
    subscriptionPlanId = json['subscriptionPlanId']?.toString();
    subscriptionExpiryDate = json['subscriptionExpiryDate'];
    subscriptionPlan = json['subscription_plan'] != null
        ? SubscriptionPlanModel.fromJson(json['subscription_plan'] as Map<String, dynamic>)
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    // Backend expects snake_case for these fields
    data['phone_number'] = phoneNumber;
    data['country_code'] = countryCode;
    data['full_name'] = fullName;
    data['email'] = email;
    data['profile_pic'] = profilePic;
    data['fcm_token'] = fcmToken;
    // Keep camelCase for other fields that might be used elsewhere
    data['phoneNumber'] = phoneNumber;
    data['loginType'] = loginType;
    data['countryCode'] = countryCode;
    data['profilePic'] = profilePic;
    data['documentVerification'] = documentVerification;
    data['fullName'] = fullName;
    data['isOnline'] = isOnline;
    data['id'] = id;
    data['serviceId'] = serviceId;
    data['fcmToken'] = fcmToken;
    data['email'] = email;
    data['rotation'] = rotation;
    data['createdAt'] = createdAt;
    if (vehicleInformation != null) {
      data['vehicleInformation'] = vehicleInformation!.toJson();
    }
    if (location != null) {
      data['location'] = location!.toJson();
    }
    data['reviewsCount'] = reviewsCount;
    data['reviewsSum'] = reviewsSum;
    data['walletAmount'] = walletAmount;
    data['zoneIds'] = zoneIds;
    if (position != null) {
      data['position'] = position!.toJson();
    }
    data['subscriptionTotalOrders'] = subscriptionTotalOrders;
    data['subscriptionPlanId'] = subscriptionPlanId;
    data['subscriptionExpiryDate'] = subscriptionExpiryDate;
    data['subscription_plan'] = subscriptionPlan?.toJson();
    return data;
  }
}

class VehicleInformation {
  List<LanguageName>? vehicleType;
  String? vehicleTypeId;
  dynamic registrationDate; // Can be DateTime, Timestamp, or Map
  String? vehicleColor;
  String? vehicleNumber;
  String? acPerKmRate;
  String? nonAcPerKmRate;
  String? perKmRate;
  String? seats;
  List<DriverRulesModel>? driverRules;

  VehicleInformation(
      {this.vehicleType,
      this.vehicleTypeId,
      this.registrationDate,
      this.vehicleColor,
      this.vehicleNumber,
      this.acPerKmRate,
      this.nonAcPerKmRate,
      this.perKmRate,
      this.seats,
      this.driverRules});

  VehicleInformation.fromJson(Map<String, dynamic> json) {
    // Handle vehicleType - it can be an array (from Firestore with proper structure) 
    // or an integer (which is actually vehicle_type_id)
    if (json['vehicleType'] != null) {
      if (json['vehicleType'] is List) {
        // It's an array of LanguageName objects
        vehicleType = <LanguageName>[];
        (json['vehicleType'] as List).forEach((v) {
          vehicleType!.add(LanguageName.fromJson(v));
        });
      } else if (json['vehicleType'] is int || json['vehicleType'] is String) {
        // It's an integer or string (vehicle_type_id), not an array
        // Don't try to iterate over it, just set vehicleTypeId if not already set
        if (json['vehicleTypeId'] == null) {
          vehicleTypeId = json['vehicleType'].toString();
        }
        vehicleType = null; // Set to null since we don't have the full LanguageName array
      }
    }
    vehicleTypeId = json['vehicleTypeId'] ?? vehicleTypeId;
    registrationDate = json['registrationDate'];
    vehicleColor = json['vehicleColor'];
    vehicleNumber = json['vehicleNumber'];
    acPerKmRate = json['acPerKmRate'];
    nonAcPerKmRate = json['nonAcPerKmRate'];
    perKmRate = json['perKmRate'];
    seats = json['seats'];
    if (json['driverRules'] != null) {
      if (json['driverRules'] is List) {
        driverRules = <DriverRulesModel>[];
        (json['driverRules'] as List).forEach((v) {
          driverRules!.add(DriverRulesModel.fromJson(v));
        });
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (vehicleType != null) {
      data['vehicleType'] = vehicleType!.map((v) => v.toJson()).toList();
    }
    data['vehicleTypeId'] = vehicleTypeId;
    data['registrationDate'] = registrationDate;
    data['vehicleColor'] = vehicleColor;
    data['vehicleNumber'] = vehicleNumber;
    data['acPerKmRate'] = acPerKmRate;
    data['nonAcPerKmRate'] = nonAcPerKmRate;
    data['perKmRate'] = perKmRate;
    data['seats'] = seats;
    if (driverRules != null) {
      data['driverRules'] = driverRules!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
