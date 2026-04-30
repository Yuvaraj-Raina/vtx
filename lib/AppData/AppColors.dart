import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primaryTeal = Color(0xFF0D9488);
  static const Color primaryTealDark = Color(0xFF0F766E);

  // Backgrounds
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF9FAFB); // Very light grey for input fields

  // Text
  static const Color textPrimary = Color(0xFF111827); // Deep Slate
  static const Color textSecondary = Color(0xFF4B5563); // Medium Grey
  static const Color textTertiary = Color(0xFF9CA3AF); // Light Grey

  // Borders & Dividers
  static const Color border = Color(0xFFE5E7EB);
  static const Color textDisabled = Color(0xFFD1D5DB);

  // Helper method
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }

  // Gradient for button
  static const List<Color> primaryGradient = [Color(0xFF0D9488), Color(0xFF14B8A6)];
}