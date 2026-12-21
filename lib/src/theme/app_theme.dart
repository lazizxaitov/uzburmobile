import '../config/app_config.dart';
import 'package:flutter/material.dart';
import 'page_transitions.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

final class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.bgWhite,
      ),
      scaffoldBackgroundColor: AppColors.bgMain,
    );

    final textTheme = AppConfig.local ? base.textTheme : base.textTheme.copyWith(
      headlineLarge: GoogleFonts.playfairDisplay(
        textStyle: base.textTheme.headlineLarge,
        color: AppColors.textMain,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        textStyle: base.textTheme.headlineMedium,
        color: AppColors.textMain,
      ),
      headlineSmall: GoogleFonts.playfairDisplay(
        textStyle: base.textTheme.headlineSmall,
        color: AppColors.textMain,
      ),
      titleLarge: GoogleFonts.playfairDisplay(
        textStyle: base.textTheme.titleLarge,
        color: AppColors.textMain,
      ),
      titleMedium: GoogleFonts.inter(
        textStyle: base.textTheme.titleMedium,
        color: AppColors.textMain,
      ),
      bodyLarge: GoogleFonts.inter(
        textStyle: base.textTheme.bodyLarge,
        color: AppColors.textMain,
      ),
      bodyMedium: GoogleFonts.inter(
        textStyle: base.textTheme.bodyMedium,
        color: AppColors.textMain,
      ),
      bodySmall: GoogleFonts.inter(
        textStyle: base.textTheme.bodySmall,
        color: AppColors.textMain.withValues(alpha: 0.7),
      ),
      labelLarge: GoogleFonts.inter(
        textStyle: base.textTheme.labelLarge,
        color: AppColors.textMain,
        fontWeight: FontWeight.w600,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      pageTransitionsTheme: softPageTransitionsTheme,
      cardColor: AppColors.bgWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgMain,
        foregroundColor: AppColors.textMain,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDeep,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: AppConfig.local ? null : GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textMain,
          side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.85)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: AppConfig.local ? null : GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.bgWhite,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgWhite,
        hintStyle: TextStyle(color: AppColors.textMain.withValues(alpha: 0.4)),
        prefixIconColor: AppColors.primary.withValues(alpha: 0.6),
        suffixIconColor: AppColors.primaryDark,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: AppColors.secondary.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.8),
            width: 1.4,
          ),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.bgWhite,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(color: AppColors.textMain.withValues(alpha: 0.8)),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}
