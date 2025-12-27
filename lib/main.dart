import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sohbet_arkadasim_app/utils/auth/auth_page.dart';
import 'package:sohbet_arkadasim_app/utils/theme/dark_theme.dart';
import 'package:sohbet_arkadasim_app/utils/theme/light_theme.dart';
import 'utils/firebase/firebase_options.dart';
import 'utils/theme/theme_controller.dart';

@pragma('vm:entry-point')
Future<void> handleBackGroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
}


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(handleBackGroundMessage);
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    handleBackGroundMessage(message);
  },);

  Get.put(ThemeController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() {
      return GetMaterialApp(
        title: 'Sohbet Arkadaşım',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: themeController.flutterThemeMode,
        home: const AuthPage(),
      );
    });
  }
}
