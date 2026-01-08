/// Order Model - Updated with all fixed fields
class Order {
  final String id;
  final String orderId;
  final String status;
  final Customer customer;
  final String sourceLocationName;
  final String destinationLocationName;
  final double sourceLatitude;
  final double sourceLongitude;
  final double destinationLatitude;
  final double destinationLongitude;
  
  // Updated distance fields
  final double rideDistance;          // In km - pickup to dropoff
  final double rideDistanceKm;
  final String rideDistanceText;      // Human-readable (e.g., "2.3 km")
  final double pickupDistanceKm;      // In km - driver to pickup
  final String pickupDistanceText;    // Human-readable (e.g., "500m")
  
  final int duration;                 // In seconds
  final String durationText;          // Human-readable (e.g., "8 mins")
  final double finalRate;
  final double offerRate;
  final String paymentType;
  final Service service;
  final VehicleType? vehicleType;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.orderId,
    required this.status,
    required this.customer,
    required this.sourceLocationName,
    required this.destinationLocationName,
    required this.sourceLatitude,
    required this.sourceLongitude,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.rideDistance,
    required this.rideDistanceKm,
    required this.rideDistanceText,
    required this.pickupDistanceKm,
    required this.pickupDistanceText,
    required this.duration,
    required this.durationText,
    required this.finalRate,
    required this.offerRate,
    required this.paymentType,
    required this.service,
    this.vehicleType,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'].toString(),
      orderId: json['order_id'],
      status: json['status'],
      customer: Customer.fromJson(json['customer']),
      sourceLocationName: json['source_location_name'],
      destinationLocationName: json['destination_location_name'],
      sourceLatitude: (json['source_latitude'] as num).toDouble(),
      sourceLongitude: (json['source_longitude'] as num).toDouble(),
      destinationLatitude: (json['destination_latitude'] as num).toDouble(),
      destinationLongitude: (json['destination_longitude'] as num).toDouble(),
      rideDistance: (json['ride_distance'] as num).toDouble(),
      rideDistanceKm: (json['ride_distance_km'] as num).toDouble(),
      rideDistanceText: json['ride_distance_text'],
      pickupDistanceKm: (json['pickup_distance_km'] as num).toDouble(),
      pickupDistanceText: json['pickup_distance_text'],
      duration: json['duration'] as int,
      durationText: json['duration_text'],
      finalRate: (json['final_rate'] as num).toDouble(),
      offerRate: (json['offer_rate'] as num).toDouble(),
      paymentType: json['payment_type'],
      service: Service.fromJson(json['service']),
      vehicleType: json['vehicle_type'] != null 
          ? VehicleType.fromJson(json['vehicle_type']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class Customer {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? profilePic;
  final double rating;

  Customer({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.profilePic,
    required this.rating,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'].toString(),
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      profilePic: json['profile_pic'],
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
    );
  }
}

class Service {
  final String id;
  final String name;
  final String? icon;

  Service({
    required this.id,
    required this.name,
    this.icon,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'].toString(),
      name: json['name'] ?? 'Standard Service',
      icon: json['icon'],
    );
  }
}

class VehicleType {
  final String id;
  final String name;
  final String? icon;

  VehicleType({
    required this.id,
    required this.name,
    this.icon,
  });

  factory VehicleType.fromJson(Map<String, dynamic> json) {
    return VehicleType(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      icon: json['icon'],
    );
  }
}


