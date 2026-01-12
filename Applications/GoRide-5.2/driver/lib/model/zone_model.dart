// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using LatLng instead of GeoPoint
import 'dart:convert';
import 'package:driver/model/language_name.dart';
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
            // Handle API format: {"lat": 19.076, "lng": 72.8777}
            final lat = (v['latitude'] ?? v['lat'] ?? v['_latitude'] ?? 0.0);
            final lng = (v['longitude'] ?? v['lng'] ?? v['_longitude'] ?? 0.0);
            final latDouble = lat is double ? lat : (lat is String ? double.tryParse(lat) : (lat is int ? lat.toDouble() : 0.0)) ?? 0.0;
            final lngDouble = lng is double ? lng : (lng is String ? double.tryParse(lng) : (lng is int ? lng.toDouble() : 0.0)) ?? 0.0;
            area!.add(LatLng(latDouble, lngDouble));
          } else if (v is List && v.length >= 2) {
            area!.add(LatLng((v[0] is double ? v[0] : double.tryParse(v[0].toString()) ?? 0.0), (v[1] is double ? v[1] : double.tryParse(v[1].toString()) ?? 0.0)));
          }
        }
      }
    }

    // Parse name - handle name_translations JSON string, name object, or name list
    dynamic nameData = json['name_translations'] ?? json['name'];
    if (nameData != null) {
      name = <LanguageName>[];
      
      // Handle JSON string (from API)
      if (nameData is String) {
        try {
          final decoded = jsonDecode(nameData);
          if (decoded is Map) {
            // Convert Map to List format
            (decoded as Map).forEach((key, value) {
              name!.add(LanguageName.fromJson({
                'name': value.toString(),
                'type': key.toString(),
              }));
            });
          } else if (decoded is List) {
            // Handle List format
            for (var v in decoded) {
              if (v is Map) {
                name!.add(LanguageName.fromJson(v as Map<String, dynamic>));
              }
            }
          }
        } catch (e) {
          // If JSON decode fails, treat as plain string
          name = [LanguageName(name: nameData, type: 'en')];
        }
      } else if (nameData is Map) {
        // Convert Map to List format
        (nameData as Map).forEach((key, value) {
          name!.add(LanguageName.fromJson({
            'name': value.toString(),
            'type': key.toString(),
          }));
        });
      } else if (nameData is List) {
        // Handle List format
        for (var v in nameData) {
          if (v is Map) {
            name!.add(LanguageName.fromJson(v as Map<String, dynamic>));
          }
        }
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
