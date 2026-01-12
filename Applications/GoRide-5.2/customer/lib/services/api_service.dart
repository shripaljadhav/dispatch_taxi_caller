import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:customer/constant/constant.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Centralized API service for making HTTP requests to Laravel backend
/// Handles authentication, error handling, and response parsing
class ApiService {
  static ApiService? _instance;
  static ApiService get instance {
    _instance ??= ApiService._();
    return _instance!;
  }

  ApiService._();

  // Base URL - Server API endpoint
  // Server URL: http://3.25.153.29/api
  // For local testing, use: http://localhost:8000/api or http://10.0.2.2:8000/api (Android emulator)
  // To switch: Change the baseUrl below or use environment variables
  static const String baseUrl = 'http://3.25.153.29/api';
  // static const String baseUrl = 'http://10.0.2.2:8000/api'; // For Android emulator local testing
  // static const String baseUrl = 'http://localhost:8000/api'; // For iOS simulator local testing
  
  // Token storage key
  static const String _tokenKey = 'api_auth_token';
  static const String _userTypeKey = 'api_user_type'; // 'customer' or 'driver'
  static const String _userIdKey = 'api_user_id';
  
  // Token refresh lock to prevent multiple simultaneous refresh attempts
  bool _isRefreshing = false;
  final List<Completer<void>> _refreshWaiters = [];

  /// Get stored authentication token
  Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token != null && token.isNotEmpty) {
        debugPrint('🔑 [API] Token retrieved successfully (length: ${token.length})');
      } else {
        debugPrint('⚠️ [API] No token found in SharedPreferences');
      }
      return token;
    } catch (e) {
      debugPrint('❌ [API] Error getting token: $e');
      return null;
    }
  }

  /// Store authentication token
  Future<bool> setToken(String token, {String? userType, String? userId}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      if (userType != null) {
        await prefs.setString(_userTypeKey, userType);
      }
      if (userId != null) {
        await prefs.setString(_userIdKey, userId);
      }
      // Force commit to ensure token is persisted
      await prefs.reload();
      debugPrint('✅ [API] Token stored successfully (length: ${token.length})');
      return true;
    } catch (e) {
      debugPrint('❌ [API] Error storing token: $e');
      return false;
    }
  }

  /// Clear stored authentication token
  Future<bool> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userTypeKey);
      await prefs.remove(_userIdKey);
      return true;
    } catch (e) {
      debugPrint('Error clearing token: $e');
      return false;
    }
  }

  /// Get stored user ID
  /// If not found in SharedPreferences, fetches from API
  Future<String?> getUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString(_userIdKey);
      if (userId != null && userId.isNotEmpty) {
        debugPrint('✅ [API] UserId retrieved from SharedPreferences: $userId');
        return userId;
      }
      
      // If not in SharedPreferences, try to get from API
      debugPrint('⚠️ [API] UserId not found in SharedPreferences, fetching from API...');
      try {
        final token = await getToken();
        if (token != null) {
          final userUri = Uri.parse('$baseUrl/mobile/customer/profile');
          final userResponse = await http.get(
            userUri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          ).timeout(const Duration(seconds: 5));
          
          if (userResponse.statusCode == 200) {
            final userData = jsonDecode(userResponse.body);
            if (userData is Map<String, dynamic> && userData['success'] == true) {
              final user = userData['data'];
              final apiUserId = user['id']?.toString();
              if (apiUserId != null && apiUserId.isNotEmpty) {
                // Store it for future use
                await prefs.setString(_userIdKey, apiUserId);
                debugPrint('✅ [API] UserId fetched from API and stored: $apiUserId');
                return apiUserId;
              }
            }
          }
        }
      } catch (e) {
        debugPrint('⚠️ [API] Could not fetch userId from API: $e');
      }
      
      debugPrint('❌ [API] UserId not available');
      return null;
    } catch (e) {
      debugPrint('❌ [API] Error getting userId: $e');
      return null;
    }
  }

  /// Build headers with authentication token
  Future<Map<String, String>> _buildHeaders({
    Map<String, String>? additionalHeaders,
    bool includeAuth = true,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
        debugPrint('🔑 [API] Authorization header added (token length: ${token.length})');
      } else {
        debugPrint('⚠️ [API] No token found - request will be unauthenticated');
      }
    }

    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }

    return headers;
  }

  /// Refresh authentication token using Firebase
  Future<bool> _refreshToken() async {
    // If already refreshing, wait for it to complete
    if (_isRefreshing) {
      final completer = Completer<void>();
      _refreshWaiters.add(completer);
      await completer.future;
      return true; // Assume success if another refresh succeeded
    }

    _isRefreshing = true;
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        debugPrint('❌ [API] No Firebase user for token refresh');
        return false;
      }

      final firebaseToken = await firebaseUser.getIdToken(true); // Force refresh
      if (firebaseToken == null) {
        debugPrint('❌ [API] Failed to get Firebase token for refresh');
        return false;
      }

      // Get user type from stored preferences
      final prefs = await SharedPreferences.getInstance();
      final userType = prefs.getString(_userTypeKey) ?? 'customer';

      // Extract phone number and country code from Firebase user
      String? phoneNumber = firebaseUser.phoneNumber;
      String countryCode = '+1'; // Default
      String phoneNumberOnly = '';
      
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        // Extract country code from phone number (simple extraction)
        if (phoneNumber.startsWith('+')) {
          // Find where country code ends (usually 1-3 digits after +)
          int codeEnd = 1;
          while (codeEnd < phoneNumber.length && codeEnd < 4 && 
                 phoneNumber[codeEnd].codeUnitAt(0) >= 48 && 
                 phoneNumber[codeEnd].codeUnitAt(0) <= 57) {
            codeEnd++;
          }
          countryCode = phoneNumber.substring(0, codeEnd);
          phoneNumberOnly = phoneNumber.substring(codeEnd).trim();
        } else {
          phoneNumberOnly = phoneNumber;
        }
      } else {
        // Try to get from stored user ID and make API call
        try {
          final userId = await getUserId();
          final currentToken = await getToken();
          if (userId != null && currentToken != null) {
            // Make API call to get user profile
            final userUri = Uri.parse('$baseUrl/mobile/customer/profile');
            final userResponse = await http.get(
              userUri,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $currentToken',
              },
            ).timeout(const Duration(seconds: 5));
            
            if (userResponse.statusCode == 200) {
              final userData = jsonDecode(userResponse.body);
              if (userData is Map<String, dynamic> && userData['success'] == true) {
                final user = userData['data'];
                phoneNumberOnly = user['phoneNumber']?.toString() ?? '';
                countryCode = user['countryCode']?.toString() ?? '+1';
              }
            }
          }
        } catch (e) {
          debugPrint('⚠️ [API] Could not get user profile for refresh: $e');
        }
      }

      if (phoneNumberOnly.isEmpty) {
        debugPrint('❌ [API] Cannot refresh token: phone number not available');
        return false;
      }

      // Call refresh endpoint
      final refreshUri = Uri.parse('$baseUrl/auth/refresh');
      final response = await http.post(
        refreshUri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'firebase_token': firebaseToken,
          'user_type': userType,
          'phone_number': phoneNumberOnly,
          'country_code': countryCode,
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw ApiException('Token refresh timeout', 408);
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData is Map<String, dynamic> && jsonData['success'] == true) {
          final tokenData = jsonData['data'] ?? jsonData;
          final jwtToken = tokenData['token'] as String?;
          
          if (jwtToken != null) {
            await setToken(jwtToken, userType: userType);
            debugPrint('✅ [API] Token refreshed successfully');
            
            // Notify all waiters
            for (var waiter in _refreshWaiters) {
              waiter.complete();
            }
            _refreshWaiters.clear();
            
            return true;
          }
        }
      }

      debugPrint('❌ [API] Token refresh failed: ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('❌ [API] Error refreshing token: $e');
      
      // Notify all waiters of failure
      for (var waiter in _refreshWaiters) {
        waiter.completeError(e);
      }
      _refreshWaiters.clear();
      
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  /// Internal method to make request with automatic retry on 401
  Future<ApiResponse<T>> _makeRequestWithRetry<T>(
    Future<ApiResponse<T>> Function() request, {
    bool requireAuth = true,
    bool retryOn401 = true,
  }) async {
    try {
      return await request();
    } on ApiException catch (e) {
      // If 401 and auth is required, try refreshing token and retry once
      if (e.statusCode == 401 && requireAuth && retryOn401) {
        debugPrint('🔄 [API] Got 401, attempting token refresh...');
        
        final refreshed = await _refreshToken();
        if (refreshed) {
          debugPrint('🔄 [API] Token refreshed, retrying request...');
          // Retry the request once after refresh
          try {
            return await request();
          } catch (retryError) {
            if (retryError is ApiException && retryError.statusCode == 401) {
              debugPrint('❌ [API] Still getting 401 after token refresh, clearing token');
              await clearToken();
            }
            rethrow;
          }
        } else {
          debugPrint('❌ [API] Token refresh failed, clearing token');
          await clearToken();
        }
      }
      rethrow;
    } on SocketException {
      throw ApiException('No internet connection', 0);
    } on HttpException catch (e) {
      throw ApiException('HTTP error: ${e.message}', 500);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e', 500);
    }
  }

  /// Make GET request with automatic token refresh on 401
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    bool requireAuth = true,
    T Function(dynamic)? parser,
    bool retryOn401 = true, // Auto-retry on 401 after token refresh
  }) async {
    return _makeRequestWithRetry<T>(
      () async {
        // Ensure endpoint starts with / for proper URL construction
        final normalizedEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
        var uri = Uri.parse('$baseUrl$normalizedEndpoint');
        if (queryParams != null && queryParams.isNotEmpty) {
          uri = uri.replace(queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())));
        }

        final headers = await _buildHeaders(includeAuth: requireAuth);
        
        debugPrint('🔵 [API] GET $uri');
        if (requireAuth) {
          final token = await getToken();
          if (token != null) {
            debugPrint('🔑 [API] Token present (length: ${token.length}), Authorization header should be included');
          } else {
            debugPrint('⚠️ [API] WARNING: requireAuth=true but no token found! Request may fail with 401');
          }
        }
        
        final response = await http.get(uri, headers: headers).timeout(
          const Duration(seconds: 60), // Increased timeout
          onTimeout: () {
            throw ApiException('Request timeout', 408);
          },
        );

        return _handleResponse<T>(response, parser: parser);
      },
      requireAuth: requireAuth,
      retryOn401: retryOn401,
    );
  }

  /// Make POST request with automatic token refresh on 401
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
    T Function(dynamic)? parser,
    bool retryOn401 = true,
  }) async {
    return _makeRequestWithRetry<T>(
      () async {
        // Ensure endpoint starts with / for proper URL construction
        final normalizedEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
        final uri = Uri.parse('$baseUrl$normalizedEndpoint');
        final headers = await _buildHeaders(includeAuth: requireAuth);
        
        debugPrint('🟢 [API] POST $uri');
        if (body != null) {
          debugPrint('📦 [API] Body: ${jsonEncode(body)}');
        }

        final response = await http.post(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        ).timeout(
          const Duration(seconds: 60), // Increased timeout
          onTimeout: () {
            throw ApiException('Request timeout', 408);
          },
        );

        return _handleResponse<T>(response, parser: parser);
      },
      requireAuth: requireAuth,
      retryOn401: retryOn401,
    );
  }

  /// Make PUT request with automatic token refresh on 401
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
    T Function(dynamic)? parser,
    bool retryOn401 = true,
  }) async {
    return _makeRequestWithRetry<T>(
      () async {
        // Ensure endpoint starts with / for proper URL construction
        final normalizedEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
        final uri = Uri.parse('$baseUrl$normalizedEndpoint');
        final headers = await _buildHeaders(includeAuth: requireAuth);
        
        debugPrint('🟡 [API] PUT $uri');
        if (body != null) {
          debugPrint('📦 [API] Body: ${jsonEncode(body)}');
        }
        if (requireAuth) {
          final token = await getToken();
          if (token != null) {
            debugPrint('🔑 [API] Token present (length: ${token.length}), Authorization header should be included');
          } else {
            debugPrint('⚠️ [API] WARNING: requireAuth=true but no token found! Request may fail with 401');
          }
        }

        final response = await http.put(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        ).timeout(
          const Duration(seconds: 60), // Increased timeout
          onTimeout: () {
            throw ApiException('Request timeout', 408);
          },
        );

        return _handleResponse<T>(response, parser: parser);
      },
      requireAuth: requireAuth,
      retryOn401: retryOn401,
    );
  }

  /// Make DELETE request with automatic token refresh on 401
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    bool requireAuth = true,
    T Function(dynamic)? parser,
    bool retryOn401 = true,
  }) async {
    return _makeRequestWithRetry<T>(
      () async {
        // Ensure endpoint starts with / for proper URL construction
        final normalizedEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
        final uri = Uri.parse('$baseUrl$normalizedEndpoint');
        final headers = await _buildHeaders(includeAuth: requireAuth);
        
        debugPrint('🔴 [API] DELETE $uri');

        final response = await http.delete(
          uri,
          headers: headers,
        ).timeout(
          const Duration(seconds: 60), // Increased timeout
          onTimeout: () {
            throw ApiException('Request timeout', 408);
          },
        );

        return _handleResponse<T>(response, parser: parser);
      },
      requireAuth: requireAuth,
      retryOn401: retryOn401,
    );
  }

  /// Handle HTTP response and parse JSON
  ApiResponse<T> _handleResponse<T>(
    http.Response response, {
    T Function(dynamic)? parser,
  }) {
    debugPrint('📥 [API] Response ${response.statusCode}: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');

    // Handle non-JSON responses
    if (response.headers['content-type']?.contains('application/json') != true) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse<T>(
          success: true,
          data: response.body as T?,
          message: 'Success',
        );
      } else {
        throw ApiException('Server error', response.statusCode);
      }
    }

    try {
      final jsonData = jsonDecode(response.body);

      // Handle Laravel API response format
      if (jsonData is Map<String, dynamic>) {
        final success = jsonData['success'] ?? (response.statusCode >= 200 && response.statusCode < 300);
        final message = jsonData['message'] ?? (success ? 'Success' : 'Error');
        final data = jsonData['data'] ?? jsonData;

        if (!success || response.statusCode >= 400) {
          // Handle validation errors
          if (jsonData['errors'] != null) {
            final errors = jsonData['errors'] as Map<String, dynamic>;
            final errorMessages = errors.values
                .expand((e) => e is List ? e : [e])
                .map((e) => e.toString())
                .join(', ');
            throw ApiException(errorMessages.isNotEmpty ? errorMessages : message, response.statusCode);
          }
          throw ApiException(message, response.statusCode);
        }

        // Parse data if parser provided
        T? parsedData;
        if (parser != null && data != null) {
          try {
            parsedData = parser(data);
          } catch (e) {
            debugPrint('⚠️ [API] Parser error: $e');
            // Return raw data if parser fails
            parsedData = data as T?;
          }
        } else {
          parsedData = data as T?;
        }

        return ApiResponse<T>(
          success: true,
          data: parsedData,
          message: message,
        );
      } else {
        // Direct data response (not wrapped)
        T? parsedData;
        if (parser != null) {
          try {
            parsedData = parser(jsonData);
          } catch (e) {
            debugPrint('⚠️ [API] Parser error: $e');
            parsedData = jsonData as T?;
          }
        } else {
          parsedData = jsonData as T?;
        }

        return ApiResponse<T>(
          success: response.statusCode >= 200 && response.statusCode < 300,
          data: parsedData,
          message: 'Success',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      debugPrint('❌ [API] JSON parse error: $e');
      throw ApiException('Failed to parse response: $e', response.statusCode);
    }
  }

  /// Retry request with exponential backoff
  Future<ApiResponse<T>> retryRequest<T>(
    Future<ApiResponse<T>> Function() request, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
  }) async {
    int attempt = 0;
    Duration delay = initialDelay;

    while (attempt < maxRetries) {
      try {
        return await request();
      } catch (e) {
        attempt++;
        if (attempt >= maxRetries) {
          rethrow;
        }

        // Don't retry on client errors (4xx) except 408 (timeout)
        if (e is ApiException && e.statusCode >= 400 && e.statusCode < 500 && e.statusCode != 408) {
          rethrow;
        }

        debugPrint('🔄 [API] Retry attempt $attempt/$maxRetries after ${delay.inSeconds}s');
        await Future.delayed(delay);
        delay = Duration(seconds: delay.inSeconds * 2); // Exponential backoff
      }
    }

    throw ApiException('Max retries exceeded', 500);
  }
}

/// API Response wrapper
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String message;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.success,
    this.data,
    required this.message,
    this.errors,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? parser) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      data: parser != null && json['data'] != null ? parser(json['data']) : json['data'] as T?,
      message: json['message'] ?? '',
      errors: json['errors'] as Map<String, dynamic>?,
    );
  }
}

/// API Exception
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}






