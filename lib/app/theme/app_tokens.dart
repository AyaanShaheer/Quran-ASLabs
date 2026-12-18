import 'package:material_ui/material_ui.dart';

/// Design tokens — the single source for colour/spacing/shape.
/// Screens must consume these (via ThemeData/extensions), never hardcode
/// colours. See docs/DESIGN_SYSTEM.md.
abstract final class AppColorTokens {
  /// Warm parchment — primary light background.
  static const Color parchment = Color(0xFFF2EBDD);

  /// Deep emerald — brand / primary actions.
  static const Color emerald = Color(0xFF123B30);

  /// Muted gold — restrained accent (borders, dividers, highlights).
  static const Color gold = Color(0xFFAF8950);

  /// Charcoal — dark theme background.
  static const Color charcoal = Color(0xFF202724);

  /// Light card surface derived from parchment.
  static const Color creamSurface = Color(0xFFFFFBF2);

  /// Dark card surface lifted from charcoal.
  static const Color darkSurface = Color(0xFF2B332F);

  /// Warm off-white — dark theme text.
  static const Color warmOffWhite = Color(0xFFF5EFE3);

  /// Ink on parchment (contrast-checked against [parchment]/[creamSurface]).
  static const Color ink = Color(0xFF21302A);

  /// Emerald tint legible on charcoal for dark-theme primary elements.
  static const Color emeraldOnDark = Color(0xFF9CC9B6);

  /// Teal accent (tertiary): animated-background field and highlights.
  static const Color teal = Color(0xFF1E7A6B);

  /// Teal tint legible on charcoal (dark-theme tertiary).
  static const Color tealOnDark = Color(0xFF8FD0C0);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class AppRadii {
  static const double card = 16;
  static const double chip = 999;
  static const Radius cardRadius = Radius.circular(card);
  static BorderRadius get cardBorderRadius => BorderRadius.circular(card);
}
