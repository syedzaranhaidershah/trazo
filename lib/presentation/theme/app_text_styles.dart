import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Design-spec text styles for the Trazo app.
///
/// Headings use **Google Fonts Poppins**; body / label text uses the platform
/// default (Roboto on Android, San Francisco on iOS).
abstract final class AppTextStyles {
  // ── Headings (Poppins) ──────────────────────────────────────────────

  /// 24sp bold — splash titles, screen headings.
  static TextStyle get headingLarge => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 20sp bold — section titles, dialog headings.
  static TextStyle get headingMedium => GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // ── Titles (Poppins semi-bold) ──────────────────────────────────────

  /// 18sp semi-bold — card titles, large list-tile headings.
  static TextStyle get titleLarge => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// 16sp semi-bold — sub-section titles, stat labels.
  static TextStyle get titleMedium => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ── Body (system default) ───────────────────────────────────────────

  /// 16sp regular — primary body text.
  static TextStyle get bodyLarge => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  /// 14sp regular — secondary body text.
  static TextStyle get bodyMedium => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// 12sp regular — captions, timestamps.
  static TextStyle get bodySmall => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // ── Labels ──────────────────────────────────────────────────────────

  /// 14sp medium green — action labels ("View All", links).
  static TextStyle get labelLarge => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryGreen,
  );

  // ── Special ─────────────────────────────────────────────────────────

  /// 28sp bold — large monetary amounts (Rs. 48,250).
  static TextStyle get amountDisplay => GoogleFonts.poppins(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 14sp bold — transaction amounts in list tiles.
  static TextStyle get transactionAmount => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 14sp bold — transaction title in list tiles.
  static TextStyle get transactionTitle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 12sp regular grey — transaction subtitle / date.
  static TextStyle get transactionSubtitle => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// 16sp bold white — primary button label.
  static TextStyle get buttonPrimary => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnPrimary,
  );

  /// Alias for button label text style.
  static TextStyle get buttonLabel => buttonPrimary;

  /// 16sp bold green — outline / secondary button label.
  static TextStyle get buttonOutline => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryGreen,
  );

  /// 24sp regular — PIN pad number.
  static TextStyle get pinPadDigit => const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
}
