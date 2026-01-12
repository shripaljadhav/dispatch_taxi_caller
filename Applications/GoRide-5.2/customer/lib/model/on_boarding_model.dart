import 'dart:convert';
import 'package:customer/model/language_description.dart';
import 'package:customer/model/language_title.dart';

class OnBoardingModel {
  String? image;
  List<LanguageDescription>? description;
  String? id;
  List<LanguageTitle>? title;

  OnBoardingModel({this.image, this.description, this.id, this.title});

  OnBoardingModel.fromJson(Map<String, dynamic> json) {
    image = json['image'];
    id = json['id']?.toString();
    
    // Parse title - handle both Map and List formats
    dynamic titleData = json['title_translations'] ?? json['title'];
    title = _parseTitle(titleData, json);
    
    // Parse description - handle both Map and List formats
    dynamic descriptionData = json['description_translations'] ?? json['description'];
    description = _parseDescription(descriptionData, json);
  }

  List<LanguageTitle>? _parseTitle(dynamic titleData, Map<String, dynamic> json) {
    if (titleData == null) {
      // Fallback: if we have a simple title string, use it
      final simpleTitle = json['title'];
      if (simpleTitle != null && simpleTitle is String) {
        return [LanguageTitle(type: 'en', title: simpleTitle)];
      }
      return null;
    }

    // Handle string JSON (if backend returns JSON string)
    if (titleData is String) {
      try {
        final decoded = jsonDecode(titleData);
        if (decoded is Map) {
          titleData = decoded;
        } else if (decoded is List) {
          titleData = decoded;
        }
      } catch (e) {
        // If JSON decode fails, treat as plain string
        return [LanguageTitle(type: 'en', title: titleData)];
      }
    }
    
    if (titleData is List) {
      final result = <LanguageTitle>[];
      for (var v in titleData) {
        if (v is Map) {
          result.add(LanguageTitle.fromJson(v as Map<String, dynamic>));
        } else {
          result.add(LanguageTitle(type: 'en', title: v.toString()));
        }
      }
      return result;
    } else if (titleData is Map) {
      final result = <LanguageTitle>[];
      final titleMap = titleData as Map;
      for (var key in titleMap.keys) {
        final value = titleMap[key];
        result.add(LanguageTitle(type: key.toString(), title: value.toString()));
      }
      return result;
    }
    
    // Final fallback
    final simpleTitle = json['title'];
    if (simpleTitle != null && simpleTitle is String) {
      return [LanguageTitle(type: 'en', title: simpleTitle)];
    }
    return null;
  }

  List<LanguageDescription>? _parseDescription(dynamic descriptionData, Map<String, dynamic> json) {
    if (descriptionData == null) {
      // Fallback: if we have a simple description string, use it
      final simpleDescription = json['description'];
      if (simpleDescription != null && simpleDescription is String) {
        return [LanguageDescription(type: 'en', description: simpleDescription)];
      }
      return null;
    }

    // Handle string JSON (if backend returns JSON string)
    if (descriptionData is String) {
      try {
        final decoded = jsonDecode(descriptionData);
        if (decoded is Map) {
          descriptionData = decoded;
        } else if (decoded is List) {
          descriptionData = decoded;
        }
      } catch (e) {
        // If JSON decode fails, treat as plain string
        return [LanguageDescription(type: 'en', description: descriptionData)];
      }
    }
    
    if (descriptionData is List) {
      final result = <LanguageDescription>[];
      for (var v in descriptionData) {
        if (v is Map) {
          result.add(LanguageDescription.fromJson(v as Map<String, dynamic>));
        } else {
          result.add(LanguageDescription(type: 'en', description: v.toString()));
        }
      }
      return result;
    } else if (descriptionData is Map) {
      final result = <LanguageDescription>[];
      final descMap = descriptionData as Map;
      for (var key in descMap.keys) {
        final value = descMap[key];
        result.add(LanguageDescription(type: key.toString(), description: value.toString()));
      }
      return result;
    }
    
    // Final fallback
    final simpleDescription = json['description'];
    if (simpleDescription != null && simpleDescription is String) {
      return [LanguageDescription(type: 'en', description: simpleDescription)];
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['image'] = image;
    if (description != null) {
      data['description'] = description!.map((v) => v.toJson()).toList();
    }
    data['id'] = id;
    if (title != null) {
      data['title'] = title!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
