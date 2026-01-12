import 'package:customer/model/wallet_transaction_model.dart';

/// Wallet transaction model matching backend API response
class WalletTransactionApiModel {
  final int? id;
  final String? amount;
  final String? userId;
  final String? transactionId;
  final String? paymentType;
  final String? note;
  final String? orderType;
  final String? userType;
  final String? createdAt;

  WalletTransactionApiModel({
    this.id,
    this.amount,
    this.userId,
    this.transactionId,
    this.paymentType,
    this.note,
    this.orderType,
    this.userType,
    this.createdAt,
  });

  factory WalletTransactionApiModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      amount: json['amount']?.toString() ?? json['amount'],
      userId: json['user_id']?.toString() ?? json['userId']?.toString(),
      transactionId: json['transaction_id']?.toString() ?? json['transactionId']?.toString(),
      paymentType: json['payment_type'] ?? json['paymentType'],
      note: json['note'],
      orderType: json['order_type'] ?? json['orderType'],
      userType: json['user_type'] ?? json['userType'],
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'user_id': userId,
      'transaction_id': transactionId,
      'payment_type': paymentType,
      'note': note,
      'order_type': orderType,
      'user_type': userType,
      'created_at': createdAt,
    };
  }

  /// Convert to existing WalletTransactionModel format for compatibility
  WalletTransactionModel toWalletTransactionModel() {
    return WalletTransactionModel(
      id: id?.toString(),
      amount: amount,
      userId: userId,
      transactionId: transactionId,
      paymentType: paymentType,
      note: note,
      orderType: orderType,
      userType: userType,
      createdDate: null, // Timestamp conversion would require Firebase Timestamp
    );
  }
}










