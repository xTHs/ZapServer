import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  static ThemeController get instance => Get.find();
  
  final _storage = GetStorage();
  final _key = 'isDarkMode';
  
  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;
  
  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }
  
  void _loadTheme() {
    final isDark = _storage.read(_key) ?? false;
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }
  
  void toggleTheme() {
    final isDark = themeMode.value == ThemeMode.dark;
    themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;
    _storage.write(_key, !isDark);
  }
  
  bool get isDarkMode => themeMode.value == ThemeMode.dark;
}
