import 'dart:convert';
import 'dart:developer';

import 'package:customer/constant/constant.dart';
import 'package:customer/model/currency_model.dart';
import 'package:customer/model/language_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/services/localization_service.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/auth_service.dart';
import 'package:customer/utils/Preferences.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class GlobalSettingController extends GetxController {
  final ApiRepository _api = ApiRepository();
  @override
  void onInit() {
    // TODO: implement onInit
    notificationInit();
    getCurrentCurrency();

    super.onInit();
  }

  getCurrentCurrency() async {
    if (Preferences.getString(Preferences.languageCodeKey).toString().isNotEmpty) {
      LanguageModel languageModel = Constant.getLanguage();
      LocalizationService().changeLocale(languageModel.code.toString());
    } else {
      // Load languages from API
      try {
        final response = await ApiService.instance.get<List>(
          '/languages',
          requireAuth: false,
          parser: (data) {
            if (data is Map && data['data'] != null) {
              return data['data'] as List;
            }
            return data as List;
          },
        );
        
        if (response.success && response.data != null) {
          List<LanguageModel> languageList = (response.data as List)
              .map((json) => LanguageModel.fromJson(json as Map<String, dynamic>))
              .toList();
          
          if (languageList.isNotEmpty) {
            if (languageList.where((element) => element.isDefault == true).isNotEmpty) {
              LanguageModel languageModel = languageList.firstWhere((element) => element.isDefault == true);
              Preferences.setString(Preferences.languageCodeKey, jsonEncode(languageModel));
              LocalizationService().changeLocale(languageModel.code.toString());
            }
          }
        }
      } catch (e) {
        log('Error loading languages: $e');
      }
    }

    // Load currency from API
    try {
      final response = await ApiService.instance.get<Map<String, dynamic>>(
        '/currencies/default',
        requireAuth: false,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        Constant.currencyModel = CurrencyModel.fromJson(response.data!);
      } else {
        Constant.currencyModel = CurrencyModel(
          id: "", 
          code: "USD", 
          decimalDigits: 2, 
          enable: true, 
          name: "US Dollar", 
          symbol: "\$", 
          symbolAtRight: false
        );
      }
    } catch (e) {
      log('Error loading currency: $e');
      Constant.currencyModel = CurrencyModel(
        id: "", 
        code: "USD", 
        decimalDigits: 2, 
        enable: true, 
        name: "US Dollar", 
        symbol: "\$", 
        symbolAtRight: false
      );
    }
    
    // Load global settings from API
    try {
      final response = await ApiService.instance.get<Map<String, dynamic>>(
        '/mobile/settings',
        requireAuth: false,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (response.success && response.data != null) {
        final settings = response.data!;
        if (settings['map_api_key'] != null) {
          Constant.mapAPIKey = settings['map_api_key'].toString();
        }
        if (settings['map_type'] != null) {
          Constant.selectedMapType = settings['map_type'].toString();
        }
      }
    } catch (e) {
      log('Error loading settings: $e');
    }
    
    // Ensure API key is set (hardcoded fallback)
    if (Constant.mapAPIKey.isEmpty) {
      Constant.mapAPIKey = "AIzaSyASwJDSk7sZuegXqDWHfjPT1uEiIvl3VM0";
    }
    
    // Ensure map type is Google Maps (not OSM)
    if (Constant.selectedMapType == 'osm') {
      Constant.selectedMapType = 'google';
    }
  }

  NotificationService notificationService = NotificationService();

  notificationInit() {
    notificationService.initInfo().then((value) async {
      String token = await NotificationService.getToken();
      log(":::::::TOKEN:::::: $token");
      if (FirebaseAuth.instance.currentUser != null) {
        // Load user profile from API
        UserModel? profile = await _api.getCurrentUser();
        if (profile != null) {
          profile.fcmToken = token;
          // Update FCM token via API
          bool updated = await _api.updateProfile({'fcm_token': token});
          if (updated) {
            log('✅ Customer FCM token saved to backend successfully');
          } else {
            log('⚠️ Failed to save customer FCM token to backend');
          }
        }
      }
    });
  }
}
