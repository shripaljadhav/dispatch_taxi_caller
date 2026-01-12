class ReferralModel {
  String? referralCode;
  String? referralBy;
  String? id;
  String? referralAmount;

  ReferralModel({this.referralCode, this.referralBy, this.id, this.referralAmount});

  ReferralModel.fromJson(Map<String, dynamic> json) {
    referralCode = json['referralCode'];
    referralBy = json['referralBy'];
    id = json['id'];
    referralAmount = json['referralAmount']?.toString() ?? json['total_earnings']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['referralCode'] = referralCode;
    data['referralBy'] = referralBy;
    data['id'] = id;
    data['referralAmount'] = referralAmount;
    return data;
  }
}
