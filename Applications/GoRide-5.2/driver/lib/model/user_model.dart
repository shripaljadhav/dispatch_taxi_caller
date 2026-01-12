// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility

class UserModel {
  String? fullName;
  String? id;
  String? email;
  String? loginType;
  String? profilePic;
  String? fcmToken;
  String? countryCode;
  String? phoneNumber;
  String? reviewsCount;
  String? reviewsSum;
  String? walletAmount;
  bool? isActive;
  dynamic createdAt; // Can be DateTime, Timestamp, or Map

  UserModel(
      {this.fullName, this.id, this.email, this.loginType, this.profilePic, this.fcmToken, this.countryCode, this.phoneNumber, this.reviewsCount, this.reviewsSum, this.isActive, this.walletAmount,this.createdAt});

  UserModel.fromJson(Map<String, dynamic> json) {
    // Handle both camelCase and snake_case for fullName
    fullName = json['fullName']?.toString()?.trim() ?? json['full_name']?.toString()?.trim();
    // Convert id to string (can be int or string from API)
    id = json['id']?.toString();
    email = json['email']?.toString();
    loginType = json['loginType']?.toString() ?? json['login_type']?.toString();
    profilePic = json['profilePic']?.toString() ?? json['profile_pic']?.toString();
    fcmToken = json['fcmToken']?.toString() ?? json['fcm_token']?.toString();
    countryCode = json['countryCode']?.toString() ?? json['country_code']?.toString();
    phoneNumber = json['phoneNumber']?.toString() ?? json['phone_number']?.toString();
    reviewsCount = json['reviewsCount']?.toString() ?? json['reviews_count']?.toString() ?? "0.0";
    reviewsSum = json['reviewsSum']?.toString() ?? json['reviews_sum']?.toString() ?? "0.0";
    isActive = json['isActive'] is bool ? json['isActive'] : (json['isActive'] == 1 || json['isActive'] == '1' || json['is_active'] == 1 || json['is_active'] == '1');
    walletAmount = json['walletAmount']?.toString() ?? json['wallet_amount']?.toString() ?? "0";
    createdAt = json['createdAt'] ?? json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullName'] = fullName;
    data['id'] = id;
    data['email'] = email;
    data['loginType'] = loginType;
    data['profilePic'] = profilePic;
    data['fcmToken'] = fcmToken;
    data['countryCode'] = countryCode;
    data['phoneNumber'] = phoneNumber;
    data['reviewsCount'] = reviewsCount;
    data['reviewsSum'] = reviewsSum;
    data['isActive'] = isActive;
    data['walletAmount'] = walletAmount;
    data['createdAt'] = createdAt;
    return data;
  }
}
