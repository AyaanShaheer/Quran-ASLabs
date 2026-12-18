import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Animated night-sky backdrop painted behind the whole app (Milestone 9):
/// a theme-tinted vertical wash with twinkling stars drifting downward and
/// occasional shooting stars with golden trails. Colours come only from
/// the active [ColorScheme] (theme tokens). Pure decoration — excluded
/// from semantics, and perfectly static when the platform requests
/// reduced motion (`MediaQuery.disableAnimations`).
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key, required this.baseColor});

  /// Theme base colour painted under the sky (surfaceContainerHighest).
  final Color baseColor;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );
  bool? _animating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = !MediaQuery.of(context).disableAnimations;
    if (_animating != enabled) {
      _animating = enabled;
      if (enabled) {
        _controller.repeat();
      } else {
        _controller
          ..stop()
          ..value = 0.35;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _StarfieldPainter(
            base: widget.baseColor,
            primary: scheme.primary,
            secondary: scheme.secondary,
            tertiary: scheme.tertiary,
            t: _controller.value,
            isDark: dark,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// Deterministic pseudo-random in [0,1) from an integer seed.
double _hash(int i, int salt) {
  final x = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return x - x.floorToDouble();
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter({
    required this.base,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.t,
    required this.isDark,
  });

  final Color base;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final double t;
  final bool isDark;

  static const _starCount = 90;
  static const _meteorCount = 5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    // Visible colour wash: primary tint at top fading to secondary at bottom.
    final wash = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        primary.withValues(alpha: isDark ? 0.22 : 0.12),
        primary.withValues(alpha: 0),
        secondary.withValues(alpha: isDark ? 0.15 : 0.09),
      ],
      stops: const [0, 0.45, 1],
    ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..shader = wash);

    final starColors = [primary, secondary, tertiary];
    final phase = t * math.pi * 2;

    // Twinkling stars slowly drifting down (edge-faded so the wrap is soft).
    for (var i = 0; i < _starCount; i++) {
      final bx = _hash(i, 1);
      final by = _hash(i, 2);
      final speed = 0.18 + _hash(i, 3) * 0.35;
      final fracY = (by + t * speed) % 1.0;
      final edge = 0.15 + 0.85 * math.sin(math.pi * fracY);
      final twinkle =
          0.55 + 0.45 * math.sin(phase * 2 + _hash(i, 5) * math.pi * 2);
      final alpha = ((isDark ? 0.55 : 0.38) + 0.45 * twinkle) * edge;
      final r = 0.9 + _hash(i, 4) * 1.7;
      final x = bx * w + math.sin(phase + _hash(i, 6) * 6.28) * 3;
      final y = fracY * h;
      final color = starColors[i % 3];
      final paint = Paint()..color = color.withValues(alpha: alpha.clamp(0, 1));
      canvas.drawCircle(Offset(x, y), r, paint);
      if (i % 9 == 0) {
        // Occasional four-point sparkle.
        final s = r * 3.2;
        final sparkle = Paint()
          ..color = secondary.withValues(alpha: (alpha * 0.7).clamp(0, 1))
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x - s, y), Offset(x + s, y), sparkle);
        canvas.drawLine(Offset(x, y - s), Offset(x, y + s), sparkle);
      }
    }

    // Shooting stars: staggered diagonal streaks with golden trails.
    for (var m = 0; m < _meteorCount; m++) {
      final p = (_hash(m, 11) + t) % 1.0;
      if (p > 0.85) continue;
      final fadeIn = (p / 0.1).clamp(0.0, 1.0);
      final fadeOut = ((0.85 - p) / 0.15).clamp(0.0, 1.0);
      final fade = math.min(fadeIn, fadeOut);
      if (fade <= 0) continue;
      final x0 = w * (0.35 + 0.6 * _hash(m, 12));
      final dx = -w * (0.45 + 0.20 * _hash(m, 13));
      final head = Offset(x0 + dx * p, -30 + (h + 60) * p);
      final dirLen = math.sqrt(dx * dx + (h + 60) * (h + 60));
      final dir = Offset(dx / dirLen, (h + 60) / dirLen);
      final trailLen = 55 + 55 * _hash(m, 14);
      final tail = head - dir * trailLen;
      final trailShader = ui.Gradient.linear(tail, head, [
        secondary.withValues(alpha: 0),
        secondary.withValues(alpha: 0.85 * fade),
      ]);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..shader = trailShader
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        head,
        6,
        Paint()..color = secondary.withValues(alpha: 0.25 * fade),
      );
      canvas.drawCircle(
        head,
        2.6,
        Paint()..color = secondary.withValues(alpha: 0.95 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(_StarfieldPainter old) =>
      old.t != t ||
      old.base != base ||
      old.primary != primary ||
      old.secondary != secondary ||
      old.tertiary != tertiary ||
      old.isDark != isDark;
}
