// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility
import 'package:customer/model/admin_commission.dart';
import 'package:customer/model/contact_model.dart';
import 'package:customer/model/coupon_model.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/order/positions.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/model/tax_model.dart';
import 'package:customer/model/zone_model.dart';

class OrderModel {
  String? sourceLocationName;
  String? destinationLocationName;
  String? paymentType;
  LocationLatLng? sourceLocationLAtLng;
  LocationLatLng? destinationLocationLAtLng;
  String? id;
  String? serviceId;
  String? userId;
  String? offerRate;
  String? finalRate;
  String? distance;
  String? distanceType;
  String? status;
  String? driverId;
  String? duration;
  String? otp;
  String? totalHoldingCharges;
  String? acNonAcCharges;
  String? rideHoldTimeMinutes;
  List<dynamic>? acceptedDriverId;
  List<dynamic>? rejectedDriverId;
  Positions? position;
  dynamic createdDate; // Can be DateTime, Timestamp, or Map
  dynamic updateDate; // Can be DateTime, Timestamp, or Map
  dynamic acceptHoldTime; // Can be DateTime, Timestamp, or Map
  bool? paymentStatus;
  bool? isAcSelected;
  List<TaxModel>? taxList;
  ContactModel? someOneElse;
  CouponModel? coupon;
  ServiceModel? service;
  AdminCommission? adminCommission;
  ZoneModel? zone;
  String? zoneId;
  VehicleInformation? vehicleInformation;

  OrderModel(
      {this.position,
      this.serviceId,
      this.paymentType,
      this.sourceLocationName,
      this.destinationLocationName,
      this.sourceLocationLAtLng,
      this.destinationLocationLAtLng,
      this.id,
      this.userId,
      this.distance,
      this.distanceType,
      this.status,
      this.driverId,
      this.duration,
      this.otp,
      this.totalHoldingCharges,
      this.acNonAcCharges,
      this.rideHoldTimeMinutes,
      this.offerRate,
      this.finalRate,
      this.paymentStatus,
      this.isAcSelected,
      this.createdDate,
      this.updateDate,
      this.acceptHoldTime,
      this.taxList,
      this.coupon,
      this.someOneElse,
      this.service,
      this.adminCommission,
      this.zone,
        this.vehicleInformation,
      this.zoneId});

  OrderModel.fromJson(Map<String, dynamic> json) {
    serviceId = json['serviceId']?.toString() ?? json['service_id']?.toString();
    // Handle both camelCase and snake_case for location names
    sourceLocationName = json['sourceLocationName'] ?? json['source_location_name'];
    paymentType = json['paymentType'] ?? json['payment_type'];
    destinationLocationName = json['destinationLocationName'] ?? json['destination_location_name'];
    sourceLocationLAtLng = json['sourceLocationLAtLng'] != null
        ? LocationLatLng.fromJson(json['sourceLocationLAtLng'])
        : null;
    destinationLocationLAtLng = json['destinationLocationLAtLng'] != null
        ? LocationLatLng.fromJson(json['destinationLocationLAtLng'])
        : null;
    coupon =
        json['coupon'] != null ? CouponModel.fromJson(json['coupon']) : null;
    someOneElse = json['someOneElse'] != null
        ? ContactModel.fromJson(json['someOneElse'])
        : null;
    vehicleInformation = json['vehicleInformation'] != null
        ? VehicleInformation.fromJson(json['vehicleInformation'])
        : null;
    // Convert all String? fields, ensuring they're strings
    // Handle both camelCase and snake_case from backend
    id = json['id']?.toString();
    userId = json['userId']?.toString() ?? json['customer_id']?.toString() ?? json['user_id']?.toString();
    offerRate = json['offerRate']?.toString() ?? json['offer_rate']?.toString();
    finalRate = json['finalRate']?.toString() ?? json['final_rate']?.toString() ?? '0.0';
    distance = json['distance']?.toString();
    distanceType = json['distanceType']?.toString() ?? json['distance_type']?.toString();
    status = json['status']?.toString();
    // Handle both camelCase and snake_case - ensure we handle int, string, and null
    if (json['driverId'] != null) {
      driverId = json['driverId'] is String ? json['driverId'] : json['driverId'].toString();
    } else if (json['driver_id'] != null) {
      driverId = json['driver_id'] is String ? json['driver_id'] : json['driver_id'].toString();
    } else {
      driverId = null;
    }
    duration = json['duration']?.toString();
    otp = json['otp']?.toString();
    totalHoldingCharges = json['totalHoldingCharges']?.toString() ?? json['hold_charges']?.toString() ?? "0.0";
    acNonAcCharges = json['acNonAcCharges']?.toString() ?? json['ac_non_ac_charges']?.toString();
    rideHoldTimeMinutes = json['rideHoldTimeMinutes']?.toString() ?? json['hold_minutes']?.toString();
    createdDate = json['createdDate'] ?? json['created_at'];
    updateDate = json['updateDate'] ?? json['updated_at'];
    acceptHoldTime = json['acceptHoldTime'] ?? json['accepted_at'];
    acceptedDriverId = json['acceptedDriverId'] ?? json['accepted_driver_ids'];
    rejectedDriverId = json['rejectedDriverId'] ?? json['rejected_driver_ids'];
    // Handle paymentStatus as both int (0/1) and bool (false/true)
    if (json['paymentStatus'] != null) {
      if (json['paymentStatus'] is bool) {
        paymentStatus = json['paymentStatus'] as bool;
      } else if (json['paymentStatus'] is int) {
        paymentStatus = (json['paymentStatus'] as int) == 1;
      } else if (json['paymentStatus'] is String) {
        paymentStatus = json['paymentStatus'].toString().toLowerCase() == 'true' || json['paymentStatus'].toString() == '1';
      } else {
        paymentStatus = false;
      }
    } else if (json['payment_status'] != null) {
      if (json['payment_status'] is bool) {
        paymentStatus = json['payment_status'] as bool;
      } else if (json['payment_status'] is int) {
        paymentStatus = (json['payment_status'] as int) == 1;
      } else if (json['payment_status'] is String) {
        paymentStatus = json['payment_status'].toString().toLowerCase() == 'true' || json['payment_status'].toString() == '1';
      } else {
        paymentStatus = false;
      }
    } else {
      paymentStatus = false;
    }
    isAcSelected = json['isAcSelected'] ?? json['is_ac_selected'];
    position =
        json['position'] != null ? Positions.fromJson(json['position']) : null;
    service =
        json['service'] != null ? ServiceModel.fromJson(json['service']) : null;
    // Handle adminCommission - ensure it's a Map before parsing
    if (json['adminCommission'] != null && json['adminCommission'] is Map) {
      adminCommission = AdminCommission.fromJson(json['adminCommission'] as Map<String, dynamic>);
    } else {
      adminCommission = null;
    }
    zone = json['zone'] != null ? ZoneModel.fromJson(json['zone']) : null;
    zoneId = json['zoneId']?.toString();
    if (json['taxList'] != null) {
      taxList = <TaxModel>[];
      json['taxList'].forEach((v) {
        taxList!.add(TaxModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['serviceId'] = serviceId;
    data['sourceLocationName'] = sourceLocationName;
    data['destinationLocationName'] = destinationLocationName;
    if (sourceLocationLAtLng != null) {
      data['sourceLocationLAtLng'] = sourceLocationLAtLng!.toJson();
    }
    if (coupon != null) {
      data['coupon'] = coupon!.toJson();
    }
    if (vehicleInformation != null) {
      data['vehicleInformation'] = vehicleInformation!.toJson();
    }
    if (someOneElse != null) {
      data['someOneElse'] = someOneElse!.toJson();
    }
    if (destinationLocationLAtLng != null) {
      data['destinationLocationLAtLng'] = destinationLocationLAtLng!.toJson();
    }
    if (service != null) {
      data['service'] = service!.toJson();
    }
    if (adminCommission != null) {
      data['adminCommission'] = adminCommission!.toJson();
    }
    if (zone != null) {
      data['zone'] = zone!.toJson();
    }
    data['zoneId'] = zoneId;
    data['id'] = id;
    data['userId'] = userId;
    data['paymentType'] = paymentType;
    data['offerRate'] = offerRate;
    data['finalRate'] = finalRate;
    data['distance'] = distance;
    data['distanceType'] = distanceType;
    data['status'] = status;
    data['driverId'] = driverId;
    data['duration'] = duration;
    data['otp'] = otp;
    data['totalHoldingCharges'] = totalHoldingCharges;
    data['acNonAcCharges'] = acNonAcCharges;
    data['rideHoldTimeMinutes'] = rideHoldTimeMinutes;
    // Handle DateTime serialization - convert to ISO string if it's a DateTime
    if (createdDate != null) {
      data['createdDate'] = createdDate is DateTime ? createdDate.toIso8601String() : createdDate;
    }
    if (updateDate != null) {
      data['updateDate'] = updateDate is DateTime ? updateDate.toIso8601String() : updateDate;
    }
    if (acceptHoldTime != null) {
      data['acceptHoldTime'] = acceptHoldTime is DateTime ? acceptHoldTime.toIso8601String() : acceptHoldTime;
    }
    data['acceptedDriverId'] = acceptedDriverId;
    data['rejectedDriverId'] = rejectedDriverId;
    data['paymentStatus'] = paymentStatus;
    data['isAcSelected'] = isAcSelected;
    if (taxList != null) {
      data['taxList'] = taxList!.map((v) => v.toJson()).toList();
    }
    if (position != null) {
      data['position'] = position!.toJson();
    }
    return data;
  }
}
