import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Ambient animated backdrop painted behind the whole app (Milestone 9):
/// soft emerald/gold/teal radial blobs drifting slowly over the theme
/// base colour, plus a faint eight-point star lattice. Pure decoration —
/// excluded from semantics, and static when the platform requests reduced
/// motion (`MediaQuery.disableAnimations`). Colours come only from the
/// active [ColorScheme] (theme tokens), never hardcoded per screen.
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key, required this.baseColor});

  /// Theme base colour painted under the blobs (surfaceContainerHighest).
  final Color baseColor;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );
  bool? _animating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = !MediaQuery.of(context).disableAnimations;
    if (_animating != enabled) {
      _animating = enabled;
      if (enabled) {
        _controller.repeat(reverse: true);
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
          painter: _AmbientPainter(
            base: widget.baseColor,
            primary: scheme.primary,
            secondary: scheme.secondary,
            tertiary: scheme.tertiary,
            t: _controller.value,
            blobAlpha: dark ? 0.16 : 0.10,
            patternAlpha: dark ? 0.07 : 0.05,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter({
    required this.base,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.t,
    required this.blobAlpha,
    required this.patternAlpha,
  });

  final Color base;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final double t;
  final double blobAlpha;
  final double patternAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final maxDim = math.max(w, h);
    final phase = t * math.pi * 2;

    void blob(Offset center, double radius, Color color, double alpha) {
      if (alpha <= 0) return;
      final shader = RadialGradient(
        colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, Paint()..shader = shader);
    }

    // Three slow-drifting colour fields (Lissajous paths, never jumping).
    blob(
      Offset(
        w * (0.20 + 0.10 * math.sin(phase)),
        h * (0.14 + 0.09 * math.cos(phase * 0.83 + 1.1)),
      ),
      maxDim * 0.55,
      primary,
      blobAlpha,
    );
    blob(
      Offset(
        w * (0.86 + 0.07 * math.cos(phase * 0.71 + 2.0)),
        h * (0.80 + 0.08 * math.sin(phase * 0.91)),
      ),
      maxDim * 0.50,
      secondary,
      blobAlpha * 1.15,
    );
    blob(
      Offset(
        w * (0.68 + 0.09 * math.sin(phase * 0.61 + 4.0)),
        h * (0.10 + 0.07 * math.cos(phase * 0.77 + 0.5)),
      ),
      maxDim * 0.45,
      tertiary,
      blobAlpha * 0.8,
    );

    // Faint eight-point star lattice (two overlaid squares), static.
    if (patternAlpha > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = primary.withValues(alpha: patternAlpha);
      const step = 92.0;
      const r = 13.0;
      var row = 0;
      for (var y = step * 0.6; y < h + step; y += step, row++) {
        final offset = row.isOdd ? step / 2 : 0.0;
        for (var x = -step + offset; x < w + step; x += step) {
          _star8(canvas, Offset(x, y), r, paint);
        }
      }
    }
  }

  void _star8(Canvas canvas, Offset c, double r, Paint paint) {
    for (var rot = 0; rot < 2; rot++) {
      final baseAngle = rot * math.pi / 4;
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = baseAngle + i * math.pi / 2;
        final p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter old) =>
      old.t != t ||
      old.base != base ||
      old.primary != primary ||
      old.secondary != secondary ||
      old.tertiary != tertiary ||
      old.blobAlpha != blobAlpha ||
      old.patternAlpha != patternAlpha;
}
