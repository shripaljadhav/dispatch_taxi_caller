import 'package:customer/model/user_model.dart';

/// User/Customer model matching backend API response
class UserApiModel {
  final int? id;
  final String? fullName;
  final String? email;
  final String? loginType;
  final String? profilePic;
  final String? fcmToken;
  final String? countryCode;
  final String? phoneNumber;
  final String? reviewsCount;
  final String? reviewsSum;
  final String? walletAmount;
  final bool? isActive;
  final bool? isVerified;
  final String? createdAt;

  UserApiModel({
    this.id,
    this.fullName,
    this.email,
    this.loginType,
    this.profilePic,
    this.fcmToken,
    this.countryCode,
    this.phoneNumber,
    this.reviewsCount,
    this.reviewsSum,
    this.walletAmount,
    this.isActive,
    this.isVerified,
    this.createdAt,
  });

  factory UserApiModel.fromJson(Map<String, dynamic> json) {
    return UserApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      fullName: json['full_name'] ?? json['fullName'],
      email: json['email'],
      loginType: json['login_type'] ?? json['loginType'],
      profilePic: json['profile_pic'] ?? json['profilePic'],
      fcmToken: json['fcm_token'] ?? json['fcmToken'],
      countryCode: json['country_code'] ?? json['countryCode'],
      phoneNumber: json['phone_number'] ?? json['phoneNumber'],
      reviewsCount: json['reviews_count']?.toString() ?? json['reviewsCount']?.toString() ?? "0.0",
      reviewsSum: json['reviews_sum']?.toString() ?? json['reviewsSum']?.toString() ?? "0.0",
      walletAmount: json['wallet_amount']?.toString() ?? json['walletAmount']?.toString() ?? "0",
      isActive: json['is_active'] ?? json['isActive'],
      isVerified: json['is_verified'] ?? json['isVerified'],
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'login_type': loginType,
      'profile_pic': profilePic,
      'fcm_token': fcmToken,
      'country_code': countryCode,
      'phone_number': phoneNumber,
      'reviews_count': reviewsCount,
      'reviews_sum': reviewsSum,
      'wallet_amount': walletAmount,
      'is_active': isActive,
      'is_verified': isVerified,
      'created_at': createdAt,
    };
  }

  /// Convert to existing UserModel format for compatibility
  UserModel toUserModel() {
    return UserModel(
      id: id?.toString() ?? '',
      fullName: fullName ?? '',
      email: email ?? '',
      loginType: loginType ?? '',
      profilePic: profilePic ?? '',
      fcmToken: fcmToken ?? '',
      countryCode: countryCode ?? '',
      phoneNumber: phoneNumber ?? '',
      reviewsCount: reviewsCount ?? "0.0",
      reviewsSum: reviewsSum ?? "0.0",
      walletAmount: walletAmount ?? "0",
      isActive: isActive ?? false,
      createdAt: null, // Timestamp conversion would require Firebase Timestamp
    );
  }
}






