import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Material 3 themes built exclusively from [AppColorTokens].
///
/// Font families are intentionally left to the platform default in
/// Milestone 1: a bundled Arabic/Urdu font is chosen only after its licence
/// and script/diacritic support are verified (docs/DESIGN_SYSTEM.md, L-08).
abstract final class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColorTokens.emerald,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColorTokens.emerald,
          onPrimary: Colors.white,
          tertiary: AppColorTokens.teal,
          secondary: AppColorTokens.gold,
          onSecondary: AppColorTokens.ink,
          surface: AppColorTokens.creamSurface,
          onSurface: AppColorTokens.ink,
          surfaceContainerHighest: AppColorTokens.parchment,
          outline: AppColorTokens.gold.withValues(alpha: 0.45),
        );
    return _build(scheme, Brightness.light);
  }

  /// Warm parchment reading theme (sepia-leaning light variant).
  static ThemeData warm() {
    const warmBackground = Color(0xFFEEE2C2);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColorTokens.emerald,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColorTokens.emerald,
          onPrimary: Colors.white,
          tertiary: AppColorTokens.teal,
          secondary: AppColorTokens.gold,
          onSecondary: AppColorTokens.ink,
          surface: const Color(0xFFFBF3DC),
          onSurface: const Color(0xFF2E2A1A),
          surfaceContainerHighest: warmBackground,
          outline: AppColorTokens.gold.withValues(alpha: 0.5),
        );
    return _build(
      scheme,
      Brightness.light,
    ).copyWith(scaffoldBackgroundColor: Colors.transparent);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColorTokens.emerald,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColorTokens.emeraldOnDark,
          onPrimary: AppColorTokens.charcoal,
          tertiary: AppColorTokens.tealOnDark,
          secondary: AppColorTokens.gold,
          onSecondary: AppColorTokens.charcoal,
          surface: AppColorTokens.darkSurface,
          onSurface: AppColorTokens.warmOffWhite,
          surfaceContainerHighest: AppColorTokens.charcoal,
          outline: AppColorTokens.gold.withValues(alpha: 0.5),
        );
    return _build(scheme, Brightness.dark);
  }

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      // Transparent: the animated backdrop (MaterialApp builder) paints
      // the base colour from surfaceContainerHighest + drifting fields.
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardBorderRadius,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface.withValues(alpha: 0.94),
        indicatorColor: scheme.primary.withValues(
          alpha: brightness == Brightness.light ? 0.14 : 0.28,
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.chip),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.chip),
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        thumbColor: scheme.primary,
      ),
      dividerTheme: DividerThemeData(color: scheme.outline, thickness: 1),
    );
  }
}
