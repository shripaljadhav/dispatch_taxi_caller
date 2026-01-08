import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - not needed
import 'package:customer/model/intercity_order_model.dart';
import 'package:customer/model/order/location_lat_lng.dart';
import 'package:customer/model/order/positions.dart';

/// Intercity Order API model that converts backend API response to InterCityOrderModel
class IntercityOrderApiModel {
  static InterCityOrderModel? fromApiJson(Map<String, dynamic> json) {
    try {
      // Convert snake_case API fields to camelCase InterCityOrderModel fields
      final orderData = <String, dynamic>{};

      // Basic fields
      orderData['id'] = json['id']?.toString() ?? json['firebase_id']?.toString();
      orderData['userId'] = json['customer_id']?.toString();
      orderData['driverId'] = json['driver_id']?.toString();
      orderData['intercityServiceId'] = json['intercity_service_id']?.toString();
      
      // Location fields
      orderData['sourceLocationName'] = json['source_location_name'] ?? json['sourceLocationName'];
      orderData['sourceCity'] = json['source_city'] ?? json['sourceCity'];
      orderData['destinationLocationName'] = json['destination_location_name'] ?? json['destinationLocationName'];
      orderData['destinationCity'] = json['destination_city'] ?? json['destinationCity'];
      
      // Location coordinates
      if (json['source_latitude'] != null && json['source_longitude'] != null) {
        orderData['sourceLocationLAtLng'] = {
          'latitude': json['source_latitude'],
          'longitude': json['source_longitude'],
        };
      } else if (json['source_location'] != null) {
        orderData['sourceLocationLAtLng'] = json['source_location'];
      }
      
      if (json['destination_latitude'] != null && json['destination_longitude'] != null) {
        orderData['destinationLocationLAtLng'] = {
          'latitude': json['destination_latitude'],
          'longitude': json['destination_longitude'],
        };
      } else if (json['destination_location'] != null) {
        orderData['destinationLocationLAtLng'] = json['destination_location'];
      }

      // Payment fields
      orderData['paymentType'] = json['payment_type'] ?? json['paymentType'];
      orderData['paymentStatus'] = json['payment_status'] ?? json['paymentStatus'];
      
      // Rate fields
      orderData['offerRate'] = json['offer_rate']?.toString() ?? json['offerRate']?.toString();
      orderData['finalRate'] = json['final_rate']?.toString() ?? json['finalRate']?.toString();
      
      // Distance and duration
      orderData['distance'] = json['distance']?.toString();
      orderData['distanceType'] = json['distance_type'] ?? json['distanceType'] ?? 'km';
      
      // Status
      orderData['status'] = json['status'];
      
      // Parcel fields
      orderData['parcelWeight'] = json['parcel_weight']?.toString() ?? json['parcelWeight']?.toString();
      orderData['parcelDimension'] = json['parcel_dimension'] ?? json['parcelDimension'];
      orderData['parcelImage'] = json['parcel_image'] ?? json['parcelImage'];
      
      // Other fields
      orderData['otp'] = json['otp']?.toString();
      orderData['whenDates'] = json['when_dates'] ?? json['whenDates'];
      orderData['whenTime'] = json['when_time'] ?? json['whenTime'];
      orderData['numberOfPassenger'] = json['number_of_passenger']?.toString() ?? json['numberOfPassenger']?.toString();
      orderData['comments'] = json['comments'];
      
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
      if (json['created_at'] != null) {
        try {
          final date = DateTime.parse(json['created_at']);
          orderData['createdDate'] = date;
        } catch (e) {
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

      // Nested objects
      if (json['intercity_service'] != null) {
        orderData['intercityService'] = json['intercity_service'];
      }
      
      if (json['freight_vehicle'] != null) {
        orderData['freightVehicle'] = json['freight_vehicle'];
      }
      
      if (json['admin_commission'] != null || json['adminCommission'] != null) {
        orderData['adminCommission'] = json['admin_commission'] ?? json['adminCommission'];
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

      return InterCityOrderModel.fromJson(orderData);
    } catch (e) {
      print('Error converting intercity order from API: $e');
      return null;
    }
  }
}









