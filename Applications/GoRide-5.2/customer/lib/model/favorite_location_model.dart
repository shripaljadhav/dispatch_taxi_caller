/// Favorite Location model matching backend API response
class FavoriteLocationModel {
  final int? id;
  final int? customerId;
  final String? name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? type; // 'home', 'work', 'other'
  final String? createdAt;
  final String? updatedAt;

  FavoriteLocationModel({
    this.id,
    this.customerId,
    this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.type,
    this.createdAt,
    this.updatedAt,
  });

  factory FavoriteLocationModel.fromJson(Map<String, dynamic> json) {
    return FavoriteLocationModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      customerId: json['customer_id'] is String 
          ? int.tryParse(json['customer_id']) 
          : json['customer_id'] as int?,
      name: json['name'],
      address: json['address'],
      latitude: json['latitude'] is String 
          ? double.tryParse(json['latitude']) 
          : (json['latitude'] as num?)?.toDouble(),
      longitude: json['longitude'] is String 
          ? double.tryParse(json['longitude']) 
          : (json['longitude'] as num?)?.toDouble(),
      type: json['type'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
    };
  }

  /// Convert to API request format
  Map<String, dynamic> toApiRequest() {
    return {
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
    };
  }
}










