import 'package:flutter/material.dart';

class AppColors {
  // Primary Theme Colors
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color accent = Color(0xFFFFA000);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF795548);
  static const Color secondaryLight = Color(0xFFA1887F);
  
  // Background Colors
  static const Color background = Color(0xFFF5F5F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textLight = Color(0xFFFFFFFF);
  
  // Status Colors
  static const Color success = Color(0xFF43A047);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFB300);
  static const Color info = Color(0xFF1E88E5);
  
  // Border & Divider
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFFCCCCCC);
  static const Color divider = Color(0xFFEEEEEE);
  
  // Legacy (for backward compatibility)
  static const Color bg = background;
  static const Color bgMid = Color(0xFFE8E8E8);
  static const Color topBar = Color(0xFFFFFFFF);
  static const Color light = textLight;
  static const Color medium = textSecondary;
  static const Color muted = Color(0xFF999999);
  static const Color dim = Color(0xFFBBBBBB);
  
  // Gradients
  static const Gradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
  );
  
  static const Gradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
  );
  
  // Shadows
  static BoxShadow get shadow => BoxShadow(
    color: Colors.black.withValues(alpha: 0.08),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
  
  static BoxShadow get shadowLight => BoxShadow(
    color: Colors.black.withValues(alpha: 0.04),
    blurRadius: 8,
    offset: const Offset(0, 2),
  );
}