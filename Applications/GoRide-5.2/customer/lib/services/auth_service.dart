import 'dart:convert';
import 'package:customer/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Service for handling authentication and JWT token exchange
class AuthService {
  static AuthService? _instance;
  static AuthService get instance {
    _instance ??= AuthService._();
    return _instance!;
  }

  AuthService._();

  final ApiService _apiService = ApiService.instance;

  /// Exchange Firebase token for JWT token
  /// This should be called after successful Firebase authentication
  Future<Map<String, dynamic>?> exchangeFirebaseTokenForJWT({
    required String userType, // 'customer' or 'driver'
    String? fullName,
    String? email,
    String? profilePic,
  }) async {
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        debugPrint('❌ [Auth] No Firebase user found');
        return null;
      }

      // Get Firebase ID token
      final firebaseToken = await firebaseUser.getIdToken();
      if (firebaseToken == null) {
        debugPrint('❌ [Auth] Failed to get Firebase token');
        return null;
      }

      // Get user phone number and country code from Firebase
      final phoneNumber = firebaseUser.phoneNumber ?? '';
      final countryCode = _extractCountryCode(phoneNumber);

      // Call API to exchange Firebase token for JWT
      final response = await _apiService.post<Map<String, dynamic>>(
        '/auth/login',
        body: {
          'firebase_token': firebaseToken,
          'user_type': userType,
          'phone_number': phoneNumber.replaceAll(countryCode, '').trim(),
          'country_code': countryCode,
          if (fullName != null) 'full_name': fullName,
          if (email != null) 'email': email,
          if (profilePic != null) 'profile_pic': profilePic,
        },
        requireAuth: false, // No auth needed for login
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final tokenData = response.data!;
        final jwtToken = tokenData['token'] as String?;
        final userData = tokenData['user'] as Map<String, dynamic>?;

        if (jwtToken != null) {
          // Store JWT token in ApiService
          final tokenSaved = await _apiService.setToken(
            jwtToken,
            userType: userType,
            userId: userData?['id']?.toString(),
          );

          if (tokenSaved) {
            // Verify token was saved by reading it back
            final verifyToken = await _apiService.getToken();
            if (verifyToken != null && verifyToken == jwtToken) {
              debugPrint('✅ [Auth] JWT token stored and verified successfully');
            } else {
              debugPrint('⚠️ [Auth] Token saved but verification failed. Retrying...');
              // Retry saving the token
              await _apiService.setToken(
                jwtToken,
                userType: userType,
                userId: userData?['id']?.toString(),
              );
              // Verify again
              final retryVerify = await _apiService.getToken();
              if (retryVerify != null && retryVerify == jwtToken) {
                debugPrint('✅ [Auth] JWT token stored successfully after retry');
              } else {
                debugPrint('❌ [Auth] Failed to verify token after retry');
              }
            }
          } else {
            debugPrint('❌ [Auth] Failed to save JWT token');
          }

          return tokenData;
        }
      }

      debugPrint('❌ [Auth] Failed to exchange token: ${response.message}');
      if (response.message.contains('Invalid Firebase token') || 
          response.message.contains('Token verification failed')) {
        debugPrint('⚠️ [Auth] Backend Firebase configuration issue. Please check backend Firebase Admin SDK setup.');
      }
      return null;
    } catch (e) {
      debugPrint('❌ [Auth] Error exchanging token: $e');
      return null;
    }
  }

  /// Refresh JWT token using Firebase token
  Future<bool> refreshToken({required String userType}) async {
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) return false;

      final firebaseToken = await firebaseUser.getIdToken();
      if (firebaseToken == null) return false;

      final response = await _apiService.post<Map<String, dynamic>>(
        '/auth/refresh',
        body: {
          'firebase_token': firebaseToken,
          'user_type': userType,
        },
        requireAuth: false,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final tokenData = response.data!;
        final jwtToken = tokenData['token'] as String?;

        if (jwtToken != null) {
          await _apiService.setToken(jwtToken, userType: userType);
          debugPrint('✅ [Auth] Token refreshed successfully');
          return true;
        }
      }

      return false;
    } catch (e) {
      debugPrint('❌ [Auth] Error refreshing token: $e');
      return false;
    }
  }

  /// Check if user is logged in (has valid token)
  static Future<bool> isLoggedIn() async {
    try {
      final token = await ApiService.instance.getToken();
      if (token == null || token.isEmpty) {
        return false;
      }
      
      // Also check if Firebase user exists
      final firebaseUser = FirebaseAuth.instance.currentUser;
      return firebaseUser != null;
    } catch (e) {
      debugPrint('❌ [Auth] Error checking login status: $e');
      return false;
    }
  }

  /// Logout - clear tokens
  Future<bool> logout() async {
    try {
      // Call logout endpoint (optional - JWT is stateless)
      await _apiService.post('/auth/logout', requireAuth: true);
      
      // Clear stored tokens
      await _apiService.clearToken();
      
      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();
      
      debugPrint('✅ [Auth] Logged out successfully');
      return true;
    } catch (e) {
      debugPrint('❌ [Auth] Error during logout: $e');
      // Still clear tokens even if API call fails
      await _apiService.clearToken();
      await FirebaseAuth.instance.signOut();
      return false;
    }
  }

  /// Extract country code from phone number
  String _extractCountryCode(String phoneNumber) {
    // Simple extraction - can be improved
    if (phoneNumber.startsWith('+')) {
      // Extract country code (usually 1-3 digits after +)
      final match = RegExp(r'^\+(\d{1,3})').firstMatch(phoneNumber);
      if (match != null) {
        return '+${match.group(1)}';
      }
    }
    return '+1'; // Default
  }

  /// Check if user is authenticated (has valid JWT token)
  Future<bool> isAuthenticated() async {
    final token = await _apiService.getToken();
    return token != null && token.isNotEmpty;
  }
}






