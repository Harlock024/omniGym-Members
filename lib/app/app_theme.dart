import 'package:flutter/material.dart';

class OmniGymColors {
  OmniGymColors._();

  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFF0B0F19);
  static const Color surface = Color(0xFF151B2B);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
}

extension ResponsiveContext on BuildContext {
  double get _screenWidth => MediaQuery.sizeOf(this).width;
  bool get isMobile => _screenWidth < 600;
  bool get isTablet => _screenWidth >= 600 && _screenWidth < 900;
  bool get isDesktop => _screenWidth >= 900;
}

ThemeData buildOmniGymTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: OmniGymColors.background,
    colorScheme: base.colorScheme.copyWith(
      primary: OmniGymColors.primary,
      surface: OmniGymColors.surface,
      error: OmniGymColors.errorRed,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: OmniGymColors.background,
      foregroundColor: OmniGymColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: OmniGymColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: OmniGymColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(64),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle:
            const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
