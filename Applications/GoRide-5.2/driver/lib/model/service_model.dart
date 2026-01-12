import 'dart:convert';
import 'package:driver/model/admin_commission.dart';
import 'package:driver/model/language_title.dart';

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
    enable = json['enable'] is bool ? json['enable'] : (json['enable'] == 1 || json['enable'] == '1' || json['enable'] == true || json['is_enabled'] == true || json['is_enabled'] == 1 || json['is_enabled'] == '1');
    offerRate = json['offerRate'] is bool ? json['offerRate'] : (json['offerRate'] == 1 || json['offerRate'] == '1' || json['offerRate'] == true || json['offer_rate'] == 1 || json['offer_rate'] == '1' || json['offer_rate'] == true);
    id = json['id']?.toString();
    acCharge = json['acCharge'] ?? '0.0';
    nonAcCharge = json['nonAcCharge'] ?? '0.0';
    basicFare = json['basicFare'] ??  '0.0';
    basicFareCharge = json['basicFareCharge'] ?? '0.0';
    holdingMinute = json['holdingMinute'] ?? '0.0';
    holdingMinuteCharge = json['holdingMinuteCharge'] ?? '0.0';
    endNightTime = json['endNightTime'];
    startNightTime = json['startNightTime'];
    nightCharge = json['nightCharge'] ?? '0.0';
    perMinuteCharge = json['perMinuteCharge'] ?? '0';
    kmCharge = json['kmCharge'];
    intercityType = json['intercityType'];
    isAcNonAc = json['isAcNonAc'];
    adminCommission = json['adminCommission'] != null ? AdminCommission.fromJson(json['adminCommission']) : AdminCommission(isEnabled: true, amount: "", type: "");
    
    // Parse title - handle title_translations JSON string, title object, or title list
    dynamic titleData = json['title_translations'] ?? json['title'];
    if (titleData != null) {
      title = <LanguageTitle>[];
      
      // Handle JSON string (from API)
      if (titleData is String) {
        try {
          final decoded = jsonDecode(titleData);
          if (decoded is Map) {
            // Convert Map to List format
            (decoded as Map).forEach((key, value) {
              title!.add(LanguageTitle.fromJson({
                'title': value.toString(),
                'type': key.toString(),
              }));
            });
          } else if (decoded is List) {
            // Handle List format
            for (var v in decoded) {
              if (v is Map) {
                title!.add(LanguageTitle.fromJson(v as Map<String, dynamic>));
              }
            }
          }
        } catch (e) {
          // If JSON decode fails, treat as plain string
          title = [LanguageTitle(type: 'en', title: titleData)];
        }
      } else if (titleData is Map) {
        // Convert Map to List format
        (titleData as Map).forEach((key, value) {
          title!.add(LanguageTitle.fromJson({
            'title': value.toString(),
            'type': key.toString(),
          }));
        });
      } else if (titleData is List) {
        // Handle List format
        for (var v in titleData) {
          if (v is Map) {
            title!.add(LanguageTitle.fromJson(v as Map<String, dynamic>));
          }
        }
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
