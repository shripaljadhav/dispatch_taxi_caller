/// Driver Document model matching backend API response
class DriverDocumentApiModel {
  final int? id;
  final int? documentId;
  final String? documentNumber;
  final String? frontImage;
  final String? backImage;
  final String? expireAt;
  final bool? verified;
  final String? status;
  final String? documentName;
  final String? documentTitle;
  final int? daysUntilExpiry;
  final bool? isExpired;

  DriverDocumentApiModel({
    this.id,
    this.documentId,
    this.documentNumber,
    this.frontImage,
    this.backImage,
    this.expireAt,
    this.verified,
    this.status,
    this.documentName,
    this.documentTitle,
    this.daysUntilExpiry,
    this.isExpired,
  });

  factory DriverDocumentApiModel.fromJson(Map<String, dynamic> json) {
    return DriverDocumentApiModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      documentId: json['document_id'] is String
          ? int.tryParse(json['document_id'])
          : json['document_id'] as int?,
      documentNumber: json['document_number'],
      frontImage: json['front_image'],
      backImage: json['back_image'],
      expireAt: json['expire_at'],
      verified: json['verified'] as bool? ?? false,
      status: json['status'],
      documentName: json['document_name'],
      documentTitle: json['document_title'],
      daysUntilExpiry: json['days_until_expiry'] as int?,
      isExpired: json['is_expired'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'document_number': documentNumber,
      'front_image': frontImage,
      'back_image': backImage,
      'expire_at': expireAt,
      'verified': verified,
      'status': status,
      'document_name': documentName,
      'document_title': documentTitle,
      'days_until_expiry': daysUntilExpiry,
      'is_expired': isExpired,
    };
  }

  /// Convert to API request format for uploading
  Map<String, dynamic> toApiRequest() {
    return {
      'document_id': documentId,
      'document_number': documentNumber,
      'front_image': frontImage,
      if (backImage != null && backImage!.isNotEmpty) 'back_image': backImage,
      if (expireAt != null && expireAt!.isNotEmpty) 'expire_at': expireAt,
    };
  }
}










