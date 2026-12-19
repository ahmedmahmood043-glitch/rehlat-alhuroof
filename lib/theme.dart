import 'package:flutter/material.dart';

/// ألوان التطبيق وخطوطه في مكان واحد.
class AppColors {
  static const ground = Color(0xFFFFF6E5);
  static const parentGround = Color(0xFFF7F4EE);
  static const ink = Color(0xFF24305E);
  static const muted = Color(0xFF5A6385);
  static const teal = Color(0xFF0F7C72);
  static const tealLight = Color(0xFF1FA79A);
  static const tealDark = Color(0xFF0A5C55);
  static const tealPale = Color(0xFFDDF4EF);
  static const orange = Color(0xFFE0601A);
  static const orangeDark = Color(0xFFA9440C);
  static const orangePale = Color(0xFFFFE7D6);
  static const orangeText = Color(0xFF9C3F0B);
  static const star = Color(0xFFF5A623);
  static const sand = Color(0xFFEFE3CF);
  static const sandLine = Color(0xFFEADCC4);
  static const locked = Color(0xFFEDE4D3);
  static const lockedText = Color(0xFF7D7562);
  static const card = Colors.white;
}

const String kFont = 'Baloo';

TextStyle txt(double size,
    {FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double? height}) {
  return TextStyle(
    fontFamily: kFont,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: AppColors.teal,
      secondary: AppColors.orange,
      surface: AppColors.ground,
    ),
    fontFamily: kFont,
    scaffoldBackgroundColor: AppColors.ground,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: kFont,
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
