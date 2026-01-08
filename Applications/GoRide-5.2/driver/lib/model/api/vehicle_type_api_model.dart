import 'package:driver/model/language_name.dart';
import 'package:driver/model/vehicle_type_model.dart';

/// Vehicle type model matching backend API response
class VehicleTypeApiModel {
  final int? id;
  final String? firebaseId;
  final String? name; // Simple name string from backend
  final dynamic nameTranslations; // Raw translations data
  final List<LanguageName>? nameList; // Parsed name list
  final bool? isEnabled;
  final String? description;
  final int? seats;
  final String? image;
  final String? vehicleCategory;

  VehicleTypeApiModel({
    this.id,
    this.firebaseId,
    this.name,
    this.nameTranslations,
    this.nameList,
    this.isEnabled,
    this.description,
    this.seats,
    this.image,
    this.vehicleCategory,
  });

  factory VehicleTypeApiModel.fromJson(Map<String, dynamic> json) {
    // Parse name_translations
    List<LanguageName>? nameList;
    dynamic nameTranslations = json['name_translations'] ?? json['name'];
    
    if (nameTranslations != null) {
      if (nameTranslations is List) {
        nameList = nameTranslations
            .map((v) => LanguageName.fromJson(v))
            .toList()
            .cast<LanguageName>();
      } else if (nameTranslations is Map) {
        // Convert key-value format to list format
        nameList = nameTranslations.entries.map((entry) {
          return LanguageName(type: entry.key.toString(), name: entry.value.toString());
        }).toList();
      }
    }

    return VehicleTypeApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      firebaseId: json['firebase_id']?.toString(),
      name: json['name'] is String ? json['name'] : null,
      nameTranslations: nameTranslations,
      nameList: nameList,
      isEnabled: json['is_enabled'] ?? json['enable'],
      description: json['description'],
      seats: json['seats'] is int ? json['seats'] : (json['seats'] != null ? int.tryParse(json['seats'].toString()) : null),
      image: json['image'],
      vehicleCategory: json['vehicle_category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firebase_id': firebaseId,
      'name': name,
      'name_translations': nameTranslations,
      'is_enabled': isEnabled,
      'description': description,
      'seats': seats,
      'image': image,
      'vehicle_category': vehicleCategory,
    };
  }

  /// Convert to existing VehicleTypeModel format for compatibility
  /// Stores integer ID as string in id field for API calls
  VehicleTypeModel toVehicleTypeModel() {
    return VehicleTypeModel(
      id: id?.toString(), // Store integer ID as string for API compatibility
      name: nameList, // Use parsed name list
      enable: isEnabled,
    );
  }
  
  /// Get the integer ID for API calls
  int? get integerId => id;
}

