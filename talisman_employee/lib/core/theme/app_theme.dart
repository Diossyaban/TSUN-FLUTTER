import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

ThemeData buildAppTheme() {
  const plum = AppColors.plum;
  final base = ThemeData(
    useMaterial3: false,
    brightness: Brightness.light,
    fontFamily: AppText.family,
  );
  final t = base.textTheme.apply(
    fontFamily: AppText.family,
    bodyColor: plum,
    displayColor: plum,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    splashFactory: InkRipple.splashFactory,
    colorScheme: const ColorScheme.light(
      primary: plum,
      onPrimary: Colors.white,
      secondary: plum,
      surface: Colors.white,
      onSurface: plum,
    ),
    textTheme: t.copyWith(
      displayLarge: t.displayLarge!.copyWith(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
      headlineLarge: t.headlineLarge!.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      headlineSmall: t.headlineSmall!.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: t.titleLarge!.copyWith(
        fontSize: 18.4,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: t.bodyLarge!.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: t.bodyMedium!.copyWith(fontSize: 14.4, height: 1.5),
      labelSmall: t.labelSmall!.copyWith(
        fontSize: 12,
        letterSpacing: 0.5,
        color: AppColors.textMuted,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xCCFFFFFF),
      hintStyle: const TextStyle(
        fontFamily: AppText.family,
        color: Color(0xFF847E88),
        fontWeight: FontWeight.w400,
        fontSize: 16,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0x142F2131)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0x1A2F2131)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: plum, width: 1.2),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: plum,
      contentTextStyle: TextStyle(
        fontFamily: AppText.family,
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: plum,
      selectionColor: Color(0x332F2131),
      selectionHandleColor: plum,
    ),
  );
}
