import 'package:customer/constant/constant.dart';
import 'package:customer/model/language_model.dart';
import 'package:customer/utils/Preferences.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingController extends GetxController {
  @override
  void onInit() {
    // TODO: implement onInit
    getLanguage();
    super.onInit();
  }

  RxBool isLoading = true.obs;
  RxList<LanguageModel> languageList = <LanguageModel>[].obs;
  RxList<String> modeList = <String>['Light mode', 'Dark mode'].obs;
  Rx<LanguageModel> selectedLanguage = LanguageModel().obs;
  Rx<String> selectedMode = "".obs;

  getLanguage() async {
    // Load languages from API
    try {
      final response = await ApiService.instance.get('/languages', requireAuth: false);
      if (response.success && response.data != null) {
        final data = response.data is List ? response.data : (response.data as Map)['data'];
        languageList.value = (data as List).map((item) => LanguageModel.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('❌ [SettingController] Error loading languages: $e');
      languageList.value = [];
    }
    if (languageList.isNotEmpty) {
      if (Preferences.getString(Preferences.languageCodeKey).toString().isNotEmpty) {
        LanguageModel pref = Constant.getLanguage();

        for (var element in languageList) {
          if (element.id == pref.id) {
            selectedLanguage.value = element;
          }
        }
      }
    }
    if (Preferences.getString(Preferences.themKey).toString().isNotEmpty) {
      selectedMode.value = Preferences.getString(Preferences.themKey).toString();
    }
    isLoading.value = false;
    update();
  }
}
