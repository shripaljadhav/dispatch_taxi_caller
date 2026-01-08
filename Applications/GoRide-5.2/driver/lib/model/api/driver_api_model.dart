// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - not needed
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/subscription_plan_model.dart';

/// Driver model matching backend API response
class DriverApiModel {
  final int? id;
  final String? fullName;
  final String? email;
  final String? phoneNumber;
  final String? countryCode;
  final String? profilePic;
  final bool? documentVerification;
  final bool? isOnline;
  final String? serviceId;
  final String? fcmToken;
  final String? loginType;
  final String? reviewsCount;
  final String? reviewsSum;
  final String? walletAmount;
  final List<int>? zoneIds;
  final String? subscriptionTotalOrders;
  final String? subscriptionPlanId;
  final String? subscriptionExpiryDate;
  final SubscriptionPlanModel? subscriptionPlan;
  final Map<String, dynamic>? vehicleInformation;

  DriverApiModel({
    this.id,
    this.fullName,
    this.email,
    this.phoneNumber,
    this.countryCode,
    this.profilePic,
    this.documentVerification,
    this.isOnline,
    this.serviceId,
    this.fcmToken,
    this.loginType,
    this.reviewsCount,
    this.reviewsSum,
    this.walletAmount,
    this.zoneIds,
    this.subscriptionTotalOrders,
    this.subscriptionPlanId,
    this.subscriptionExpiryDate,
    this.subscriptionPlan,
    this.vehicleInformation,
  });

  factory DriverApiModel.fromJson(Map<String, dynamic> json) {
    // Parse zone_ids
    List<int>? zoneIds;
    if (json['zone_ids'] != null) {
      if (json['zone_ids'] is List) {
        zoneIds = (json['zone_ids'] as List).map((v) {
          return v is int ? v : int.tryParse(v.toString());
        }).whereType<int>().toList();
      }
    }

    // Parse subscription_plan
    SubscriptionPlanModel? subscriptionPlan;
    if (json['subscription_plan'] != null && json['subscription_plan'] is Map) {
      subscriptionPlan = SubscriptionPlanModel.fromJson(json['subscription_plan'] as Map<String, dynamic>);
    }

    return DriverApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      fullName: json['full_name'] ?? json['fullName'],
      email: json['email'],
      phoneNumber: json['phone_number'] ?? json['phoneNumber'],
      countryCode: json['country_code'] ?? json['countryCode'],
      profilePic: json['profile_pic'] ?? json['profilePic'] ?? '',
      documentVerification: json['document_verification'] ?? json['documentVerification'],
      isOnline: json['is_online'] ?? json['isOnline'],
      serviceId: json['service_id']?.toString() ?? json['serviceId']?.toString(),
      fcmToken: json['fcm_token'] ?? json['fcmToken'],
      loginType: json['login_type'] ?? json['loginType'],
      reviewsCount: json['reviews_count']?.toString() ?? json['reviewsCount']?.toString() ?? '0.0',
      reviewsSum: json['reviews_sum']?.toString() ?? json['reviewsSum']?.toString() ?? '0.0',
      walletAmount: json['wallet_amount']?.toString() ?? json['walletAmount']?.toString() ?? "0.0",
      zoneIds: zoneIds,
      subscriptionTotalOrders: json['subscription_total_orders']?.toString() ?? json['subscriptionTotalOrders']?.toString(),
      subscriptionPlanId: json['subscription_plan_id']?.toString() ?? json['subscriptionPlanId']?.toString(),
      subscriptionExpiryDate: json['subscription_expires_at']?.toString() ?? json['subscription_expiry_date']?.toString() ?? json['subscriptionExpiryDate']?.toString(),
      subscriptionPlan: subscriptionPlan,
      vehicleInformation: json['vehicle_information'] ?? json['vehicleInformation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'country_code': countryCode,
      'profile_pic': profilePic,
      'document_verification': documentVerification,
      'is_online': isOnline,
      'service_id': serviceId,
      'fcm_token': fcmToken,
      'login_type': loginType,
      'reviews_count': reviewsCount,
      'reviews_sum': reviewsSum,
      'wallet_amount': walletAmount,
      'zone_ids': zoneIds,
      'subscription_total_orders': subscriptionTotalOrders,
      'subscription_plan_id': subscriptionPlanId,
      'subscription_expiry_date': subscriptionExpiryDate,
      'subscription_plan': subscriptionPlan?.toJson(),
      'vehicle_information': vehicleInformation,
    };
  }

  /// Parse subscription expiry date from API response
  /// API returns datetime string, convert to DateTime
  static dynamic _parseSubscriptionExpiryDate(dynamic dateValue) {
    if (dateValue == null) return null;
    
    try {
      DateTime? dateTime;
      
      if (dateValue is String) {
        // Try parsing ISO 8601 format or MySQL datetime format
        dateTime = DateTime.tryParse(dateValue);
        if (dateTime == null) {
          // Try MySQL datetime format: "2026-01-05 12:00:00"
          final parts = dateValue.split(' ');
          if (parts.length == 2) {
            final dateParts = parts[0].split('-');
            final timeParts = parts[1].split(':');
            if (dateParts.length == 3 && timeParts.length == 3) {
              dateTime = DateTime(
                int.parse(dateParts[0]),
                int.parse(dateParts[1]),
                int.parse(dateParts[2]),
                int.parse(timeParts[0]),
                int.parse(timeParts[1]),
                int.parse(timeParts[2].split('.')[0]), // Remove microseconds if present
              );
            }
          }
        }
      } else if (dateValue is int) {
        // Unix timestamp in seconds
        dateTime = DateTime.fromMillisecondsSinceEpoch(dateValue * 1000);
      } else if (dateValue is DateTime) {
        // Already a DateTime
        return dateValue;
      }
      
      if (dateTime != null) {
        return dateTime;
      }
    } catch (e) {
      // If parsing fails, return null
    }
    
    return null;
  }

  /// Convert to existing DriverUserModel format for compatibility
  /// Note: Some fields like location, position, rotation require Firebase-specific types
  DriverUserModel toDriverUserModel() {
    return DriverUserModel(
      id: id?.toString(),
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      countryCode: countryCode,
      profilePic: profilePic ?? '',
      documentVerification: documentVerification,
      isOnline: isOnline,
      serviceId: serviceId,
      fcmToken: fcmToken,
      loginType: loginType,
      reviewsCount: reviewsCount ?? '0.0',
      reviewsSum: reviewsSum ?? '0.0',
      walletAmount: walletAmount ?? "0.0",
      zoneIds: zoneIds?.map((id) => id.toString()).toList(),
      subscriptionTotalOrders: subscriptionTotalOrders,
      subscriptionPlanId: subscriptionPlanId,
      subscriptionExpiryDate: subscriptionExpiryDate != null 
          ? _parseSubscriptionExpiryDate(subscriptionExpiryDate)
          : null,
      subscriptionPlan: subscriptionPlan,
      vehicleInformation: vehicleInformation != null
          ? VehicleInformation.fromJson(vehicleInformation!)
          : null,
      location: null, // Location requires Firebase GeoPoint
      position: null, // Position requires Firebase GeoPoint
      rotation: null,
      createdAt: null, // Timestamp conversion would require Firebase Timestamp
    );
  }
}

