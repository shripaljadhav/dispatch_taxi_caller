import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class ApiService {
  static const String baseUrl =
      'https://drogenidesoftwares.com/dispatch/admin/api';
  static String? _authToken;

  static void setAuthToken(String token) {
    _authToken = token;
  }

  static Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_authToken != null) 'Authorization': 'Bearer $_authToken',
    };
  }

  /// Get nearby ride requests
  static Future<List<Order>> getNearbyOrders({
    required double latitude,
    required double longitude,
    double? radius,
  }) async {
    final uri = Uri.parse('$baseUrl/mobile/driver/nearby-orders')
        .replace(queryParameters: {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      if (radius != null) 'radius': radius.toString(),
    });

    final response = await http.get(uri, headers: _getHeaders());

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success']) {
        final List<dynamic> ordersJson = data['data'];
        return ordersJson.map((json) => Order.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch nearby orders');
      }
    } else if (response.statusCode == 401) {
      throw Exception('Authentication required');
    } else {
      throw Exception('Failed to fetch nearby orders: ${response.statusCode}');
    }
  }

  /// Accept a ride request
  static Future<void> acceptOrder({
    required String orderId,
    required double driverLatitude,
    required double driverLongitude,
  }) async {
    final uri = Uri.parse('$baseUrl/mobile/driver/orders/$orderId/accept');

    final response = await http.post(
      uri,
      headers: _getHeaders(),
      body: json.encode({
        'driver_latitude': driverLatitude,
        'driver_longitude': driverLongitude,
      }),
    );

    final data = json.decode(response.body);

    if (response.statusCode == 200 && data['success']) {
      // Success
      return;
    } else if (response.statusCode == 409) {
      // Ride already accepted by another driver
      throw ApiException(
        message: data['message'] ?? 'Ride already accepted by another driver',
        code: data['error_code'] ?? 'RIDE_ALREADY_ACCEPTED',
      );
    } else if (response.statusCode == 404) {
      // Order not found
      throw ApiException(
        message: data['message'] ?? 'Order not found',
        code: data['error_code'] ?? 'ORDER_NOT_FOUND',
      );
    } else if (response.statusCode == 403) {
      // Not eligible
      throw ApiException(
        message: data['message'] ?? 'Not eligible for this ride',
        code: data['error_code'] ?? 'FORBIDDEN',
      );
    } else {
      throw ApiException(
        message: data['message'] ?? 'Failed to accept ride',
        code: 'UNKNOWN_ERROR',
      );
    }
  }

  /// Reject a ride request
  static Future<void> rejectOrder({
    required String orderId,
    String? reason,
  }) async {
    final uri = Uri.parse('$baseUrl/mobile/driver/orders/$orderId/reject');

    final response = await http.post(
      uri,
      headers: _getHeaders(),
      body: json.encode({
        if (reason != null) 'reason': reason,
      }),
    );

    final data = json.decode(response.body);

    if (response.statusCode == 200 && data['success']) {
      return;
    } else {
      throw Exception(data['message'] ?? 'Failed to reject ride');
    }
  }

  /// Update driver online status
  static Future<void> updateOnlineStatus(bool isOnline) async {
    final uri = Uri.parse('$baseUrl/mobile/driver/status');

    final response = await http.post(
      uri,
      headers: _getHeaders(),
      body: json.encode({
        'is_online': isOnline,
      }),
    );

    final data = json.decode(response.body);

    if (response.statusCode != 200 || !data['success']) {
      throw Exception(data['message'] ?? 'Failed to update status');
    }
  }
}

class ApiException implements Exception {
  final String message;
  final String code;

  ApiException({required this.message, required this.code});

  @override
  String toString() => message;
}
