import 'package:flutter/material.dart';

/// Centralized color palette for the KrishiMitra app.
/// All screens and widgets should reference colors from here
/// instead of hardcoding hex values, to keep theming consistent.
class AppColors {
  AppColors._();

  // Brand colors
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color secondaryGreen = Color(0xFF66BB6A);
  static const Color accentYellow = Color(0xFFF9A825);

  // Light theme surface colors
  static const Color lightBackground = Color(0xFFF6F8F6);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE0E0E0);

  // Dark theme surface colors
  static const Color darkBackground = Color(0xFF121412);
  static const Color darkCard = Color(0xFF1E211E);
  static const Color darkBorder = Color(0xFF2E322E);

  // Text colors
  static const Color textPrimaryLight = Color(0xFF1B1F1B);
  static const Color textSecondaryLight = Color(0xFF5F6B5F);
  static const Color textPrimaryDark = Color(0xFFF1F4F1);
  static const Color textSecondaryDark = Color(0xFFA9B3A9);

  // Status colors
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFF9A825);
  static const Color info = Color(0xFF1976D2);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, secondaryGreen],
  );

  static const LinearGradient sunriseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF9A825), Color(0xFFFFCC80)],
  );
}
