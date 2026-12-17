// Design-token and localization contract tests.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:quran_sunnah_companion/app/localization/app_localizations.dart';
import 'package:quran_sunnah_companion/app/theme/app_theme.dart';
import 'package:quran_sunnah_companion/app/theme/app_tokens.dart';

void main() {
  test('brand colour tokens match the design system spec', () {
    expect(AppColorTokens.parchment, const Color(0xFFF2EBDD));
    expect(AppColorTokens.emerald, const Color(0xFF123B30));
    expect(AppColorTokens.gold, const Color(0xFFAF8950));
    expect(AppColorTokens.charcoal, const Color(0xFF202724));
  });

  test('light and dark themes are Material 3 with token primaries', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();
    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.colorScheme.primary, AppColorTokens.emerald);
    expect(light.scaffoldBackgroundColor, AppColorTokens.parchment);
    expect(dark.scaffoldBackgroundColor, AppColorTokens.charcoal);
    expect(dark.colorScheme.onSurface, AppColorTokens.warmOffWhite);
  });

  test('warm theme builds with parchment-like scaffold', () {
    final warm = AppTheme.warm();
    expect(warm.useMaterial3, isTrue);
    expect(warm.scaffoldBackgroundColor, const Color(0xFFEEE2C2));
    expect(warm.colorScheme.primary, AppColorTokens.emerald);
  });

  test('localizations: en/ur strings and delegate support', () {
    const en = AppLocalizations(Locale('en'));
    const ur = AppLocalizations(Locale('ur'));
    expect(en.navQuran, 'Quran');
    expect(ur.navQuran, 'قرآن');
    expect(en.isUrdu, isFalse);
    expect(ur.isUrdu, isTrue);
    expect(AppLocalizations.delegate.isSupported(const Locale('ur')), isTrue);
    // Arabic is scripture-data, not a UI locale in v1.
    expect(AppLocalizations.delegate.isSupported(const Locale('ar')), isFalse);
  });
}
