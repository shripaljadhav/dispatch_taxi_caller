import 'dart:convert';
import 'package:driver/model/language_name.dart';

class VehicleTypeModel {
  bool? enable;
  List<LanguageName>? name;
  String? id;

  VehicleTypeModel({this.enable, this.name, this.id});

  VehicleTypeModel.fromJson(Map<String, dynamic> json) {
    enable = json['enable'] is bool ? json['enable'] : (json['enable'] == 1 || json['enable'] == '1' || json['enable'] == true || json['is_enabled'] == true || json['is_enabled'] == 1 || json['is_enabled'] == '1');
    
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
    
    id = json['id']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['enable'] = enable;
    if (name != null) {
      data['name'] = name!.map((v) => v.toJson()).toList();
    }
    data['id'] = id;
    return data;
  }
}
