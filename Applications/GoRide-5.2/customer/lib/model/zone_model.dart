// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using LatLng instead of GeoPoint
import 'package:customer/model/language_name.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ZoneModel {
  List<LatLng>? area;
  bool? publish;
  double? latitude;
  List<LanguageName>? name;
  String? id;
  double? longitude;

  ZoneModel({this.area, this.publish, this.latitude, this.name, this.id, this.longitude});

  ZoneModel.fromJson(Map<String, dynamic> json) {
    if (json['area'] != null || json['coordinates'] != null) {
      area = <LatLng>[];
      final coordsList = json['coordinates'] ?? json['area'];
      if (coordsList is List) {
        for (var v in coordsList) {
          if (v is LatLng) {
            area!.add(v);
          } else if (v is Map) {
            // Handle API format: {"__datatype__": "geopoint", "value": {"_latitude": 84.49, "_longitude": -73.06}}
            if (v['value'] != null && v['value'] is Map) {
              final value = v['value'] as Map;
              final lat = (value['_latitude'] ?? value['latitude'] ?? value['lat'] ?? 0.0);
              final lng = (value['_longitude'] ?? value['longitude'] ?? value['lng'] ?? 0.0);
              final latDouble = lat is double ? lat : (lat is String ? double.tryParse(lat) : (lat is int ? lat.toDouble() : 0.0)) ?? 0.0;
              final lngDouble = lng is double ? lng : (lng is String ? double.tryParse(lng) : (lng is int ? lng.toDouble() : 0.0)) ?? 0.0;
              area!.add(LatLng(latDouble, lngDouble));
            } else if (v['latitude'] != null || v['lat'] != null) {
              // Handle simple format: {"latitude": 84.49, "longitude": -73.06}
              final lat = (v['latitude'] ?? v['lat'] ?? 0.0);
              final lng = (v['longitude'] ?? v['lng'] ?? v['lon'] ?? 0.0);
              final latDouble = lat is double ? lat : (lat is String ? double.tryParse(lat) : (lat is int ? lat.toDouble() : 0.0)) ?? 0.0;
              final lngDouble = lng is double ? lng : (lng is String ? double.tryParse(lng) : (lng is int ? lng.toDouble() : 0.0)) ?? 0.0;
              area!.add(LatLng(latDouble, lngDouble));
            }
          }
        }
      }
    }

    if (json['name'] != null) {
      name = <LanguageName>[];
      // Handle both Map format {"en": "Worldwide"} and List format [{"name": "Worldwide", "type": "en"}]
      if (json['name'] is Map) {
        // Convert Map to List format
        (json['name'] as Map).forEach((key, value) {
          name!.add(LanguageName.fromJson({
            'name': value.toString(),
            'type': key.toString(),
          }));
        });
      } else if (json['name'] is List) {
        // Handle List format
        (json['name'] as List).forEach((v) {
          name!.add(LanguageName.fromJson(v));
        });
      }
    }

    publish = json['publish'] is bool ? json['publish'] : (json['publish'] == 1 || json['publish'] == '1' || json['publish'] == true || json['is_published'] == true);
    latitude = json['latitude'] is double ? json['latitude'] : (json['latitude'] is String ? double.tryParse(json['latitude']) : (json['latitude'] is int ? json['latitude'].toDouble() : json['center_latitude'] != null ? (json['center_latitude'] is String ? double.tryParse(json['center_latitude']) : json['center_latitude'] is double ? json['center_latitude'] : null) : null));
    id = json['id']?.toString();
    longitude = json['longitude'] is double ? json['longitude'] : (json['longitude'] is String ? double.tryParse(json['longitude']) : (json['longitude'] is int ? json['longitude'].toDouble() : json['center_longitude'] != null ? (json['center_longitude'] is String ? double.tryParse(json['center_longitude']) : json['center_longitude'] is double ? json['center_longitude'] : null) : null));
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (area != null) {
      data['area'] = area!.map((v) => v).toList();
    }
    if (name != null) {
      data['name'] = name!.map((v) => v.toJson()).toList();
    }
    data['publish'] = publish;
    data['latitude'] = latitude;
    data['id'] = id;
    data['longitude'] = longitude;
    return data;
  }
}
