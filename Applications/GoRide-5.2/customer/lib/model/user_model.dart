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
    fullName = json['fullName']?.toString();
    id = json['id']?.toString(); // Convert int to String if needed
    email = json['email']?.toString();
    loginType = json['loginType']?.toString();
    profilePic = json['profilePic']?.toString();
    fcmToken = json['fcmToken']?.toString();
    countryCode = json['countryCode']?.toString();
    phoneNumber = json['phoneNumber']?.toString();
    reviewsCount = json['reviewsCount']?.toString() ?? "0.0";
    reviewsSum = json['reviewsSum']?.toString() ?? "0.0";
    isActive = json['isActive'] is bool ? json['isActive'] : (json['isActive'] == 1 || json['isActive'] == '1' || json['isActive'] == true);
    walletAmount = json['walletAmount']?.toString() ?? "0";
    createdAt = json['createdAt'];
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
    // Convert DateTime to ISO8601 string for JSON encoding
    if (createdAt is DateTime) {
      data['createdAt'] = (createdAt as DateTime).toIso8601String();
    } else {
      data['createdAt'] = createdAt;
    }
    return data;
  }
}
