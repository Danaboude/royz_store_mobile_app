import 'package:flutter/material.dart';

// Color palette from web theme
const Color kPrimaryColor = Color(0xFF2C2C54); // #2C2C54
const Color kSecondaryColor = Color(0xFFF8C291); // #F8C291
const Color kAccentColor = Color(0xFFF5CD79); // #F5CD79
const Color kWhite = Color(0xFFFDFEFE); // #FDFEFE
const Color kDark = Color(0xFF1B1B1B); // #1B1B1B

class AppTheme {
  static const Color primaryColor = kPrimaryColor;
  static const Color secondaryColor = kSecondaryColor;
  static const Color accentColor = kAccentColor;
  static const Color backgroundColor = kWhite;
  static const Color darkColor = kDark;
}

final ThemeData appTheme = ThemeData(
  fontFamily: 'Tajawal',
  primaryColor: kPrimaryColor,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kPrimaryColor,
    primary: kPrimaryColor,
    secondary: kSecondaryColor,
    background: kWhite,
    surface: kWhite,
    onPrimary: kWhite,
    onSecondary: kPrimaryColor,
    onBackground: kDark,
    onSurface: kDark,
    brightness: Brightness.light,
  ),
  scaffoldBackgroundColor: kWhite,
  appBarTheme: const AppBarTheme(
    backgroundColor: kWhite,
    foregroundColor: kPrimaryColor,
    elevation: 0,
    iconTheme: IconThemeData(color: kPrimaryColor),
    titleTextStyle: TextStyle(
      fontFamily: 'Tajawal',
      fontWeight: FontWeight.bold,
      fontSize: 22,
      color: kPrimaryColor,
    ),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(fontFamily: 'Tajawal'),
    bodyMedium: TextStyle(fontFamily: 'Tajawal'),
    bodySmall: TextStyle(fontFamily: 'Tajawal'),
    titleLarge: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
    titleMedium: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w500),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: kSecondaryColor,
    foregroundColor: kPrimaryColor,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimaryColor,
      foregroundColor: kWhite,
      textStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
); 