/// Corporate booking model matching backend API response
class CorporateBookingModel {
  final int? id;
  final int? customerId;
  final int? departmentId;
  final String? departmentName;
  final String? orderId;
  final String? status; // 'pending', 'approved', 'rejected'
  final String? approvalStatus;
  final String? approvedBy;
  final String? approvedAt;
  final String? rejectionReason;
  final String? createdAt;
  final String? updatedAt;

  CorporateBookingModel({
    this.id,
    this.customerId,
    this.departmentId,
    this.departmentName,
    this.orderId,
    this.status,
    this.approvalStatus,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
  });

  factory CorporateBookingModel.fromJson(Map<String, dynamic> json) {
    return CorporateBookingModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      customerId: json['customer_id'] is String
          ? int.tryParse(json['customer_id'])
          : json['customer_id'] as int?,
      departmentId: json['department_id'] is String
          ? int.tryParse(json['department_id'])
          : json['department_id'] as int?,
      departmentName: json['department_name'],
      orderId: json['order_id']?.toString(),
      status: json['status'],
      approvalStatus: json['approval_status'] ?? json['status'],
      approvedBy: json['approved_by']?.toString(),
      approvedAt: json['approved_at']?.toString(),
      rejectionReason: json['rejection_reason'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'department_id': departmentId,
      'department_name': departmentName,
      'order_id': orderId,
      'status': status,
      'approval_status': approvalStatus,
      'approved_by': approvedBy,
      'approved_at': approvedAt,
      'rejection_reason': rejectionReason,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

/// Corporate department model
class CorporateDepartmentModel {
  final int? id;
  final String? name;
  final String? description;
  final bool? isActive;
  final String? createdAt;

  CorporateDepartmentModel({
    this.id,
    this.name,
    this.description,
    this.isActive,
    this.createdAt,
  });

  factory CorporateDepartmentModel.fromJson(Map<String, dynamic> json) {
    return CorporateDepartmentModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      name: json['name'],
      description: json['description'],
      isActive: json['is_active'] as bool?,
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }
}










