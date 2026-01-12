/// Expiring Document model matching backend API response
class ExpiringDocumentModel {
  final int? id;
  final int? documentId;
  final String? documentNumber;
  final String? expireAt;
  final int? daysUntilExpiry;
  final String? status;
  final bool? verified;
  final String? severity;
  final bool? isExpired;

  ExpiringDocumentModel({
    this.id,
    this.documentId,
    this.documentNumber,
    this.expireAt,
    this.daysUntilExpiry,
    this.status,
    this.verified,
    this.severity,
    this.isExpired,
  });

  factory ExpiringDocumentModel.fromJson(Map<String, dynamic> json) {
    return ExpiringDocumentModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      documentId: json['document_id'] is String
          ? int.tryParse(json['document_id'])
          : json['document_id'] as int?,
      documentNumber: json['document_number'],
      expireAt: json['expire_at'],
      daysUntilExpiry: json['days_until_expiry'] as int?,
      status: json['status'],
      verified: json['verified'] as bool?,
      severity: json['severity'],
      isExpired: json['is_expired'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'document_number': documentNumber,
      'expire_at': expireAt,
      'days_until_expiry': daysUntilExpiry,
      'status': status,
      'verified': verified,
      'severity': severity,
      'is_expired': isExpired,
    };
  }
}










