// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using dynamic for timestamp compatibility
import 'package:driver/model/admin_commission.dart';
import 'package:driver/model/contact_model.dart';
import 'package:driver/model/coupon_model.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/order/location_lat_lng.dart';
import 'package:driver/model/order/positions.dart';
import 'package:driver/model/service_model.dart';
import 'package:driver/model/tax_model.dart';
import 'package:driver/model/zone_model.dart';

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
    serviceId = json['serviceId'];
    sourceLocationName = json['sourceLocationName'];
    // Handle both camelCase and snake_case for paymentType
    paymentType = json['paymentType']?.toString() ?? json['payment_type']?.toString();
    destinationLocationName = json['destinationLocationName'];
    sourceLocationLAtLng = json['sourceLocationLAtLng'] != null && json['sourceLocationLAtLng'] is Map
        ? LocationLatLng.fromJson(json['sourceLocationLAtLng'] as Map<String, dynamic>)
        : null;
    destinationLocationLAtLng = json['destinationLocationLAtLng'] != null && json['destinationLocationLAtLng'] is Map
        ? LocationLatLng.fromJson(json['destinationLocationLAtLng'] as Map<String, dynamic>)
        : null;
    coupon = json['coupon'] != null && json['coupon'] is Map
        ? CouponModel.fromJson(json['coupon'] as Map<String, dynamic>)
        : null;
    someOneElse = json['someOneElse'] != null && json['someOneElse'] is Map
        ? ContactModel.fromJson(json['someOneElse'] as Map<String, dynamic>)
        : null;
    vehicleInformation = json['vehicleInformation'] != null && json['vehicleInformation'] is Map
        ? VehicleInformation.fromJson(json['vehicleInformation'] as Map<String, dynamic>)
        : null;
    id = json['id']?.toString();
    // Handle both camelCase and snake_case for userId (customer_id)
    userId = json['userId']?.toString() ?? json['customer_id']?.toString();
    offerRate = json['offerRate']?.toString();
    finalRate = json['finalRate']?.toString() ?? '0.0';
    distance = json['distance']?.toString();
    distanceType = json['distanceType']?.toString();
    status = json['status']?.toString();
    // Handle both camelCase and snake_case for driverId
    driverId = json['driverId']?.toString() ?? json['driver_id']?.toString();
    duration = json['duration'];
    otp = json['otp'];
    totalHoldingCharges = json['totalHoldingCharges'] ?? "0.0";
    acNonAcCharges = json['acNonAcCharges'];
    rideHoldTimeMinutes = json['rideHoldTimeMinutes'];
    createdDate = json['createdDate'];
    updateDate = json['updateDate'];
    acceptHoldTime = json['acceptHoldTime'];
    acceptedDriverId = json['acceptedDriverId'];
    rejectedDriverId = json['rejectedDriverId'];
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
    } else {
      paymentStatus = false;
    }
    // Also check payment_status (snake_case)
    if (paymentStatus == null && json['payment_status'] != null) {
      if (json['payment_status'] is bool) {
        paymentStatus = json['payment_status'] as bool;
      } else if (json['payment_status'] is int) {
        paymentStatus = (json['payment_status'] as int) == 1;
      } else if (json['payment_status'] is String) {
        paymentStatus = json['payment_status'].toString().toLowerCase() == 'true' || json['payment_status'].toString() == '1';
      }
    }
    isAcSelected = json['isAcSelected'];
    position = json['position'] != null && json['position'] is Map
        ? Positions.fromJson(json['position'] as Map<String, dynamic>)
        : null;
    service = json['service'] != null && json['service'] is Map
        ? ServiceModel.fromJson(json['service'] as Map<String, dynamic>)
        : null;
    adminCommission = json['adminCommission'] != null && json['adminCommission'] is Map
        ? AdminCommission.fromJson(json['adminCommission'] as Map<String, dynamic>)
        : null;
    zone = json['zone'] != null && json['zone'] is Map
        ? ZoneModel.fromJson(json['zone'] as Map<String, dynamic>)
        : null;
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
    // Convert DateTime objects to ISO 8601 strings for API
    if (createdDate is DateTime) {
      data['createdDate'] = createdDate.toIso8601String();
    } else {
      data['createdDate'] = createdDate;
    }
    if (updateDate is DateTime) {
      data['updateDate'] = updateDate.toIso8601String();
    } else {
      data['updateDate'] = updateDate;
    }
    if (acceptHoldTime is DateTime) {
      data['acceptHoldTime'] = acceptHoldTime.toIso8601String();
    } else {
      data['acceptHoldTime'] = acceptHoldTime;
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
