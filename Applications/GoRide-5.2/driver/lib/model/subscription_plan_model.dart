// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility

class SubscriptionPlanModel {
  dynamic createdAt; // Can be DateTime, Timestamp, or Map
  String? description;
  String? expiryDay;
  String? id;
  bool? isEnable;
  String? bookingLimit;
  String? name;
  String? price;
  String? place;
  String? image;
  String? type;
  List<String>? planPoints;

  SubscriptionPlanModel(
      {this.createdAt,
      this.description,
      this.expiryDay,
      this.id,
      this.isEnable,
      this.bookingLimit,
      this.name,
      this.price,
      this.place,
      this.image,
      this.type,
      this.planPoints});

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      createdAt: json['createdAt'],
      description: json['description']?.toString(),
      expiryDay: json['expiryDay']?.toString() ?? json['expiry_day']?.toString(), // Support both camelCase and snake_case
      id: json['id']?.toString(),
      isEnable: json['isEnable'] is bool 
          ? json['isEnable'] 
          : (json['isEnable'] == 1 || json['isEnable'] == '1' || json['isEnable'] == true),
      bookingLimit: json['bookingLimit']?.toString(),
      name: json['name']?.toString(),
      price: json['price']?.toString(),
      place: json['place']?.toString(),
      image: json['image']?.toString(),
      type: json['type']?.toString(),
      planPoints: json['plan_points'] == null 
          ? [] 
          : (json['plan_points'] is List 
              ? (json['plan_points'] as List).map((e) => e.toString()).toList() 
              : []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'createdAt': createdAt,
      'description': description,
      'expiryDay': expiryDay.toString(),
      'id': id,
      'isEnable': isEnable,
      'bookingLimit': bookingLimit.toString(),
      'name': name,
      'price': price.toString(),
      'place': place.toString(),
      'image': image.toString(),
      'type': type,
      'plan_points': planPoints
    };
  }
}

