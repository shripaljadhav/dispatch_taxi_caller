// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility

class ReviewModel {
  String? comment;
  String? rating;
  String? id;
  String? customerId;
  String? driverId;
  String? type;
  dynamic date; // Can be DateTime, Timestamp, or Map

  ReviewModel({this.comment, this.rating, this.id, this.date, this.customerId, this.driverId});

  ReviewModel.fromJson(Map<String, dynamic> json) {
    comment = json['comment'] ?? json['review_comment'];
    rating = json['rating']?.toString() ?? json['review_rating']?.toString();
    id = json['id']?.toString();
    date = json['date'] ?? json['created_at'];
    customerId = json['customer_id']?.toString() ?? json['customerId']?.toString();
    driverId = json['driver_id']?.toString() ?? json['driverId']?.toString();
    type = json['type'] ?? json['review_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['comment'] = comment;
    data['rating'] = rating;
    data['id'] = id;
    data['date'] = date;
    data['customerId'] = customerId;
    data['driverId'] = driverId;
    data['type'] = type;
    return data;
  }
}
