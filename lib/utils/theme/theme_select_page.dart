import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'theme_controller.dart';

class ThemeSelectPage extends StatelessWidget {
  const ThemeSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ThemeController());
    return ListTile(
      title: const Text("Tema"),
      trailing: DropdownButton<AppThemeMode>(
        value: controller.themeMode.value,
        onChanged: (value) {
          controller.changeTheme(value!);
        },
        items: const [
          DropdownMenuItem(
            value: AppThemeMode.system,
            child: Text("Sistem"),
          ),
          DropdownMenuItem(
            value: AppThemeMode.light,
            child: Text("Açık"),
          ),
          DropdownMenuItem(
            value: AppThemeMode.dark,
            child: Text("Koyu"),
          ),
        ],
      ),
    );

  }
}
