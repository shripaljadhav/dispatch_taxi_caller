import 'dart:convert';

/// Scheduled Ride model matching backend API response
class ScheduledRideModel {
  final int? id;
  final int? customerId;
  final String? pickupLocation;
  final double? pickupLatitude;
  final double? pickupLongitude;
  final String? dropoffLocation;
  final double? dropoffLatitude;
  final double? dropoffLongitude;
  final String? scheduledTime; // ISO 8601 datetime string
  final String? status; // 'scheduled', 'confirmed', 'completed', 'cancelled'
  final int? orderId;
  final String? notes;
  final Map<String, dynamic>? serviceData;
  final Map<String, dynamic>? vehicleTypeData;
  final String? createdAt;
  final String? updatedAt;

  ScheduledRideModel({
    this.id,
    this.customerId,
    this.pickupLocation,
    this.pickupLatitude,
    this.pickupLongitude,
    this.dropoffLocation,
    this.dropoffLatitude,
    this.dropoffLongitude,
    this.scheduledTime,
    this.status,
    this.orderId,
    this.notes,
    this.serviceData,
    this.vehicleTypeData,
    this.createdAt,
    this.updatedAt,
  });

  factory ScheduledRideModel.fromJson(Map<String, dynamic> json) {
    return ScheduledRideModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      customerId: json['customer_id'] is String 
          ? int.tryParse(json['customer_id']) 
          : json['customer_id'] as int?,
      pickupLocation: json['pickup_location'],
      pickupLatitude: json['pickup_latitude'] is String 
          ? double.tryParse(json['pickup_latitude']) 
          : (json['pickup_latitude'] as num?)?.toDouble(),
      pickupLongitude: json['pickup_longitude'] is String 
          ? double.tryParse(json['pickup_longitude']) 
          : (json['pickup_longitude'] as num?)?.toDouble(),
      dropoffLocation: json['dropoff_location'],
      dropoffLatitude: json['dropoff_latitude'] is String 
          ? double.tryParse(json['dropoff_latitude']) 
          : (json['dropoff_latitude'] as num?)?.toDouble(),
      dropoffLongitude: json['dropoff_longitude'] is String 
          ? double.tryParse(json['dropoff_longitude']) 
          : (json['dropoff_longitude'] as num?)?.toDouble(),
      scheduledTime: json['scheduled_time']?.toString(),
      status: json['status'],
      orderId: json['order_id'] is String 
          ? int.tryParse(json['order_id']) 
          : json['order_id'] as int?,
      notes: json['notes'],
      serviceData: json['service_data'] is Map 
          ? json['service_data'] as Map<String, dynamic>
          : (json['service_data'] is String 
              ? (jsonDecode(json['service_data']) as Map).cast<String, dynamic>()
              : null),
      vehicleTypeData: json['vehicle_type_data'] is Map 
          ? json['vehicle_type_data'] as Map<String, dynamic>
          : (json['vehicle_type_data'] is String 
              ? (jsonDecode(json['vehicle_type_data']) as Map).cast<String, dynamic>()
              : null),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'pickup_location': pickupLocation,
      'pickup_latitude': pickupLatitude,
      'pickup_longitude': pickupLongitude,
      'dropoff_location': dropoffLocation,
      'dropoff_latitude': dropoffLatitude,
      'dropoff_longitude': dropoffLongitude,
      'scheduled_time': scheduledTime,
      'status': status,
      'order_id': orderId,
      'notes': notes,
      'service_data': serviceData,
      'vehicle_type_data': vehicleTypeData,
    };
  }

  /// Convert to API request format for creating scheduled ride
  Map<String, dynamic> toApiRequest() {
    return {
      'pickup_location': pickupLocation,
      'pickup_latitude': pickupLatitude,
      'pickup_longitude': pickupLongitude,
      'dropoff_location': dropoffLocation,
      'dropoff_latitude': dropoffLatitude,
      'dropoff_longitude': dropoffLongitude,
      'scheduled_time': scheduledTime,
      'service_id': serviceData?['id'],
      'vehicle_type_id': vehicleTypeData?['id'],
      'notes': notes,
    };
  }

  /// Check if scheduled ride is upcoming
  bool get isUpcoming {
    if (scheduledTime == null) return false;
    try {
      final scheduled = DateTime.parse(scheduledTime!);
      return scheduled.isAfter(DateTime.now()) && status == 'scheduled';
    } catch (e) {
      return false;
    }
  }

  /// Check if scheduled ride can be cancelled
  bool get canBeCancelled {
    return status == 'scheduled' || status == 'confirmed';
  }
}

