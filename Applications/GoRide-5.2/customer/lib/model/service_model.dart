import 'dart:convert';
import 'package:customer/model/admin_commission.dart';
import 'package:customer/model/language_title.dart';

class ServiceModel {
  String? image;
  bool? enable;
  bool? offerRate;
  bool? intercityType;
  bool? isAcNonAc;
  String? id;
  String? acCharge;
  String? nonAcCharge;
  String? basicFare;
  String? basicFareCharge;
  String? holdingMinute;
  String? holdingMinuteCharge;
  String? endNightTime;
  String? startNightTime;
  String? nightCharge;
  String? perMinuteCharge;
  List<LanguageTitle>? title;
  String? kmCharge;
  AdminCommission? adminCommission;

  ServiceModel(
      {this.image,
      this.enable,
      this.intercityType,
      this.isAcNonAc,
      this.offerRate,
      this.id,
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
      this.title,
      this.kmCharge,
      this.adminCommission});

  ServiceModel.fromJson(Map<String, dynamic> json) {
    image = json['image']?.toString();
    // Handle both camelCase and snake_case for enable
    enable = json['is_enabled'] is bool ? json['is_enabled'] : 
             (json['enable'] is bool ? json['enable'] : 
              (json['is_enabled'] == 1 || json['is_enabled'] == '1' || json['is_enabled'] == true || 
               json['enable'] == 1 || json['enable'] == '1' || json['enable'] == true));
    offerRate = json['offer_rate'] is bool ? json['offer_rate'] : 
                (json['offerRate'] is bool ? json['offerRate'] : 
                 (json['offer_rate'] == 1 || json['offer_rate'] == '1' || json['offer_rate'] == true || 
                  json['offerRate'] == 1 || json['offerRate'] == '1' || json['offerRate'] == true));
    id = json['id']?.toString();
    // Handle both camelCase and snake_case
    acCharge = json['ac_charge']?.toString() ?? json['acCharge']?.toString();
    nonAcCharge = json['non_ac_charge']?.toString() ?? json['nonAcCharge']?.toString();
    basicFare = json['basic_fare']?.toString() ?? json['basicFare']?.toString();
    basicFareCharge = json['basic_fare_charge']?.toString() ?? json['basicFareCharge']?.toString();
    holdingMinute = json['holding_minute']?.toString() ?? json['holdingMinute']?.toString();
    holdingMinuteCharge = json['holding_minute_charge']?.toString() ?? json['holdingMinuteCharge']?.toString();
    endNightTime = json['end_night_time']?.toString() ?? json['endNightTime']?.toString();
    startNightTime = json['start_night_time']?.toString() ?? json['startNightTime']?.toString();
    nightCharge = json['night_charge']?.toString() ?? json['nightCharge']?.toString();
    perMinuteCharge = json['per_minute_charge']?.toString() ?? json['perMinuteCharge']?.toString();
    kmCharge = json['per_km_charge']?.toString() ?? json['kmCharge']?.toString();
    intercityType = json['is_intercity'] is bool ? json['is_intercity'] : 
                    (json['intercityType'] is bool ? json['intercityType'] : 
                     (json['is_intercity'] == 1 || json['is_intercity'] == '1' || json['is_intercity'] == true || 
                      json['intercityType'] == 1 || json['intercityType'] == '1' || json['intercityType'] == true));
    isAcNonAc = json['is_ac_non_ac'] is bool ? json['is_ac_non_ac'] : 
                (json['isAcNonAc'] is bool ? json['isAcNonAc'] : 
                 (json['is_ac_non_ac'] == 1 || json['is_ac_non_ac'] == '1' || json['is_ac_non_ac'] == true || 
                  json['isAcNonAc'] == 1 || json['isAcNonAc'] == '1' || json['isAcNonAc'] == true));
    adminCommission = json['adminCommission'] != null
        ? AdminCommission.fromJson(json['adminCommission'])
        : AdminCommission(isEnabled: true, amount: "", type: "");
    
    // Parse title - handle title_translations JSON string, title object, or title list
    dynamic titleData = json['title_translations'] ?? json['title'];
    if (titleData != null) {
      title = <LanguageTitle>[];
      
      // Handle JSON string (from API)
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
          title = [LanguageTitle(type: 'en', title: titleData)];
        }
      }
      
      // Handle Map format {"en": "Standard", "ar": "عادي"}
      if (titleData is Map) {
        titleData.forEach((key, value) {
          title!.add(LanguageTitle.fromJson({
            'type': key.toString(),
            'title': value.toString(),
          }));
        });
      } 
      // Handle List format [{"type": "en", "title": "Standard"}]
      else if (titleData is List) {
        titleData.forEach((v) {
          if (v is Map) {
            title!.add(LanguageTitle.fromJson(v as Map<String, dynamic>));
          }
        });
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['image'] = image;
    data['enable'] = enable;
    data['offerRate'] = offerRate;
    data['id'] = id;
    data['acCharge'] = acCharge;
    data['nonAcCharge'] = nonAcCharge;
    data['basicFare'] = basicFare;
    data['basicFareCharge'] = basicFareCharge;
    data['holdingMinute'] = holdingMinute;
    data['holdingMinuteCharge'] = holdingMinuteCharge;
    data['endNightTime'] = endNightTime;
    data['startNightTime'] = startNightTime;
    data['nightCharge'] = nightCharge;
    data['perMinuteCharge'] = perMinuteCharge;
    data['title'] = title;
    data['kmCharge'] = kmCharge;
    data['intercityType'] = intercityType;
    data['isAcNonAc'] = isAcNonAc;
    if (title != null) {
      data['title'] = title!.map((v) => v.toJson()).toList();
    }

    if (adminCommission != null) {
      data['adminCommission'] = adminCommission!.toJson();
    }
    return data;
  }
}
