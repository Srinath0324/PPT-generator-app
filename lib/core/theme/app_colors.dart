import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Gamma Deep Navy
  static const Color primary = Color(0xFF0F1729); // Deep Navy
  static const Color primaryDark = Color(0xFF0A0F1C); // Darker Navy
  static const Color primaryLight = Color(0xFF1E293B); // Light Navy
  
  // Accent Colors - Gamma Vibrant Blue
  static const Color accent = Color(0xFF2563EB); // Vibrant Blue
  static const Color accentDark = Color(0xFF1D4ED8); // Deep Blue
  static const Color accentLight = Color(0xFF3B82F6); // Sky Blue
  
  // Secondary Colors - Pink/Magenta
  static const Color secondary = Color(0xFFEC4899); // Pink
  static const Color secondaryDark = Color(0xFFDB2777); // Deep Pink
  static const Color secondaryLight = Color(0xFFF472B6); // Light Pink
  
    static const Color orange = Color.fromARGB(255, 255, 120, 10); //
  // Gradients - Gamma Style
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF3B82F6)], // Blue gradient
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFFEC4899), Color(0xFFF472B6)], // Pink gradient
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFFEC4899)], // Blue to Pink
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF0F9FF), Color(0xFFE0F2FE)], // Light blue tints
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Neutral Colors - Light and Airy
  static const Color background = Color(0xFFF0F9FF); // Light blue background
  static const Color surface = Color(0xFFFFFFFF); // Pure white
  static const Color surfaceVariant = Color(0xFFDEEAFE); // Light blue variant
  
  // Text Colors - Dark Navy
  static const Color textPrimary = Color(0xFF0F1729); // Deep Navy
  static const Color textSecondary = Color(0xFF475569); // Slate
  static const Color textTertiary = Color(0xFF94A3B8); // Light Slate
  static const Color textOnPrimary = Color(0xFFFFFFFF); // White
  static const Color textOnAccent = Color(0xFFFFFFFF); // White
  
  // Status Colors
  static const Color success = Color(0xFF10B981); // Emerald
  static const Color error = Color(0xFFEF4444); // Red
  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color info = Color(0xFF3B82F6); // Blue
  
  // Border & Divider - Soft Blues
  static const Color border = Color(0xFFE0E7FF); // Light indigo
  static const Color divider = Color(0xFFDEEAFE); // Light blue
  
  // Shadow - Blue Tinted
  static const Color shadow = Color(0x1A2563EB); // 10% blue
  static const Color shadowLight = Color(0x0D2563EB); // 5% blue
  
  // Shimmer Colors
  static const Color shimmerBase = Color(0xFFE0F2FE);
  static const Color shimmerHighlight = Color(0xFFF0F9FF);
}

