import 'dart:convert';
import 'dart:developer';

import 'package:driver/constant/constant.dart';
import 'package:driver/model/currency_model.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/language_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/localization_service.dart';
import 'package:driver/utils/Preferences.dart';
import 'package:driver/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class GlobalSettingController extends GetxController {
  final ApiRepository _api = ApiRepository();
  RxBool isLoading = true.obs;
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
      }
    } catch (e) {
      log('Error loading settings: $e');
    }

    isLoading.value = false;
    update();
  }

  NotificationService notificationService = NotificationService();

  notificationInit() {
    notificationService.initInfo().then((value) async {
      String token = await NotificationService.getToken();
      log(":::::::TOKEN:::::: $token");

      if (FirebaseAuth.instance.currentUser != null) {
        // Save FCM token to Laravel backend via API
        try {
          final response = await ApiService.instance.put<Map<String, dynamic>>(
            '/mobile/driver/profile',
            body: {
              'fcm_token': token,
            },
            requireAuth: true,
            parser: (data) => data as Map<String, dynamic>,
          );

          if (response.success) {
            log('✅ FCM token saved to backend successfully');
          } else {
            log('⚠️ Failed to save FCM token to backend: ${response.message}');
          }
        } catch (e) {
          log('❌ Error saving FCM token to backend: $e');
        }
      }
    });
  }
}
