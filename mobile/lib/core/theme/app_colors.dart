import 'package:flutter/material.dart';

/// Exact Cyber-Industrial Precision color tokens from Stitch DESIGN.md
abstract class AppColors {
  // Dark Base & Surfaces
  static const Color canvas = Color(0xFF0F1115);
  static const Color surfaceBase = Color(0xFF111317);
  static const Color surfaceCard = Color(0xFF171A21);
  static const Color surfaceElevated = Color(0xFF1F2430);
  static const Color surfaceContainerHigh = Color(0xFF282A2E);
  static const Color surfaceContainerHighest = Color(0xFF333539);

  // Structural Borders
  static const Color borderSubtle = Color(0xFF2A303C);
  static const Color outline = Color(0xFF849396);
  static const Color outlineVariant = Color(0xFF3B494C);

  // Focal Accents
  static const Color primaryCyan = Color(0xFF00E5FF);
  static const Color primaryContainer = Color(0xFF00363D);
  static const Color onPrimary = Color(0xFF0F1115);

  // Urgent Sale / Clearance Accent
  static const Color secondaryOrange = Color(0xFFFF6A00);
  static const Color secondaryContainer = Color(0xFF571F00);
  static const Color onSecondary = Color(0xFFFFFFFF);

  // Typography Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9AA3B2);
  static const Color textMuted = Color(0xFF6B7280);

  // Functional Status
  static const Color stateSuccess = Color(0xFF22C55E); // In Stock / Compatible
  static const Color stateWarning = Color(0xFFFACC15); // Low Stock / Caveat
  static const Color stateError = Color(0xFFEF4444);   // Out of Stock / Incompatible

  // Light Mode Variants (for Light Theme support)
  static const Color lightCanvas = Color(0xFFF5F7FA);
  static const Color lightSurfaceCard = Color(0xFFFFFFFF);
  static const Color lightBorderSubtle = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
}
