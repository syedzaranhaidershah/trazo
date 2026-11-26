import 'package:flutter/material.dart';

/// Consistent spacing & border-radius tokens for the Trazo design system.
abstract final class AppSpacing {
  // ── Spacing scale ───────────────────────────────────────────────────
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  // ── Border-radius tokens ────────────────────────────────────────────

  /// 8px — small elements, minor chips.
  static final BorderRadius radiusSm = BorderRadius.circular(8);

  /// 12px — cards, input fields.
  static final BorderRadius radiusMd = BorderRadius.circular(12);

  /// 16px — stat cards, larger containers.
  static final BorderRadius radiusLg = BorderRadius.circular(16);

  /// 20px — category chips.
  static final BorderRadius radiusXl = BorderRadius.circular(20);

  /// 26px — pill-shaped primary/secondary buttons (height 52).
  static final BorderRadius radiusPill = BorderRadius.circular(26);

  /// 100px — fully circular (icons, avatars).
  static final BorderRadius radiusFull = BorderRadius.circular(100);

  // ── Convenience EdgeInsets & component dimensions ───────────────────

  /// 16px all sides — default card/section padding.
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingAllLg = EdgeInsets.all(lg);

  /// 16px — default horizontal screen padding.
  static const double screenPadding = lg;

  /// Component radius doubles (matching design spec).
  static const double radiusCard = 12;
  static const double radiusButton = 26;
  static const double radiusChip = 20;
  static const double radiusInput = 12;
  static const double radiusSearchBar = 24;
  static const double radiusStatCard = 16;

  /// Component sizes.
  static const double buttonHeight = 52;
  static const double iconButtonSize = 40;
  static const double pinDotSize = 12;
  static const double pinButtonSize = 56;
}
