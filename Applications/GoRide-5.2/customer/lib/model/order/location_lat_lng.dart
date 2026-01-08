class LocationLatLng {
  double? latitude;
  double? longitude;

  LocationLatLng({this.latitude, this.longitude});

  LocationLatLng.fromJson(Map<String, dynamic> json) {
    // Handle both string and numeric values
    if (json['latitude'] != null) {
      if (json['latitude'] is double) {
        latitude = json['latitude'];
      } else if (json['latitude'] is int) {
        latitude = (json['latitude'] as int).toDouble();
      } else if (json['latitude'] is String) {
        latitude = double.tryParse(json['latitude']);
      }
    }
    if (json['longitude'] != null) {
      if (json['longitude'] is double) {
        longitude = json['longitude'];
      } else if (json['longitude'] is int) {
        longitude = (json['longitude'] as int).toDouble();
      } else if (json['longitude'] is String) {
        longitude = double.tryParse(json['longitude']);
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}
