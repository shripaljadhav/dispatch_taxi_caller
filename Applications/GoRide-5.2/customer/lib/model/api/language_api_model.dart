import 'package:customer/model/language_model.dart';

/// Language model matching backend API response
class LanguageApiModel {
  final int? id;
  final String? image;
  final String? code;
  final bool? isDeleted;
  final bool? isEnabled;
  final String? name;
  final bool? isRtl;
  final bool? isDefault;
  final String? createdAt;
  final String? updatedAt;

  LanguageApiModel({
    this.id,
    this.image,
    this.code,
    this.isDeleted,
    this.isEnabled,
    this.name,
    this.isRtl,
    this.isDefault,
    this.createdAt,
    this.updatedAt,
  });

  factory LanguageApiModel.fromJson(Map<String, dynamic> json) {
    return LanguageApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      image: json['image'] ?? '',
      code: json['code'],
      isDeleted: json['is_deleted'] ?? json['isDeleted'],
      isEnabled: json['is_enabled'] ?? json['enable'],
      name: json['name'],
      isRtl: json['is_rtl'] ?? json['isRtl'],
      isDefault: json['is_default'] ?? json['isDefault'],
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString(),
      updatedAt: json['updated_at']?.toString() ?? json['updatedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'code': code,
      'is_deleted': isDeleted,
      'is_enabled': isEnabled,
      'name': name,
      'is_rtl': isRtl,
      'is_default': isDefault,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Convert to existing LanguageModel format for compatibility
  LanguageModel toLanguageModel() {
    return LanguageModel(
      id: id?.toString(),
      image: image ?? '',
      code: code,
      isDeleted: isDeleted,
      enable: isEnabled,
      name: name,
      isRtl: isRtl,
      isDefault: isDefault,
    );
  }
}










