/// Emergency Contact model matching backend API response
class EmergencyContactModel {
  final int? id;
  final int? customerId;
  final String? name;
  final String? phoneNumber;
  final String? countryCode;
  final String? relationship;
  final bool? isPrimary;
  final String? createdAt;
  final String? updatedAt;

  EmergencyContactModel({
    this.id,
    this.customerId,
    this.name,
    this.phoneNumber,
    this.countryCode,
    this.relationship,
    this.isPrimary,
    this.createdAt,
    this.updatedAt,
  });

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      customerId: json['customer_id'] is String
          ? int.tryParse(json['customer_id'])
          : json['customer_id'] as int?,
      name: json['name'],
      phoneNumber: json['phone_number'],
      countryCode: json['country_code'] ?? '+1',
      relationship: json['relationship'],
      isPrimary: json['is_primary'] as bool? ?? false,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'name': name,
      'phone_number': phoneNumber,
      'country_code': countryCode,
      'relationship': relationship,
      'is_primary': isPrimary,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Convert to API request format for saving/updating
  Map<String, dynamic> toApiRequest() {
    return {
      'name': name,
      'phone_number': phoneNumber,
      'country_code': countryCode,
      'relationship': relationship,
      'is_primary': isPrimary ?? false,
    };
  }

  String get fullPhoneNumber => '${countryCode ?? '+1'}$phoneNumber';
}










