// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility

class ReviewModel {
  String? comment;
  String? rating;
  String? id;
  String? customerId;
  String? driverId;
  String? type;
  dynamic date; // Can be DateTime, Timestamp, or Map
  List<String>? tags; // Quick rating tags
  List<String>? photos; // Review photos URLs

  ReviewModel({this.comment, this.rating, this.id, this.date, this.customerId, this.driverId, this.tags, this.photos});

  ReviewModel.fromJson(Map<String, dynamic> json) {
    comment = json['comment'];
    rating = json['rating'];
    id = json['id'];
    date = json['date'];
    customerId = json['customerId'];
    driverId = json['driverId'];
    type = json['type'];
    tags = json['tags'] != null ? List<String>.from(json['tags']) : null;
    photos = json['photos'] != null ? List<String>.from(json['photos']) : null;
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
    data['tags'] = tags;
    data['photos'] = photos;
    return data;
  }
}
