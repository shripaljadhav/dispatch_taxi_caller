// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility

class AriPortModel {
  dynamic date; // Can be DateTime, Timestamp, or Map
  String? airportLng;
  String? airportName;
  String? country;
  String? cityLocation;
  String? id;
  String? state;
  String? airportLat;

  AriPortModel(
      {this.date,
        this.airportLng,
        this.airportName,
        this.country,
        this.cityLocation,
        this.id,
        this.state,
        this.airportLat});

  AriPortModel.fromJson(Map<String, dynamic> json) {
    // API returns string dates, not Firebase Timestamps - set to null
    date = null;
    airportLng = json['longitude']?.toString() ?? json['airportLng']?.toString();
    airportName = json['airport_name']?.toString() ?? json['airportName']?.toString();
    country = json['country']?.toString();
    cityLocation = json['city']?.toString() ?? json['cityLocation']?.toString();
    id = json['id']?.toString();
    state = json['state']?.toString();
    airportLat = json['latitude']?.toString() ?? json['airportLat']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['airportLng'] = airportLng;
    data['airportName'] = airportName;
    data['country'] = country;
    data['cityLocation'] = cityLocation;
    data['id'] = id;
    data['state'] = state;
    data['airportLat'] = airportLat;
    return data;
  }
}
