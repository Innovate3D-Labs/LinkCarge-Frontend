import 'package:flutter/material.dart';

/// Tesla-inspired color palette for LinkCarge
/// Clean, minimalistic design with black-white base and red accents
class AppColors {
  AppColors._();

  // Primary Colors (Tesla Style)
  static const Color teslaRed = Color(0xFFE31937);
  static const Color teslaBlack = Color(0xFF181818);
  static const Color teslaGray = Color(0xFF393C41);
  static const Color teslaLightGray = Color(0xFF5C5E62);
  static const Color teslaWhite = Color(0xFFFFFFFF);
  
  // Background Colors
  static const Color backgroundDark = Color(0xFF0A0A0A);
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color cardDark = Color(0xFF1A1A1A);
  static const Color cardLight = Color(0xFFFFFFFF);
  
  // Accent Colors
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentOrange = Color(0xFFFF6B35);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textInverse = Color(0xFFF9FAFB);
  
  // Gradient
  static const LinearGradient teslaGradient = LinearGradient(
    colors: [teslaRed, Color(0xFFCC0E29)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Shadow
  static const Color shadow = Color(0x1A000000);
}

