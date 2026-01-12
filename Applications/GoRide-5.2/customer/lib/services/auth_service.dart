import 'dart:async';
import 'dart:convert';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/api_repository.dart';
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
    String? phoneNumber, // Optional: phone number if Firebase user is not available
    String? countryCode, // Optional: country code if Firebase user is not available
  }) async {
    try {
      var firebaseUser = FirebaseAuth.instance.currentUser;
      
      // If no Firebase user, try to get user from auth state changes
      if (firebaseUser == null) {
        debugPrint('⚠️ [Auth] No current Firebase user, checking auth state...');
        
        // Listen to auth state changes for a short time
        final completer = Completer<User?>();
        late StreamSubscription authSubscription;
        
        authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
          if (user != null && !completer.isCompleted) {
            completer.complete(user);
          }
        });
        
        // Wait up to 2 seconds for auth state to update
        try {
          firebaseUser = await completer.future.timeout(
            const Duration(seconds: 2),
            onTimeout: () {
              debugPrint('⚠️ [Auth] Auth state check timed out');
              return null;
            },
          );
        } catch (e) {
          debugPrint('⚠️ [Auth] Error waiting for auth state: $e');
        } finally {
          await authSubscription.cancel();
        }
        
        // If still no user, check current user again
        if (firebaseUser == null) {
          firebaseUser = FirebaseAuth.instance.currentUser;
        }
      }
      
      if (firebaseUser == null) {
        debugPrint('❌ [Auth] No Firebase user found after checking auth state');
        debugPrint('   Phone: $phoneNumber, Country: $countryCode');
        debugPrint('   This usually means the user needs to verify OTP again');
        return null;
      }

      // Get Firebase ID token
      final firebaseToken = await firebaseUser.getIdToken();
      if (firebaseToken == null) {
        debugPrint('❌ [Auth] Failed to get Firebase token');
        return null;
      }

      // Prioritize provided phone number and country code over Firebase values
      // This ensures consistency with what the user entered in the UI
      String finalCountryCode;
      String phoneNumberOnly;
      
      if (phoneNumber != null && phoneNumber.isNotEmpty && 
          countryCode != null && countryCode.isNotEmpty) {
        // Use provided values directly (most reliable)
        finalCountryCode = countryCode;
        phoneNumberOnly = phoneNumber.trim();
        debugPrint('✅ [Auth] Using provided values - Phone: $phoneNumberOnly, Country: $finalCountryCode');
      } else {
        // Fallback to Firebase phone number
        String finalPhoneNumber = firebaseUser.phoneNumber ?? phoneNumber ?? '';
        
        // Determine country code
        if (countryCode != null && countryCode.isNotEmpty) {
          finalCountryCode = countryCode;
          debugPrint('✅ [Auth] Using provided country code: $finalCountryCode');
        } else {
          // Extract from phone number
          finalCountryCode = _extractCountryCode(finalPhoneNumber);
          debugPrint('✅ [Auth] Extracted country code: $finalCountryCode from $finalPhoneNumber');
        }
        
        // Strip country code from phone number
        phoneNumberOnly = finalPhoneNumber;
        if (phoneNumberOnly.startsWith(finalCountryCode)) {
          phoneNumberOnly = phoneNumberOnly.substring(finalCountryCode.length).trim();
        } else if (phoneNumberOnly.startsWith('+')) {
          // If phone number has a different country code, extract it properly
          final extractedCode = _extractCountryCode(phoneNumberOnly);
          if (phoneNumberOnly.startsWith(extractedCode)) {
            phoneNumberOnly = phoneNumberOnly.substring(extractedCode.length).trim();
            // Update country code to match what was actually in the phone number
            if (countryCode == null || countryCode.isEmpty) {
              finalCountryCode = extractedCode;
            }
          }
        }
        
        debugPrint('📞 [Auth] Processed from Firebase - Phone: $phoneNumberOnly, Country: $finalCountryCode');
      }
      
      // Ensure country code starts with +
      if (!finalCountryCode.startsWith('+')) {
        finalCountryCode = '+$finalCountryCode';
      }
      
      // Remove any leading zeros from phone number
      phoneNumberOnly = phoneNumberOnly.replaceFirst(RegExp(r'^0+'), '');
      
      debugPrint('📞 [Auth] Final values being sent - Phone: $phoneNumberOnly, Country: $finalCountryCode');

      // Call API to exchange Firebase token for JWT
      final response = await _apiService.post<Map<String, dynamic>>(
        '/auth/login',
        body: {
          'firebase_token': firebaseToken,
          'user_type': userType,
          'phone_number': phoneNumberOnly,
          'country_code': finalCountryCode,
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

      final firebaseToken = await firebaseUser.getIdToken(true); // Force refresh
      if (firebaseToken == null) return false;

      // Extract phone number and country code from Firebase user
      String? phoneNumber = firebaseUser.phoneNumber;
      String countryCode = '+1'; // Default
      String phoneNumberOnly = '';
      
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        // Extract country code from phone number
        countryCode = _extractCountryCode(phoneNumber);
        phoneNumberOnly = phoneNumber;
        if (phoneNumberOnly.startsWith(countryCode)) {
          phoneNumberOnly = phoneNumberOnly.substring(countryCode.length).trim();
        } else if (phoneNumberOnly.startsWith('+')) {
          final extractedCode = _extractCountryCode(phoneNumberOnly);
          if (phoneNumberOnly.startsWith(extractedCode)) {
            phoneNumberOnly = phoneNumberOnly.substring(extractedCode.length).trim();
          }
        }
      } else {
        // Try to get from stored user profile
        try {
          final currentUser = await ApiRepository().getCurrentUser();
          if (currentUser != null) {
            phoneNumberOnly = currentUser.phoneNumber ?? '';
            countryCode = currentUser.countryCode ?? '+1';
          }
        } catch (e) {
          debugPrint('⚠️ [Auth] Could not get user profile for refresh: $e');
        }
      }

      if (phoneNumberOnly.isEmpty) {
        debugPrint('❌ [Auth] Cannot refresh token: phone number not available');
        return false;
      }

      final response = await _apiService.post<Map<String, dynamic>>(
        '/auth/refresh',
        body: {
          'firebase_token': firebaseToken,
          'user_type': userType,
          'phone_number': phoneNumberOnly,
          'country_code': countryCode,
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
  /// Uses common country codes to avoid incorrect extraction (e.g., +91 vs +919)
  String _extractCountryCode(String phoneNumber) {
    if (!phoneNumber.startsWith('+')) {
      return '+1'; // Default if no + prefix
    }
    
    // Common country codes (1-3 digits) - ordered by length to match longer codes first
    final commonCountryCodes = [
      '+1',    // USA/Canada
      '+7',    // Russia/Kazakhstan
      '+20',   // Egypt
      '+27',   // South Africa
      '+30',   // Greece
      '+31',   // Netherlands
      '+32',   // Belgium
      '+33',   // France
      '+34',   // Spain
      '+36',   // Hungary
      '+39',   // Italy
      '+40',   // Romania
      '+41',   // Switzerland
      '+43',   // Austria
      '+44',   // UK
      '+45',   // Denmark
      '+46',   // Sweden
      '+47',   // Norway
      '+48',   // Poland
      '+49',   // Germany
      '+51',   // Peru
      '+52',   // Mexico
      '+53',   // Cuba
      '+54',   // Argentina
      '+55',   // Brazil
      '+56',   // Chile
      '+57',   // Colombia
      '+58',   // Venezuela
      '+60',   // Malaysia
      '+61',   // Australia
      '+62',   // Indonesia
      '+63',   // Philippines
      '+64',   // New Zealand
      '+65',   // Singapore
      '+66',   // Thailand
      '+81',   // Japan
      '+82',   // South Korea
      '+84',   // Vietnam
      '+86',   // China
      '+90',   // Turkey
      '+91',   // India
      '+92',   // Pakistan
      '+93',   // Afghanistan
      '+94',   // Sri Lanka
      '+95',   // Myanmar
      '+98',   // Iran
      '+212',  // Morocco
      '+213',  // Algeria
      '+216',  // Tunisia
      '+218',  // Libya
      '+220',  // Gambia
      '+221',  // Senegal
      '+222',  // Mauritania
      '+223',  // Mali
      '+224',  // Guinea
      '+225',  // Ivory Coast
      '+226',  // Burkina Faso
      '+227',  // Niger
      '+228',  // Togo
      '+229',  // Benin
      '+230',  // Mauritius
      '+231',  // Liberia
      '+232',  // Sierra Leone
      '+233',  // Ghana
      '+234',  // Nigeria
      '+235',  // Chad
      '+236',  // Central African Republic
      '+237',  // Cameroon
      '+238',  // Cape Verde
      '+239',  // São Tomé and Príncipe
      '+240',  // Equatorial Guinea
      '+241',  // Gabon
      '+242',  // Republic of the Congo
      '+243',  // Democratic Republic of the Congo
      '+244',  // Angola
      '+245',  // Guinea-Bissau
      '+246',  // British Indian Ocean Territory
      '+248',  // Seychelles
      '+249',  // Sudan
      '+250',  // Rwanda
      '+251',  // Ethiopia
      '+252',  // Somalia
      '+253',  // Djibouti
      '+254',  // Kenya
      '+255',  // Tanzania
      '+256',  // Uganda
      '+257',  // Burundi
      '+258',  // Mozambique
      '+260',  // Zambia
      '+261',  // Madagascar
      '+262',  // Réunion/Mayotte
      '+263',  // Zimbabwe
      '+264',  // Namibia
      '+265',  // Malawi
      '+266',  // Lesotho
      '+267',  // Botswana
      '+268',  // Eswatini
      '+269',  // Comoros
      '+290',  // Saint Helena
      '+291',  // Eritrea
      '+297',  // Aruba
      '+298',  // Faroe Islands
      '+299',  // Greenland
      '+350',  // Gibraltar
      '+351',  // Portugal
      '+352',  // Luxembourg
      '+353',  // Ireland
      '+354',  // Iceland
      '+355',  // Albania
      '+356',  // Malta
      '+357',  // Cyprus
      '+358',  // Finland
      '+359',  // Bulgaria
      '+370',  // Lithuania
      '+371',  // Latvia
      '+372',  // Estonia
      '+373',  // Moldova
      '+374',  // Armenia
      '+375',  // Belarus
      '+376',  // Andorra
      '+377',  // Monaco
      '+378',  // San Marino
      '+380',  // Ukraine
      '+381',  // Serbia
      '+382',  // Montenegro
      '+383',  // Kosovo
      '+385',   // Croatia
      '+386',   // Slovenia
      '+387',   // Bosnia and Herzegovina
      '+389',   // North Macedonia
      '+420',   // Czech Republic
      '+421',   // Slovakia
      '+423',   // Liechtenstein
      '+500',   // Falkland Islands
      '+501',   // Belize
      '+502',   // Guatemala
      '+503',   // El Salvador
      '+504',   // Honduras
      '+505',   // Nicaragua
      '+506',   // Costa Rica
      '+507',   // Panama
      '+508',   // Saint Pierre and Miquelon
      '+509',   // Haiti
      '+590',   // Guadeloupe
      '+591',   // Bolivia
      '+592',   // Guyana
      '+593',   // Ecuador
      '+594',   // French Guiana
      '+595',   // Paraguay
      '+596',   // Martinique
      '+597',   // Suriname
      '+598',   // Uruguay
      '+599',   // Netherlands Antilles
      '+670',   // East Timor
      '+672',   // Australian External Territories
      '+673',   // Brunei
      '+674',   // Nauru
      '+675',   // Papua New Guinea
      '+676',   // Tonga
      '+677',   // Solomon Islands
      '+678',   // Vanuatu
      '+679',   // Fiji
      '+680',   // Palau
      '+681',   // Wallis and Futuna
      '+682',   // Cook Islands
      '+683',   // Niue
      '+685',   // Samoa
      '+686',   // Kiribati
      '+687',   // New Caledonia
      '+688',   // Tuvalu
      '+689',   // French Polynesia
      '+690',   // Tokelau
      '+691',   // Micronesia
      '+692',   // Marshall Islands
      '+850',   // North Korea
      '+852',   // Hong Kong
      '+853',   // Macau
      '+855',   // Cambodia
      '+856',   // Laos
      '+880',   // Bangladesh
      '+886',   // Taiwan
      '+960',   // Maldives
      '+961',   // Lebanon
      '+962',   // Jordan
      '+963',   // Syria
      '+964',   // Iraq
      '+965',   // Kuwait
      '+966',   // Saudi Arabia
      '+967',   // Yemen
      '+968',   // Oman
      '+970',   // Palestine
      '+971',   // UAE
      '+972',   // Israel
      '+973',   // Bahrain
      '+974',   // Qatar
      '+975',   // Bhutan
      '+976',   // Mongolia
      '+977',   // Nepal
      '+992',   // Tajikistan
      '+993',   // Turkmenistan
      '+994',   // Azerbaijan
      '+995',   // Georgia
      '+996',   // Kyrgyzstan
      '+998',   // Uzbekistan
    ];
    
    // Try to match known country codes first (longest first to avoid partial matches)
    for (final code in commonCountryCodes.reversed) {
      if (phoneNumber.startsWith(code)) {
        return code;
      }
    }
    
    // Fallback: extract 1-3 digits after +
    final match = RegExp(r'^\+(\d{1,3})').firstMatch(phoneNumber);
    if (match != null) {
      return '+${match.group(1)}';
    }
    
    return '+1'; // Default
  }

  /// Check if user is authenticated (has valid JWT token)
  Future<bool> isAuthenticated() async {
    final token = await _apiService.getToken();
    return token != null && token.isNotEmpty;
  }
}






