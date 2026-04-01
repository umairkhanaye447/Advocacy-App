import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class LanguageController extends GetxController {
  final RxString currentLanguage = 'en'.obs;
  final Rx<Locale> currentLocale = const Locale('en', 'US').obs;
  final RxBool isRTL = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
  }

  Future<void> initializeLanguage() async {
    await _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('selected_language') ?? 'en';
    currentLanguage.value = savedLanguage;
    _updateLanguage(savedLanguage);
  }

  Future<void> changeLanguage(String languageCode) async {
    if (currentLanguage.value != languageCode) {
      currentLanguage.value = languageCode;
      isRTL.value = languageCode == 'ar';
      _updateLanguage(languageCode);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_language', languageCode);
    }
  }

  void _updateLanguage(String languageCode) {
    final newLocale =
        languageCode == 'ar'
            ? const Locale('ar', 'SA')
            : const Locale('en', 'US');
    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);
  }
}
