import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum AppThemeMode {
  light,
  dark,
  system,
}

class ThemeController extends GetxController {
  var themeMode = AppThemeMode.system.obs;

  ThemeMode get flutterThemeMode {
    switch (themeMode.value) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
      return ThemeMode.system;
    }
  }

  void changeTheme(AppThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(flutterThemeMode);
  }
}
