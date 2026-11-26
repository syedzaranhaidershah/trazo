import 'package:flutter/material.dart';

/// Light-mode color palette extracted from the Trazo design mockups.
abstract final class AppColors {
  // ── Primary greens ──────────────────────────────────────────────────
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primaryGreenLight = Color(0xFF4CAF50);
  static const Color primaryGreenDark = Color(0xFF1B5E20);

  // ── Backgrounds & surfaces ──────────────────────────────────────────
  static const Color background = Color(0xFFFAFAFA);
  static const Color scaffoldBackground = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F8E9);
  static const Color accentGreen = Color(0xFFE8F5E9);

  // ── Text ────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Borders & dividers ──────────────────────────────────────────────
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFE0E0E0);

  // ── Semantic colors ─────────────────────────────────────────────────
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFFF9800);
  static const Color incomeGreen = Color(0xFF4CAF50);
  static const Color expenseRed = Color(0xFFE53935);

  // ── Component-specific ──────────────────────────────────────────────
  static const Color pinPadButton = Color(0xFFF5F5F5);
  static const Color bottomNavSelected = Color(0xFF2E7D32);
  static const Color bottomNavUnselected = Color(0xFF757575);
  static const Color chipSelectedBg = Color(0xFF2E7D32);
  static const Color chipSelectedText = Color(0xFFFFFFFF);
  static const Color chipUnselectedBg = Color(0xFFE8F5E9);
  static const Color chipUnselectedText = Color(0xFF2E7D32);
  static const Color searchBarBg = Color(0xFFF5F5F5);
  static const Color confidenceWarning = Color(0xFFFFF8E1);
}

/// Dark-mode color palette — inverted backgrounds, slightly lighter greens,
/// accent / semantic colors kept intact.
abstract final class AppColorsDark {
  // ── Primary greens (lightened for readability on dark surfaces) ─────
  static const Color primaryGreen = Color(0xFF66BB6A);
  static const Color primaryGreenLight = Color(0xFF81C784);
  static const Color primaryGreenDark = Color(0xFF388E3C);

  // ── Backgrounds & surfaces ──────────────────────────────────────────
  static const Color background = Color(0xFF121212);
  static const Color scaffoldBackground = Color(0xFF1E1E1E);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceVariant = Color(0xFF263228);
  static const Color accentGreen = Color(0xFF1B3A1E);

  // ── Text ────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFE0E0E0);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textOnPrimary = Color(0xFF1A1A1A);

  // ── Borders & dividers ──────────────────────────────────────────────
  static const Color border = Color(0xFF424242);
  static const Color divider = Color(0xFF424242);

  // ── Semantic colors (kept vivid) ────────────────────────────────────
  static const Color error = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFFB74D);
  static const Color incomeGreen = Color(0xFF66BB6A);
  static const Color expenseRed = Color(0xFFEF5350);

  // ── Component-specific ──────────────────────────────────────────────
  static const Color pinPadButton = Color(0xFF2C2C2C);
  static const Color bottomNavSelected = Color(0xFF66BB6A);
  static const Color bottomNavUnselected = Color(0xFF9E9E9E);
  static const Color chipSelectedBg = Color(0xFF388E3C);
  static const Color chipSelectedText = Color(0xFFFFFFFF);
  static const Color chipUnselectedBg = Color(0xFF1B3A1E);
  static const Color chipUnselectedText = Color(0xFF81C784);
  static const Color searchBarBg = Color(0xFF2C2C2C);
  static const Color confidenceWarning = Color(0xFF3E3215);
}
