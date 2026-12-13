import 'package:flutter/material.dart';

class AppColors {
  // Brand Palette - Deep Navy, Vibrant Cyan/Teal, Warm Gold
  static const Color primary = Color(0xFF0F172A); // Deep Slate Navy
  static const Color primaryLight = Color(0xFF1E293B);
  static const Color accent = Color(0xFF0284C7); // Vibrant Ocean Blue
  static const Color accentLight = Color(0xFF38BDF8);
  static const Color secondary = Color(0xFF0D9488); // Teal

  // Neutral Colors - Light
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color subtleLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF64748B);

  // Neutral Colors - Dark (High-contrast accessible palette)
  static const Color backgroundDark = Color(0xFF0B1120);
  static const Color surfaceDark = Color(0xFF111827);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color subtleDark = Color(0xFF283548);
  static const Color borderDark = Color(0xFF334155);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);
  static const Color textMutedDark = Color(0xFF94A3B8);

  // Functional / Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color verified = Color(0xFF059669);

  // Theme-Aware Helpers
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? textPrimaryDark : textPrimaryLight;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? textSecondaryDark : textSecondaryLight;

  static Color textMuted(BuildContext context) =>
      isDark(context) ? textMutedDark : textMutedLight;

  static Color cardBg(BuildContext context) =>
      isDark(context) ? cardDark : cardLight;

  static Color surfaceBg(BuildContext context) =>
      isDark(context) ? surfaceDark : surfaceLight;

  static Color subtleBg(BuildContext context) =>
      isDark(context) ? subtleDark : subtleLight;

  static Color border(BuildContext context) =>
      isDark(context) ? borderDark : borderLight;

  static Color accentAdaptive(BuildContext context) =>
      isDark(context) ? accentLight : accent;

  // Status Badge Colors
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
      case 'approved':
      case 'verified':
      case 'completed':
      case 'fixed':
        return const Color(0xFF10B981);
      case 'pending':
      case 'draft':
      case 'scheduled':
        return const Color(0xFFF59E0B);
      case 'under review':
      case 'investigating':
        return const Color(0xFF38BDF8);
      case 'reserved':
        return const Color(0xFF8B5CF6);
      case 'sold':
        return const Color(0xFF0284C7);
      case 'rejected':
      case 'missing_info':
        return const Color(0xFFEF4444);
      case 'not verified':
        return const Color(0xFF94A3B8);
      default:
        return const Color(0xFF64748B);
    }
  }
}
