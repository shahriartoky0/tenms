import 'package:flutter/material.dart';

/// Semantic colour tokens. Widgets use these names (never raw hex) so a
/// rebrand is a change to this file only. Rename/extend to match your design
/// system; keep the names semantic (what it's FOR, not what it looks like).
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF2563EB);
  static const onPrimary = Color(0xFFFFFFFF);
  static const secondary = Color(0xFF0F172A);
  static const onSecondary = Color(0xFFFFFFFF);

  // Surfaces
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF1F5F9);
  static const backgroundDark = Color(0xFF0B1120);
  static const surfaceDark = Color(0xFF111827);

  // Text
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textPrimaryDark = Color(0xFFF1F5F9);
  static const textSecondaryDark = Color(0xFF94A3B8);

  // Lines
  static const border = Color(0xFFE2E8F0);
  static const borderDark = Color(0xFF1F2937);

  // Status
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);
  static const error = Color(0xFFDC2626);
  static const info = Color(0xFF0284C7);
}
