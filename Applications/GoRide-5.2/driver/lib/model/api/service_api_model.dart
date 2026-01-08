import 'package:driver/model/admin_commission.dart';
import 'package:driver/model/language_title.dart';
import 'package:driver/model/service_model.dart';

/// Service model matching backend API response
class ServiceApiModel {
  final int? id;
  final String? image;
  final bool? isEnabled;
  final bool? isActive;
  final bool? offerRate;
  final bool? isIntercity;
  final bool? isAcNonAc;
  final String? acCharge;
  final String? nonAcCharge;
  final String? basicFare;
  final String? basicFareCharge;
  final String? holdingMinute;
  final String? holdingMinuteCharge;
  final String? endNightTime;
  final String? startNightTime;
  final String? nightCharge;
  final String? perMinuteCharge;
  final String? perKmCharge;
  final String? title; // Simple title string from backend
  final dynamic titleTranslations; // Raw translations data
  final List<LanguageTitle>? titleList; // Parsed title list
  final AdminCommission? adminCommission;
  final AdminCommission? adminCommissionData;

  ServiceApiModel({
    this.id,
    this.image,
    this.isEnabled,
    this.isActive,
    this.offerRate,
    this.isIntercity,
    this.isAcNonAc,
    this.acCharge,
    this.nonAcCharge,
    this.basicFare,
    this.basicFareCharge,
    this.holdingMinute,
    this.holdingMinuteCharge,
    this.endNightTime,
    this.startNightTime,
    this.nightCharge,
    this.perMinuteCharge,
    this.perKmCharge,
    this.title,
    this.titleTranslations,
    this.titleList,
    this.adminCommission,
    this.adminCommissionData,
  });

  factory ServiceApiModel.fromJson(Map<String, dynamic> json) {
    // Parse title_translations
    List<LanguageTitle>? titleList;
    dynamic titleTranslations = json['title_translations'] ?? json['title'];
    
    if (titleTranslations != null) {
      if (titleTranslations is List) {
        titleList = titleTranslations
            .map((v) => LanguageTitle.fromJson(v))
            .toList()
            .cast<LanguageTitle>();
      } else if (titleTranslations is Map) {
        // Convert key-value format to list format
        titleList = titleTranslations.entries.map((entry) {
          return LanguageTitle(type: entry.key.toString(), title: entry.value.toString());
        }).toList();
      }
    }

    // Parse admin commission
    AdminCommission? adminCommission;
    final adminCommData = json['admin_commission_data'] ?? json['admin_commission'];
    if (adminCommData != null) {
      if (adminCommData is Map) {
        adminCommission = AdminCommission.fromJson(adminCommData as Map<String, dynamic>);
      }
    }

    return ServiceApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      image: json['image'],
      isEnabled: json['is_enabled'] ?? json['enable'],
      isActive: json['is_active'],
      offerRate: json['offer_rate'] ?? json['offerRate'],
      isIntercity: json['is_intercity'] ?? json['intercity_type'] ?? json['intercityType'],
      isAcNonAc: json['is_ac_non_ac'] ?? json['isAcNonAc'],
      acCharge: json['ac_charge']?.toString() ?? json['acCharge']?.toString(),
      nonAcCharge: json['non_ac_charge']?.toString() ?? json['nonAcCharge']?.toString(),
      basicFare: json['basic_fare']?.toString() ?? json['basicFare']?.toString(),
      basicFareCharge: json['basic_fare_charge']?.toString() ?? json['basicFareCharge']?.toString(),
      holdingMinute: json['holding_minute']?.toString() ?? json['holdingMinute']?.toString(),
      holdingMinuteCharge: json['holding_minute_charge']?.toString() ?? json['holdingMinuteCharge']?.toString(),
      endNightTime: json['end_night_time']?.toString() ?? json['endNightTime']?.toString(),
      startNightTime: json['start_night_time']?.toString() ?? json['startNightTime']?.toString(),
      nightCharge: json['night_charge']?.toString() ?? json['nightCharge']?.toString(),
      perMinuteCharge: json['per_minute_charge']?.toString() ?? json['perMinuteCharge']?.toString(),
      perKmCharge: json['per_km_charge']?.toString() ?? json['kmCharge']?.toString(),
      title: json['title'] is String ? json['title'] : null,
      titleTranslations: titleTranslations,
      titleList: titleList,
      adminCommission: adminCommission,
      adminCommissionData: adminCommission,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'is_enabled': isEnabled,
      'is_active': isActive,
      'offer_rate': offerRate,
      'is_intercity': isIntercity,
      'is_ac_non_ac': isAcNonAc,
      'ac_charge': acCharge,
      'non_ac_charge': nonAcCharge,
      'basic_fare': basicFare,
      'basic_fare_charge': basicFareCharge,
      'holding_minute': holdingMinute,
      'holding_minute_charge': holdingMinuteCharge,
      'end_night_time': endNightTime,
      'start_night_time': startNightTime,
      'night_charge': nightCharge,
      'per_minute_charge': perMinuteCharge,
      'per_km_charge': perKmCharge,
      'title': title,
      'title_translations': titleTranslations,
      'admin_commission_data': adminCommissionData?.toJson(),
    };
  }

  /// Convert to existing ServiceModel format for compatibility
  ServiceModel toServiceModel() {
    // Ensure titleList is populated - if null, create from simple title string
    List<LanguageTitle>? finalTitleList = titleList;
    if (finalTitleList == null || finalTitleList.isEmpty) {
      if (title != null && title!.isNotEmpty) {
        // Create a LanguageTitle from the simple title string
        finalTitleList = [LanguageTitle(type: 'en', title: title!)];
      }
    }
    
    return ServiceModel(
      id: id?.toString(),
      image: image,
      enable: isEnabled,
      offerRate: offerRate,
      intercityType: isIntercity,
      isAcNonAc: isAcNonAc,
      acCharge: acCharge,
      nonAcCharge: nonAcCharge,
      basicFare: basicFare,
      basicFareCharge: basicFareCharge,
      holdingMinute: holdingMinute,
      holdingMinuteCharge: holdingMinuteCharge,
      endNightTime: endNightTime,
      startNightTime: startNightTime,
      nightCharge: nightCharge,
      perMinuteCharge: perMinuteCharge,
      kmCharge: perKmCharge,
      title: finalTitleList,
      adminCommission: adminCommission ?? AdminCommission(isEnabled: true, amount: "", type: ""),
    );
  }
}

