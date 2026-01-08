// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using LatLng instead of GeoPoint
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
    if (json['area'] != null) {
      area = <LatLng>[];
      json['area'].forEach((v) {
        if (v is LatLng) {
          area!.add(v);
        } else if (v is Map) {
          final lat = (v['latitude'] ?? v['lat'] ?? v['_latitude'] ?? 0.0);
          final lng = (v['longitude'] ?? v['lng'] ?? v['_longitude'] ?? 0.0);
          final latDouble = lat is double ? lat : (lat is String ? double.tryParse(lat) : (lat is int ? lat.toDouble() : 0.0)) ?? 0.0;
          final lngDouble = lng is double ? lng : (lng is String ? double.tryParse(lng) : (lng is int ? lng.toDouble() : 0.0)) ?? 0.0;
          area!.add(LatLng(latDouble, lngDouble));
        } else if (v is List && v.length >= 2) {
          area!.add(LatLng((v[0] is double ? v[0] : double.tryParse(v[0].toString()) ?? 0.0), (v[1] is double ? v[1] : double.tryParse(v[1].toString()) ?? 0.0)));
        }
      });
    }

    if (json['name'] != null) {
      name = <LanguageName>[];
      json['name'].forEach((v) {
        name!.add(LanguageName.fromJson(v));
      });
    }

    publish = json['publish'];
    latitude = json['latitude'];
    id = json['id'];
    longitude = json['longitude'];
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
