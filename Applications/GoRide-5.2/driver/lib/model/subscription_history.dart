// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility
import 'package:driver/model/subscription_plan_model.dart';

class SubscriptionHistoryModel {
  String? id;
  String? userId;
  dynamic expiryDate; // Can be DateTime, Timestamp, or Map
  dynamic createdAt; // Can be DateTime, Timestamp, or Map
  SubscriptionPlanModel? subscriptionPlan;
  String? paymentType;

  SubscriptionHistoryModel({
    this.id,
    this.userId,
    this.expiryDate,
    this.createdAt,
    this.subscriptionPlan,
    this.paymentType,
  });

  factory SubscriptionHistoryModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistoryModel(
      id: json['id'],
      userId: json['user_id'],
      expiryDate: json['expiry_date'],
      createdAt: json['createdAt'],
      subscriptionPlan: json['subscription_plan'] != null ? SubscriptionPlanModel.fromJson(json['subscription_plan']) : null,
      paymentType: json['payment_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'expiry_date': expiryDate,
      'createdAt': createdAt,
      'subscription_plan': subscriptionPlan?.toJson(),
      'payment_type': paymentType.toString(),
    };
  }
}
