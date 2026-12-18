// AnimatedBackground: renders without error while animating, and is
// static (settleable) when reduced motion is requested.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:quran_sunnah_companion/app/theme/app_theme.dart';
import 'package:quran_sunnah_companion/app/theme/app_tokens.dart';
import 'package:quran_sunnah_companion/core/widgets/animated_background.dart';

Widget _host({required bool reducedMotion}) {
  return Theme(
    data: AppTheme.light(),
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 800),
        disableAnimations: reducedMotion,
      ),
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: AnimatedBackground(baseColor: AppColorTokens.parchment),
      ),
    ),
  );
}

void main() {
  testWidgets('paints frames while animating without throwing', (tester) async {
    await tester.pumpWidget(_host(reducedMotion: false));
    expect(find.byType(CustomPaint), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion renders a static backdrop', (tester) async {
    await tester.pumpWidget(_host(reducedMotion: true));
    await tester.pumpAndSettle();
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
