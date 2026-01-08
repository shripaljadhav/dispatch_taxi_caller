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
    enable = json['enable'] is bool ? json['enable'] : (json['enable'] == 1 || json['enable'] == '1' || json['enable'] == true);
    offerRate = json['offerRate'] is bool ? json['offerRate'] : (json['offerRate'] == 1 || json['offerRate'] == '1' || json['offerRate'] == true);
    id = json['id']?.toString();
    acCharge = json['acCharge']?.toString();
    nonAcCharge = json['nonAcCharge']?.toString();
    basicFare = json['basicFare']?.toString();
    basicFareCharge = json['basicFareCharge']?.toString();
    holdingMinute = json['holdingMinute']?.toString();
    holdingMinuteCharge = json['holdingMinuteCharge']?.toString();
    endNightTime = json['endNightTime']?.toString();
    startNightTime = json['startNightTime']?.toString();
    nightCharge = json['nightCharge']?.toString();
    perMinuteCharge = json['perMinuteCharge']?.toString();
    kmCharge = json['kmCharge']?.toString();
    intercityType = json['intercityType'] is bool ? json['intercityType'] : (json['intercityType'] == 1 || json['intercityType'] == '1' || json['intercityType'] == true);
    isAcNonAc = json['isAcNonAc'] is bool ? json['isAcNonAc'] : (json['isAcNonAc'] == 1 || json['isAcNonAc'] == '1' || json['isAcNonAc'] == true);
    adminCommission = json['adminCommission'] != null
        ? AdminCommission.fromJson(json['adminCommission'])
        : AdminCommission(isEnabled: true, amount: "", type: "");
    if (json['title'] != null) {
      title = <LanguageTitle>[];
      // Handle both Map format {"en": "Standard"} and List format [{"type": "en", "title": "Standard"}]
      if (json['title'] is Map) {
        // Convert Map to List format
        (json['title'] as Map).forEach((key, value) {
          title!.add(LanguageTitle.fromJson({
            'type': key.toString(),
            'title': value.toString(),
          }));
        });
      } else if (json['title'] is List) {
        // Handle List format
        (json['title'] as List).forEach((v) {
          title!.add(LanguageTitle.fromJson(v));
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
