import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - not needed
import 'package:customer/model/order_model.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/order/positions.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/model/zone_model.dart';
import 'package:customer/model/admin_commission.dart';
import 'package:customer/model/coupon_model.dart';
import 'package:customer/model/contact_model.dart';
import 'package:customer/model/tax_model.dart';

/// Order API model that converts backend API response to OrderModel
class OrderApiModel {
  static OrderModel? fromApiJson(Map<String, dynamic> json) {
    try {
      print('🔍 [ORDER_API] Converting order from API, ID: ${json['id']}');
      // Convert snake_case API fields to camelCase OrderModel fields
      final orderData = <String, dynamic>{};

      // Basic fields - ensure all IDs are strings
      orderData['id'] = _toString(json['id']) ?? _toString(json['firebase_id']);
      orderData['userId'] = _toString(json['customer_id']);
      // Handle driver_id - can be int or string, ensure it's converted to string
      final driverIdRaw = json['driver_id'];
      print('🔍 [ORDER_API] Raw driver_id from JSON: $driverIdRaw (type: ${driverIdRaw.runtimeType})');
      if (driverIdRaw != null) {
        final driverIdStr = _toString(driverIdRaw);
        print('🔍 [ORDER_API] Converted driver_id to string: $driverIdStr (type: ${driverIdStr.runtimeType})');
        orderData['driverId'] = driverIdStr;
        // Also set driver_id for backward compatibility
        orderData['driver_id'] = driverIdStr;
      } else {
        print('⚠️ [ORDER_API] driver_id is null in JSON');
        orderData['driverId'] = null;
        orderData['driver_id'] = null;
      }
      orderData['serviceId'] = _toString(json['service_id']);
      orderData['zoneId'] = _toString(json['zone_id']);
      
      // Location fields - ensure strings
      orderData['sourceLocationName'] = _toString(json['source_location_name']) ?? _toString(json['sourceLocationName']);
      orderData['destinationLocationName'] = _toString(json['destination_location_name']) ?? _toString(json['destinationLocationName']);
      
      // Location coordinates - convert strings to doubles
      if (json['source_latitude'] != null && json['source_longitude'] != null) {
        orderData['sourceLocationLAtLng'] = {
          'latitude': _toDouble(json['source_latitude']),
          'longitude': _toDouble(json['source_longitude']),
        };
      } else if (json['source_location'] != null) {
        orderData['sourceLocationLAtLng'] = json['source_location'];
      }
      
      if (json['destination_latitude'] != null && json['destination_longitude'] != null) {
        orderData['destinationLocationLAtLng'] = {
          'latitude': _toDouble(json['destination_latitude']),
          'longitude': _toDouble(json['destination_longitude']),
        };
      } else if (json['destination_location'] != null) {
        orderData['destinationLocationLAtLng'] = json['destination_location'];
      }

      // Payment fields - ensure string
      orderData['paymentType'] = _toString(json['payment_type']) ?? _toString(json['paymentType']);
      // Convert payment_status from int (0/1) to bool
      if (json['payment_status'] != null) {
        if (json['payment_status'] is bool) {
          orderData['paymentStatus'] = json['payment_status'];
        } else if (json['payment_status'] is int) {
          orderData['paymentStatus'] = json['payment_status'] == 1;
        } else if (json['payment_status'] is String) {
          orderData['paymentStatus'] = json['payment_status'] == '1' || json['payment_status'].toLowerCase() == 'true' || json['payment_status'] == 'paid';
        } else {
          orderData['paymentStatus'] = false;
        }
      } else if (json['paymentStatus'] != null) {
        if (json['paymentStatus'] is bool) {
          orderData['paymentStatus'] = json['paymentStatus'];
        } else if (json['paymentStatus'] is int) {
          orderData['paymentStatus'] = json['paymentStatus'] == 1;
        } else {
          orderData['paymentStatus'] = false;
        }
      }
      
      // Rate fields - ensure strings
      orderData['offerRate'] = _toString(json['offer_rate']) ?? _toString(json['offerRate']);
      orderData['finalRate'] = _toString(json['final_rate']) ?? _toString(json['finalRate']) ?? '0.0';
      
      // Distance and duration - ensure strings
      orderData['distance'] = _toString(json['distance']);
      orderData['distanceType'] = json['distance_type']?.toString() ?? json['distanceType']?.toString() ?? 'km';
      orderData['duration'] = _toString(json['duration']);
      
      // Status - ensure string
      orderData['status'] = _toString(json['status']) ?? json['status'];
      
      // Other fields - ensure strings
      orderData['otp'] = _toString(json['otp']);
      orderData['totalHoldingCharges'] = _toString(json['total_holding_charges']) ?? _toString(json['totalHoldingCharges']) ?? '0.0';
      orderData['acNonAcCharges'] = _toString(json['ac_non_ac_charges']) ?? _toString(json['acNonAcCharges']);
      orderData['rideHoldTimeMinutes'] = _toString(json['ride_hold_time_minutes']) ?? _toString(json['rideHoldTimeMinutes']);
      // Convert is_ac_selected to bool (handle int/string/bool)
      if (json['is_ac_selected'] != null) {
        if (json['is_ac_selected'] is bool) {
          orderData['isAcSelected'] = json['is_ac_selected'];
        } else if (json['is_ac_selected'] is int) {
          orderData['isAcSelected'] = json['is_ac_selected'] == 1;
        } else if (json['is_ac_selected'] is String) {
          orderData['isAcSelected'] = json['is_ac_selected'] == '1' || json['is_ac_selected'].toLowerCase() == 'true';
        } else {
          orderData['isAcSelected'] = false;
        }
      } else if (json['isAcSelected'] != null) {
        orderData['isAcSelected'] = json['isAcSelected'] is bool ? json['isAcSelected'] : false;
      }
      
      // Accepted/Rejected driver IDs - ensure they're lists of strings
      if (json['accepted_driver_ids'] != null) {
        if (json['accepted_driver_ids'] is List) {
          orderData['acceptedDriverId'] = (json['accepted_driver_ids'] as List).map((e) => _toString(e)).toList();
        } else {
          orderData['acceptedDriverId'] = json['acceptedDriverId'];
        }
      }
      if (json['rejected_driver_ids'] != null) {
        if (json['rejected_driver_ids'] is List) {
          orderData['rejectedDriverId'] = (json['rejected_driver_ids'] as List).map((e) => _toString(e)).toList();
        } else {
          orderData['rejectedDriverId'] = json['rejectedDriverId'];
        }
      }

      // Position - convert strings to doubles
      if (json['position'] != null) {
        orderData['position'] = json['position'];
      } else if (json['current_latitude'] != null && json['current_longitude'] != null) {
        orderData['position'] = {
          'geohash': json['geohash'],
          'geopoint': {
            'latitude': _toDouble(json['current_latitude']),
            'longitude': _toDouble(json['current_longitude']),
          },
        };
      }

      // Dates - convert MySQL datetime to Timestamp
      if (json['created_at'] != null) {
        try {
          final date = DateTime.parse(json['created_at']);
          orderData['createdDate'] = date;
        } catch (e) {
          // If parsing fails, try to use as-is
          orderData['createdDate'] = json['created_at'];
        }
      }
      
      if (json['updated_at'] != null) {
        try {
          final date = DateTime.parse(json['updated_at']);
          orderData['updateDate'] = date;
        } catch (e) {
          orderData['updateDate'] = json['updated_at'];
        }
      }

      // Nested objects - convert service object fields
      if (json['service'] != null || json['service_data'] != null) {
        final serviceJson = json['service'] ?? json['service_data'];
        // Convert service object to ensure all String? fields are strings
        final serviceData = <String, dynamic>{};
        if (serviceJson is Map) {
          serviceData['id'] = _toString(serviceJson['id']);
          serviceData['image'] = serviceJson['image']?.toString();
          serviceData['enable'] = serviceJson['is_enabled'] ?? serviceJson['enable'] ?? serviceJson['is_active'];
          serviceData['offerRate'] = serviceJson['offer_rate'] ?? serviceJson['offerRate'];
          serviceData['acCharge'] = _toString(serviceJson['ac_charge']) ?? _toString(serviceJson['acCharge']);
          serviceData['nonAcCharge'] = _toString(serviceJson['non_ac_charge']) ?? _toString(serviceJson['nonAcCharge']);
          serviceData['basicFare'] = _toString(serviceJson['basic_fare']) ?? _toString(serviceJson['basicFare']);
          serviceData['basicFareCharge'] = _toString(serviceJson['basic_fare_charge']) ?? _toString(serviceJson['basicFareCharge']);
          serviceData['holdingMinute'] = _toString(serviceJson['holding_minute']) ?? _toString(serviceJson['holdingMinute']);
          serviceData['holdingMinuteCharge'] = _toString(serviceJson['holding_minute_charge']) ?? _toString(serviceJson['holdingMinuteCharge']);
          serviceData['endNightTime'] = serviceJson['end_night_time']?.toString() ?? serviceJson['endNightTime']?.toString();
          serviceData['startNightTime'] = serviceJson['start_night_time']?.toString() ?? serviceJson['startNightTime']?.toString();
          serviceData['nightCharge'] = _toString(serviceJson['night_charge']) ?? _toString(serviceJson['nightCharge']);
          serviceData['perMinuteCharge'] = _toString(serviceJson['per_minute_charge']) ?? _toString(serviceJson['perMinuteCharge']);
          serviceData['kmCharge'] = _toString(serviceJson['per_km_charge']) ?? _toString(serviceJson['kmCharge']);
          serviceData['intercityType'] = serviceJson['is_intercity'] ?? serviceJson['intercityType'];
          serviceData['isAcNonAc'] = serviceJson['is_ac_non_ac'] ?? serviceJson['isAcNonAc'];
          serviceData['title'] = serviceJson['title'] ?? serviceJson['title_translations'];
          serviceData['adminCommission'] = serviceJson['admin_commission_data'] ?? serviceJson['adminCommission'];
        }
        orderData['service'] = serviceData;
      }
      
      // Handle zone object - ensure proper structure
      if (json['zone'] != null || json['zone_data'] != null) {
        final zoneJson = json['zone'] ?? json['zone_data'];
        if (zoneJson is Map) {
          // Convert zone object to ensure all fields are properly typed
          final zoneData = <String, dynamic>{};
          zoneData['id'] = _toString(zoneJson['id']);
          zoneData['name'] = zoneJson['name'] ?? zoneJson['name_translations'];
          zoneData['latitude'] = zoneJson['center_latitude'] ?? zoneJson['latitude'];
          zoneData['longitude'] = zoneJson['center_longitude'] ?? zoneJson['longitude'];
          zoneData['publish'] = zoneJson['is_published'] ?? zoneJson['publish'];
          zoneData['area'] = zoneJson['coordinates'] ?? zoneJson['area'];
          orderData['zone'] = zoneData;
        } else {
          orderData['zone'] = zoneJson;
        }
      }
      
      // Handle adminCommission - ensure it's a Map
      if (json['admin_commission'] != null || json['adminCommission'] != null || json['admin_commission_data'] != null) {
        final adminComm = json['admin_commission_data'] ?? json['admin_commission'] ?? json['adminCommission'];
        if (adminComm is Map) {
          orderData['adminCommission'] = adminComm;
        } else {
          // If it's not a Map, create a default structure
          orderData['adminCommission'] = {
            'isEnabled': false,
            'type': null,
            'amount': null,
          };
        }
      }
      
      if (json['coupon'] != null) {
        orderData['coupon'] = json['coupon'];
      }
      
      if (json['some_one_else'] != null || json['someOneElse'] != null) {
        orderData['someOneElse'] = json['some_one_else'] ?? json['someOneElse'];
      }
      
      if (json['tax_list'] != null || json['taxList'] != null) {
        orderData['taxList'] = json['tax_list'] ?? json['taxList'];
      }
      
      if (json['vehicle_information'] != null || json['vehicleInformation'] != null) {
        orderData['vehicleInformation'] = json['vehicle_information'] ?? json['vehicleInformation'];
      }

      print('🔍 [ORDER_API] Order data prepared, attempting to create OrderModel...');
      print('🔍 [ORDER_API] Sample fields: id=${orderData['id']} (${orderData['id'].runtimeType}), userId=${orderData['userId']} (${orderData['userId'].runtimeType}), driverId=${orderData['driverId']} (${orderData['driverId'].runtimeType})');
      print('🔍 [ORDER_API] Full orderData keys: ${orderData.keys.toList()}');
      print('🔍 [ORDER_API] orderData[\'driverId\']: ${orderData['driverId']}');
      print('🔍 [ORDER_API] orderData[\'driver_id\']: ${orderData['driver_id']}');
      final order = OrderModel.fromJson(orderData);
      print('✅ [ORDER_API] Order created successfully, ID: ${order.id}, DriverId: ${order.driverId}');
      print('🔍 [ORDER_API] OrderModel.driverId after fromJson: ${order.driverId} (type: ${order.driverId?.runtimeType})');
      return order;
    } catch (e, stackTrace) {
      print('❌ [ORDER_API] Error converting order from API: $e');
      print('❌ [ORDER_API] Stack trace: $stackTrace');
      print('❌ [ORDER_API] Order data at error: ${json.toString()}');
      return null;
    }
  }

  /// Helper method to convert string/number to double
  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  /// Helper method to convert any value to string
  static String? _toString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    if (value is bool) return value.toString();
    return value.toString();
  }
}






