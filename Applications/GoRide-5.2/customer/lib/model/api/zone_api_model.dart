import 'package:customer/model/language_name.dart';
import 'package:customer/model/zone_model.dart';

/// Zone model matching backend API response
class ZoneApiModel {
  final int? id;
  final String? name; // Simple name string from backend
  final dynamic nameTranslations; // Raw translations data
  final List<LanguageName>? nameList; // Parsed name list
  final bool? isPublished;
  final bool? isActive;
  final double? latitude;
  final double? longitude;
  final List<Map<String, double>>? area; // Array of {lat, lng} objects

  ZoneApiModel({
    this.id,
    this.name,
    this.nameTranslations,
    this.nameList,
    this.isPublished,
    this.isActive,
    this.latitude,
    this.longitude,
    this.area,
  });

  factory ZoneApiModel.fromJson(Map<String, dynamic> json) {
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

    // Parse area (array of coordinates)
    List<Map<String, double>>? area;
    if (json['area'] != null) {
      if (json['area'] is List) {
        area = (json['area'] as List).map<Map<String, double>>((v) {
          if (v is Map) {
            return {
              'latitude': ((v['latitude'] ?? v['lat'] ?? 0.0) as num).toDouble(),
              'longitude': ((v['longitude'] ?? v['lng'] ?? v['lon'] ?? 0.0) as num).toDouble(),
            };
          }
          return {'latitude': 0.0, 'longitude': 0.0};
        }).toList();
      }
    }

    return ZoneApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      name: json['name'] is String ? json['name'] : null,
      nameTranslations: nameTranslations,
      nameList: nameList,
      isPublished: json['is_published'] ?? json['publish'],
      isActive: json['is_active'],
      latitude: json['latitude']?.toDouble() ?? (json['lat']?.toDouble()),
      longitude: json['longitude']?.toDouble() ?? (json['lng']?.toDouble() ?? json['lon']?.toDouble()),
      area: area,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_translations': nameTranslations,
      'is_published': isPublished,
      'is_active': isActive,
      'latitude': latitude,
      'longitude': longitude,
      'area': area,
    };
  }

  /// Convert to existing ZoneModel format for compatibility
  /// Note: ZoneModel uses GeoPoint which is Firebase-specific
  /// This conversion may not be perfect, but provides basic compatibility
  ZoneModel toZoneModel() {
    // Note: GeoPoint conversion is complex, so we'll just set basic fields
    return ZoneModel(
      id: id?.toString(),
      name: nameList,
      publish: isPublished,
      latitude: latitude,
      longitude: longitude,
      area: null, // GeoPoint conversion would require Firebase GeoPoint
    );
  }
}

