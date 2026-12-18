import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/section_card.dart';
import '../../settings/presentation/settings_providers.dart';
import 'prayer_providers.dart';

/// Qibla direction dial. Rotates live with the device compass heading
/// (magnetic north) when a sensor is available; falls back to a static
/// north-up dial showing the bearing when there is no compass (e.g.
/// emulator) — the bearing text is always shown.
class QiblaCard extends ConsumerWidget {
  const QiblaCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final bearing = ref.watch(qiblaBearingProvider);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.qiblaTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (!settings.hasLocation || bearing == null)
            Text(
              l10n.locationPrompt,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
            )
          else
            Row(
              children: [
                StreamBuilder<CompassEvent?>(
                  stream: FlutterCompass.events,
                  builder: (context, snapshot) {
                    final heading = snapshot.data?.heading ?? 0;
                    final accuracy = snapshot.data?.accuracy;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomPaint(
                          size: const Size(150, 150),
                          painter: _QiblaDialPainter(
                            bearingDegrees: bearing,
                            headingDegrees: heading.toDouble(),
                            primary: theme.colorScheme.primary,
                            accent: theme.colorScheme.secondary,
                            onSurface: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (accuracy != null && accuracy > 20)
                          Text(
                            l10n.compassCalibrateHint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${bearing.toStringAsFixed(0)}°',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        l10n.qiblaFromNorth,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _QiblaDialPainter extends CustomPainter {
  _QiblaDialPainter({
    required this.bearingDegrees,
    required this.headingDegrees,
    required this.primary,
    required this.accent,
    required this.onSurface,
  });

  final double bearingDegrees;
  final double headingDegrees;
  final Color primary;
  final Color accent;
  final Color onSurface;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;
    final ringPaint = Paint()
      ..color = accent.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, radius, ringPaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    // Rotate the whole dial by -heading so it tracks the device.
    canvas.rotate(-headingDegrees * math.pi / 180);

    final tickPaint = Paint()
      ..color = onSurface.withValues(alpha: 0.55)
      ..strokeWidth = 1.5;
    for (var deg = 0; deg < 360; deg += 30) {
      final rad = deg * math.pi / 180 - math.pi / 2;
      final long = deg % 90 == 0;
      final r1 = radius - (long ? 12 : 7);
      canvas.drawLine(
        Offset(math.cos(rad) * r1, math.sin(rad) * r1),
        Offset(math.cos(rad) * radius, math.sin(rad) * radius),
        tickPaint,
      );
    }

    void letter(String text, double deg, Color color, double fontSize) {
      final rad = deg * math.pi / 180 - math.pi / 2;
      final pos = Offset(
        math.cos(rad) * (radius - 24),
        math.sin(rad) * (radius - 24),
      );
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        pos - Offset(painter.width / 2, painter.height / 2),
      );
    }

    letter('N', 0, primary, 16);
    letter('E', 90, onSurface.withValues(alpha: 0.7), 13);
    letter('S', 180, onSurface.withValues(alpha: 0.7), 13);
    letter('W', 270, onSurface.withValues(alpha: 0.7), 13);

    // Qibla arrow at bearing angle (relative to dial).
    final qRad = bearingDegrees * math.pi / 180 - math.pi / 2;
    final tip = Offset(
      math.cos(qRad) * (radius - 16),
      math.sin(qRad) * (radius - 16),
    );
    final back = Offset(
      math.cos(qRad) * (radius - 34),
      math.sin(qRad) * (radius - 34),
    );
    final perp = Offset(-math.sin(qRad), math.cos(qRad)) * 8;
    final arrowPaint = Paint()..color = accent;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(back.dx + perp.dx, back.dy + perp.dy)
      ..lineTo(back.dx - perp.dx, back.dy - perp.dy)
      ..close();
    canvas.drawPath(path, arrowPaint);
    canvas.restore();

    // Fixed pointer at top (device forward) + center dot.
    final pointerPaint = Paint()..color = primary;
    final pointer = Path()
      ..moveTo(center.dx, center.dy - radius - 2)
      ..lineTo(center.dx - 7, center.dy - radius - 14)
      ..lineTo(center.dx + 7, center.dy - radius - 14)
      ..close();
    canvas.drawPath(pointer, pointerPaint);
    canvas.drawCircle(center, 4, Paint()..color = primary);
  }

  @override
  bool shouldRepaint(_QiblaDialPainter old) =>
      old.bearingDegrees != bearingDegrees ||
      old.headingDegrees != headingDegrees ||
      old.primary != primary;
}
