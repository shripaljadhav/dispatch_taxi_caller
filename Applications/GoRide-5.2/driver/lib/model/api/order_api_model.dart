import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - not needed
import 'package:driver/model/order_model.dart';
import 'package:driver/model/order/location_lat_lng.dart';
import 'package:driver/model/order/positions.dart';
import 'package:driver/model/service_model.dart';
import 'package:driver/model/zone_model.dart';
import 'package:driver/model/admin_commission.dart';
import 'package:driver/model/coupon_model.dart';
import 'package:driver/model/contact_model.dart';
import 'package:driver/model/tax_model.dart';

/// Order API model that converts backend API response to OrderModel
class OrderApiModel {
  static OrderModel? fromApiJson(Map<String, dynamic> json) {
    try {
      // Convert snake_case API fields to camelCase OrderModel fields
      final orderData = <String, dynamic>{};

      // Basic fields
      orderData['id'] = json['id']?.toString() ?? json['firebase_id']?.toString();
      
      // Handle customer_id - can be direct field or nested in customer object
      if (json['customer_id'] != null) {
        orderData['userId'] = json['customer_id']?.toString();
      } else if (json['customer'] != null && json['customer'] is Map) {
        orderData['userId'] = json['customer']['id']?.toString();
      }
      
      // Store customer phone and name for UI (temporary solution)
      if (json['customer'] != null && json['customer'] is Map) {
        final customer = json['customer'] as Map;
        // Store in a custom field that we'll access in UI
        orderData['_customerPhone'] = customer['phone_number']?.toString();
        orderData['_customerName'] = customer['full_name']?.toString() ?? '';
        orderData['_customerCountryCode'] = customer['country_code']?.toString() ?? '';
      }
      
      orderData['driverId'] = json['driver_id']?.toString();
      orderData['serviceId'] = json['service_id']?.toString();
      orderData['zoneId'] = json['zone_id']?.toString();
      
      // Location fields
      orderData['sourceLocationName'] = json['source_location_name'] ?? json['sourceLocationName'];
      orderData['destinationLocationName'] = json['destination_location_name'] ?? json['destinationLocationName'];
      
      // Location coordinates - convert strings to doubles
      if (json['source_latitude'] != null && json['source_longitude'] != null) {
        orderData['sourceLocationLAtLng'] = {
          'latitude': _parseDouble(json['source_latitude']),
          'longitude': _parseDouble(json['source_longitude']),
        };
      } else if (json['source_location'] != null) {
        orderData['sourceLocationLAtLng'] = json['source_location'];
      }
      
      if (json['destination_latitude'] != null && json['destination_longitude'] != null) {
        orderData['destinationLocationLAtLng'] = {
          'latitude': _parseDouble(json['destination_latitude']),
          'longitude': _parseDouble(json['destination_longitude']),
        };
      } else if (json['destination_location'] != null) {
        orderData['destinationLocationLAtLng'] = json['destination_location'];
      }

      // Payment fields
      orderData['paymentType'] = json['payment_type']?.toString() ?? json['paymentType']?.toString();
      
      // Payment status - convert to boolean if needed
      if (json['payment_status'] != null) {
        if (json['payment_status'] is bool) {
          orderData['paymentStatus'] = json['payment_status'];
        } else if (json['payment_status'] is int) {
          orderData['paymentStatus'] = json['payment_status'] == 1;
        } else if (json['payment_status'] is String) {
          orderData['paymentStatus'] = json['payment_status'].toLowerCase() == 'paid' || json['payment_status'] == '1';
        } else {
          orderData['paymentStatus'] = false;
        }
      } else {
        orderData['paymentStatus'] = false;
      }
      
      // Rate fields
      orderData['offerRate'] = json['offer_rate']?.toString() ?? json['offerRate']?.toString() ?? '0.0';
      orderData['finalRate'] = json['final_rate']?.toString() ?? json['finalRate']?.toString() ?? '0.0';
      
      // Distance and duration - use distance_km if available (from API response)
      // Store both numeric and formatted text versions
      orderData['distance'] = json['distance_km']?.toString() ?? json['distance']?.toString();
      orderData['distanceType'] = json['distance_type'] ?? json['distanceType'] ?? 'km';
      orderData['duration'] = json['duration']?.toString();
      
      // Store formatted distance texts for UI display
      orderData['_pickupDistanceText'] = json['pickup_distance_text']?.toString();
      orderData['_rideDistanceText'] = json['ride_distance_text']?.toString();
      orderData['_durationText'] = json['duration_text']?.toString();
      
      // Status - ensure it's a string
      orderData['status'] = json['status']?.toString() ?? 'Ride Placed';
      
      // Other fields
      orderData['otp'] = json['otp']?.toString();
      orderData['totalHoldingCharges'] = json['total_holding_charges']?.toString() ?? json['totalHoldingCharges']?.toString() ?? '0.0';
      orderData['acNonAcCharges'] = json['ac_non_ac_charges']?.toString() ?? json['acNonAcCharges']?.toString();
      orderData['rideHoldTimeMinutes'] = json['ride_hold_time_minutes']?.toString() ?? json['rideHoldTimeMinutes']?.toString();
      // Boolean fields
      if (json['is_ac_selected'] != null) {
        orderData['isAcSelected'] = json['is_ac_selected'] is bool 
            ? json['is_ac_selected'] 
            : (json['is_ac_selected'] == 1 || json['is_ac_selected'] == '1' || json['is_ac_selected'] == true);
      } else if (json['isAcSelected'] != null) {
        orderData['isAcSelected'] = json['isAcSelected'] is bool 
            ? json['isAcSelected'] 
            : (json['isAcSelected'] == 1 || json['isAcSelected'] == '1' || json['isAcSelected'] == true);
      } else {
        orderData['isAcSelected'] = false;
      }
      
      // Accepted/Rejected driver IDs
      if (json['accepted_driver_ids'] != null) {
        orderData['acceptedDriverId'] = json['accepted_driver_ids'] is List 
            ? json['accepted_driver_ids'] 
            : json['acceptedDriverId'];
      }
      if (json['rejected_driver_ids'] != null) {
        orderData['rejectedDriverId'] = json['rejected_driver_ids'] is List 
            ? json['rejected_driver_ids'] 
            : json['rejectedDriverId'];
      }

      // Position
      if (json['position'] != null) {
        orderData['position'] = json['position'];
      } else if (json['current_latitude'] != null && json['current_longitude'] != null) {
        orderData['position'] = {
          'geohash': json['geohash'],
          'geopoint': {
            'latitude': json['current_latitude'],
            'longitude': json['current_longitude'],
          },
        };
      }

      // Dates - convert MySQL datetime to Timestamp
      if (json['created_at'] != null && json['created_at'].toString().isNotEmpty) {
        try {
          final dateStr = json['created_at'].toString();
          final date = DateTime.parse(dateStr);
          orderData['createdDate'] = date;
        } catch (e) {
          // If parsing fails, use current time as fallback
          print('⚠️ [OrderApiModel] Failed to parse created_at: ${json['created_at']}, using current time');
          orderData['createdDate'] = DateTime.now();
        }
      } else {
        // If no created_at, use current time
        orderData['createdDate'] = DateTime.now();
      }
      
      if (json['updated_at'] != null && json['updated_at'].toString().isNotEmpty) {
        try {
          final dateStr = json['updated_at'].toString();
          final date = DateTime.parse(dateStr);
          orderData['updateDate'] = date;
        } catch (e) {
          print('⚠️ [OrderApiModel] Failed to parse updated_at: ${json['updated_at']}, using current time');
          orderData['updateDate'] = DateTime.now();
        }
      } else {
        orderData['updateDate'] = DateTime.now();
      }

      // Nested objects - handle String (JSON) or Map
      if (json['service'] != null) {
        dynamic serviceValue = json['service'];
        if (serviceValue is String) {
          try {
            serviceValue = jsonDecode(serviceValue);
          } catch (e) {
            print('⚠️ [OrderApiModel] Failed to parse service JSON string: $e');
            serviceValue = null;
          }
        }
        if (serviceValue is Map) {
          final serviceData = Map<String, dynamic>.from(serviceValue);
          // Convert id to string if it's an int
          if (serviceData['id'] != null) {
            serviceData['id'] = serviceData['id'].toString();
          }
          orderData['service'] = serviceData;
        }
      }
      
      if (json['zone'] != null) {
        dynamic zoneValue = json['zone'];
        if (zoneValue is String) {
          try {
            zoneValue = jsonDecode(zoneValue);
          } catch (e) {
            print('⚠️ [OrderApiModel] Failed to parse zone JSON string: $e');
            zoneValue = null;
          }
        }
        if (zoneValue is Map) {
          orderData['zone'] = zoneValue;
        }
      }
      
      if (json['admin_commission'] != null || json['adminCommission'] != null) {
        dynamic adminCommValue = json['admin_commission'] ?? json['adminCommission'];
        if (adminCommValue is String) {
          try {
            adminCommValue = jsonDecode(adminCommValue);
          } catch (e) {
            print('⚠️ [OrderApiModel] Failed to parse adminCommission JSON string: $e');
            adminCommValue = null;
          }
        }
        if (adminCommValue is Map) {
          orderData['adminCommission'] = adminCommValue;
        }
      }
      
      if (json['coupon'] != null) {
        dynamic couponValue = json['coupon'];
        if (couponValue is String) {
          try {
            couponValue = jsonDecode(couponValue);
          } catch (e) {
            print('⚠️ [OrderApiModel] Failed to parse coupon JSON string: $e');
            couponValue = null;
          }
        }
        if (couponValue is Map) {
          orderData['coupon'] = couponValue;
        }
      }
      
      if (json['some_one_else'] != null || json['someOneElse'] != null) {
        dynamic someOneElseValue = json['some_one_else'] ?? json['someOneElse'];
        if (someOneElseValue is String) {
          try {
            someOneElseValue = jsonDecode(someOneElseValue);
          } catch (e) {
            print('⚠️ [OrderApiModel] Failed to parse someOneElse JSON string: $e');
            someOneElseValue = null;
          }
        }
        if (someOneElseValue is Map) {
          orderData['someOneElse'] = someOneElseValue;
        }
      }
      
      if (json['tax_list'] != null || json['taxList'] != null) {
        dynamic taxListValue = json['tax_list'] ?? json['taxList'];
        if (taxListValue is String) {
          try {
            taxListValue = jsonDecode(taxListValue);
          } catch (e) {
            print('⚠️ [OrderApiModel] Failed to parse taxList JSON string: $e');
            taxListValue = null;
          }
        }
        if (taxListValue is List) {
          orderData['taxList'] = taxListValue;
        }
      }
      
      if (json['vehicle_information'] != null || json['vehicleInformation'] != null) {
        dynamic vehicleInfoValue = json['vehicle_information'] ?? json['vehicleInformation'];
        if (vehicleInfoValue is String) {
          try {
            vehicleInfoValue = jsonDecode(vehicleInfoValue);
          } catch (e) {
            print('⚠️ [OrderApiModel] Failed to parse vehicleInformation JSON string: $e');
            vehicleInfoValue = null;
          }
        }
        if (vehicleInfoValue is Map) {
          orderData['vehicleInformation'] = vehicleInfoValue;
        }
      }

      // Ensure required fields are present
      if (orderData['id'] == null || orderData['id'].toString().isEmpty) {
        print('❌ [OrderApiModel] Missing required field: id');
        return null;
      }
      
      if (orderData['status'] == null || orderData['status'].toString().isEmpty) {
        print('❌ [OrderApiModel] Missing required field: status');
        return null;
      }
      
      return OrderModel.fromJson(orderData);
    } catch (e, stackTrace) {
      print('❌ [OrderApiModel] Error converting order from API: $e');
      print('❌ [OrderApiModel] Stack trace: $stackTrace');
      print('❌ [OrderApiModel] JSON keys: ${json.keys.toList()}');
      return null;
    }
  }

  /// Helper to parse double from string or number
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }
}







