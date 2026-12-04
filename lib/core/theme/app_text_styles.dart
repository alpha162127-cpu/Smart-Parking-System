import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Centralized typography tokens using Plus Jakarta Sans.
class AppTextStyles {
  const AppTextStyles._();

  static TextTheme textTheme(TextTheme base) {
    return GoogleFonts.plusJakartaSansTextTheme(base).apply(
      bodyColor: AppColors.darkText,
      displayColor: AppColors.darkText,
    );
  }

  static const TextStyle screenTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    color: AppColors.darkText,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedText,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 10,
    letterSpacing: 0.8,
    fontWeight: FontWeight.w700,
    color: AppColors.secondaryText,
  );

  static const TextStyle priceLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    color: AppColors.darkText,
  );
}
