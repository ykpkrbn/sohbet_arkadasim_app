import 'package:flutter/material.dart';

import 'app_color.dart';

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.bgDark,
  primaryColor: AppColors.primary,

  colorScheme: const ColorScheme.dark(
    primary: AppColors.primary,
    secondary: AppColors.accent,
    error: AppColors.danger,
  ),

  // APPBAR
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.surfaceDark,
    foregroundColor: AppColors.textDark,
    elevation: 0,
    centerTitle: true,
  ),

  // TEXT
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(color: AppColors.textDark),
    bodySmall: TextStyle(color: AppColors.subTextDark),
  ),

  // BUTTONS
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  ),

  // INPUT
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surfaceDark,
    hintStyle: const TextStyle(color: AppColors.subTextDark),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  ),

  // LIST TILE
  listTileTheme: const ListTileThemeData(
    tileColor: AppColors.surfaceDark,
    iconColor: AppColors.accent,
    textColor: AppColors.textDark,
  ),

  // SNACKBAR
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: AppColors.surfaceDark,
    contentTextStyle: TextStyle(color: AppColors.textDark),
  ),

  // DIVIDER
  dividerTheme: const DividerThemeData(
    color: Color(0xFF334155),
    thickness: 1,
  ),
);

