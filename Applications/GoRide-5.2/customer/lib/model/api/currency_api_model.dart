import 'package:customer/model/currency_model.dart';

/// Currency model matching backend API response
class CurrencyApiModel {
  final int? id;
  final String? symbol;
  final String? code;
  final bool? isEnabled;
  final bool? symbolAtRight;
  final String? name;
  final int? decimalDigits;
  final String? createdAt;
  final String? updatedAt;

  CurrencyApiModel({
    this.id,
    this.symbol,
    this.code,
    this.isEnabled,
    this.symbolAtRight,
    this.name,
    this.decimalDigits,
    this.createdAt,
    this.updatedAt,
  });

  factory CurrencyApiModel.fromJson(Map<String, dynamic> json) {
    return CurrencyApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      symbol: json['symbol'],
      code: json['code'],
      isEnabled: json['is_enabled'] ?? json['enable'],
      symbolAtRight: json['symbol_at_right'] ?? json['symbolAtRight'],
      name: json['name'],
      decimalDigits: json['decimal_digits'] != null 
          ? (json['decimal_digits'] is int 
              ? json['decimal_digits'] 
              : int.tryParse(json['decimal_digits'].toString()) ?? 2)
          : (json['decimalDigits'] != null 
              ? (json['decimalDigits'] is int 
                  ? json['decimalDigits'] 
                  : int.tryParse(json['decimalDigits'].toString()) ?? 2)
              : 2),
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString(),
      updatedAt: json['updated_at']?.toString() ?? json['updatedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'code': code,
      'is_enabled': isEnabled,
      'symbol_at_right': symbolAtRight,
      'name': name,
      'decimal_digits': decimalDigits,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Convert to existing CurrencyModel format for compatibility
  CurrencyModel toCurrencyModel() {
    return CurrencyModel(
      id: id?.toString(),
      symbol: symbol,
      code: code,
      enable: isEnabled,
      symbolAtRight: symbolAtRight,
      name: name,
      decimalDigits: decimalDigits ?? 2,
      createdAt: null, // Timestamp conversion would require Firebase Timestamp
      updatedAt: null, // Timestamp conversion would require Firebase Timestamp
    );
  }
}










