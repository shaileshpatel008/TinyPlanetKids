import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/theme_service.dart';
import '../theme/kid_theme.dart';

/// Animated themed background: a twinkling star field (Tiny Planet) or
/// slowly drifting aurora light (Dream Worlds). One cheap CustomPainter,
/// no blur filters, so it stays smooth on older phones.
class KidBackground extends StatefulWidget {
  const KidBackground({super.key, required this.child, this.tint, this.theme});
  final Widget child;

  /// Optional color mixed into the aurora (e.g. a world's color).
  final Color? tint;
  final KidTheme? theme;

  @override
  State<KidBackground> createState() => _KidBackgroundState();
}

class _KidBackgroundState extends State<KidBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Obx(() {
      final current = ThemeService.to.t; // always read: keeps Obx subscribed
      final t = widget.theme ?? current;
      return ColoredBox(
        color: t.bg,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) => CustomPaint(painter: _BackdropPainter(t, reduce ? 0.25 : _c.value, widget.tint)),
              ),
            ),
            widget.child,
          ],
        ),
      );
    });
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.t, this.v, this.tint);
  final KidTheme t;
  final double v;
  final Color? tint;

  static final _stars = List.generate(46, (i) {
    final r = math.Random(i * 7919);
    return (r.nextDouble(), r.nextDouble(), 0.6 + r.nextDouble() * 1.6, r.nextDouble());
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (t.backdrop == Backdrop.aurora) {
      final colors = [...t.blobs, ?tint];
      for (var i = 0; i < colors.length; i++) {
        final ph = v * 2 * math.pi + i * 2.1;
        final c = Offset(w * (0.2 + 0.6 * ((i * 0.37) % 1) + 0.08 * math.sin(ph)), h * (0.15 + 0.7 * ((i * 0.53) % 1) + 0.1 * math.cos(ph)));
        final rad = math.max(w, h) * (0.42 + 0.06 * math.sin(ph * 1.3));
        final paint = Paint()
          ..shader = RadialGradient(colors: [colors[i].withValues(alpha: 0.42), colors[i].withValues(alpha: 0)]).createShader(Rect.fromCircle(center: c, radius: rad));
        canvas.drawCircle(c, rad, paint);
      }
    } else {
      final glow = Paint()
        ..shader = RadialGradient(colors: [const Color(0xFF4B4FD1).withValues(alpha: 0.35), Colors.transparent])
            .createShader(Rect.fromCircle(center: Offset(w * 0.75, h * 0.1), radius: w * 0.6));
      canvas.drawRect(Offset.zero & size, glow);
    }
    // Stars
    final p = Paint();
    for (var i = 0; i < _stars.length; i++) {
      final s = _stars[i];
      final tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(v * 2 * math.pi * 3 + s.$4 * 6.28));
      final big = i % 9 == 0;
      p.color = (big ? t.blobs.first : Colors.white).withValues(alpha: (big ? 0.9 : 0.75) * tw);
      final pos = Offset(s.$1 * w, s.$2 * h);
      if (big) {
        _sparkle(canvas, pos, s.$3 * 4 * (0.7 + 0.3 * tw), p);
      } else {
        canvas.drawCircle(pos, s.$3, p);
      }
    }
  }

  void _sparkle(Canvas c, Offset o, double r, Paint p) {
    final path = Path()
      ..moveTo(o.dx, o.dy - r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r);
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.v != v || old.t != t || old.tint != tint;
}
