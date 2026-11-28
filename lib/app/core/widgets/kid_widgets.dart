import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/services/audio_service.dart';
import '../../data/services/theme_service.dart';
import '../theme/kid_theme.dart';
import '../utils/responsive.dart';

/// Squishy press feedback + tap sound + light haptic. Wrap any tappable.
class Bouncy extends StatefulWidget {
  const Bouncy({super.key, required this.child, required this.onTap, this.sound = Sfx.tap, this.semanticLabel, this.enabled = true});
  final Widget child;
  final VoidCallback? onTap;
  final Sfx? sound;
  final String? semanticLabel;
  final bool enabled;

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    return Semantics(
      button: true,
      enabled: active,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: active ? (_) => _set(true) : null,
        onTapCancel: () => _set(false),
        onTapUp: active ? (_) => _set(false) : null,
        onTap: active
            ? () {
                if (widget.sound != null) AudioService.to.play(widget.sound!);
                HapticFeedback.selectionClick();
                widget.onTap!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.9 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedOpacity(opacity: widget.enabled ? 1 : 0.5, duration: const Duration(milliseconds: 150), child: widget.child),
        ),
      ),
    );
  }
}

/// Glossy pill button with a chunky "pressable" bottom edge.
class KidButton extends StatelessWidget {
  const KidButton({super.key, required this.label, required this.onTap, this.icon, this.color, this.textColor, this.height = 52, this.fontSize = 22, this.expand = false, this.pulse = false, this.sound = Sfx.tap});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;
  final Color? textColor;
  final double height;
  final double fontSize;
  final bool expand;
  final bool pulse;
  final Sfx? sound;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final bg = color ?? t.accent;
    final fg = textColor ?? (color == null ? t.onAccent : t.ink);
    final shadow = Color.lerp(bg, Colors.black, 0.22)!;
    Widget b = Container(
      height: height.r,
      padding: EdgeInsets.symmetric(horizontal: 26.r),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: shadow, offset: Offset(0, 5.r)), if (t.glass) BoxShadow(color: bg.withValues(alpha: 0.45), blurRadius: 22.r)],
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(bg, Colors.white, 0.25)!, bg]),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, color: fg, size: (fontSize + 4).r), SizedBox(width: 8.r)],
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.display(fontSize.r, color: fg, weight: FontWeight.w600))),
        ],
      ),
    );
    if (pulse) {
      b = b.animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(end: 1.05, duration: 900.ms, curve: Curves.easeInOut);
    }
    return Bouncy(onTap: onTap, sound: sound, semanticLabel: label, child: b);
  }
}

/// Round icon button (back, sound, settings...). Always >= 44 px.
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.icon, required this.onTap, required this.label, this.color, this.iconColor, this.size = 48});
  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final Color? color;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final s = math.max(44.0, size.r);
    return Bouncy(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: color ?? Colors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
          border: color == null ? Border.all(color: Colors.white.withValues(alpha: 0.35)) : null,
        ),
        child: Icon(icon, color: iconColor ?? (color == null ? t.onBg : t.onAccent), size: s * 0.5),
      ),
    );
  }
}

/// Card / panel. Frosted glass in Dream Worlds, solid white in Tiny Planet.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding, this.radius = 26, this.color, this.theme});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? color;
  final KidTheme? theme;

  @override
  Widget build(BuildContext context) {
    final t = theme ?? ThemeService.to.t;
    final box = Container(
      padding: padding ?? EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: color ?? t.panel,
        borderRadius: BorderRadius.circular(radius.r),
        border: Border.all(color: t.panelBorder, width: t.glass ? 1 : 0),
        boxShadow: t.glass ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.18), offset: Offset(0, 6.r), blurRadius: 0)],
      ),
      child: child,
    );
    if (!t.glass) return box;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius.r),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14), child: box),
    );
  }
}

enum Idle { none, float, bounce, wiggle, breathe }

/// An SVG character with a gentle looping idle animation.
class Character extends StatelessWidget {
  const Character(this.asset, {super.key, required this.size, this.idle = Idle.float, this.delay = Duration.zero, this.semanticLabel});
  final String asset;
  final double size;
  final Idle idle;
  final Duration delay;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final img = SvgPicture.asset(asset, width: size, height: size, semanticsLabel: semanticLabel, excludeFromSemantics: semanticLabel == null);
    if (idle == Idle.none || MediaQuery.of(context).disableAnimations) return img;
    final a = img.animate(onPlay: (c) => c.repeat(reverse: true), delay: delay);
    return switch (idle) {
      Idle.float => a.moveY(begin: 0, end: -size * 0.06, duration: 1800.ms, curve: Curves.easeInOut),
      Idle.bounce => a.moveY(begin: 0, end: -size * 0.08, duration: 700.ms, curve: Curves.easeOut).scaleXY(begin: 1, end: 1.03, duration: 700.ms),
      Idle.wiggle => a.rotate(begin: -0.012, end: 0.012, duration: 1100.ms, curve: Curves.easeInOut),
      Idle.breathe => a.scaleXY(begin: 1, end: 1.04, duration: 1600.ms, curve: Curves.easeInOut),
      Idle.none => img,
    };
  }
}

class SpeechBubble extends StatelessWidget {
  const SpeechBubble(this.text, {super.key, this.maxWidth = 240, this.fontSize = 16});
  final String text;
  final double maxWidth;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth.r),
      padding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 8.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(18.r), topRight: Radius.circular(18.r), bottomRight: Radius.circular(18.r), bottomLeft: Radius.circular(5.r)),
      ),
      child: Text(text, style: t.display(fontSize.r, color: t.ink, weight: FontWeight.w600)),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(end: -4.r, duration: 1600.ms, curve: Curves.easeInOut);
  }
}

/// Five-point star (filled or empty), drawn so it is crisp at any size.
class StarIcon extends StatelessWidget {
  const StarIcon({super.key, required this.size, this.filled = true, this.color});
  final double size;
  final bool filled;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _StarPainter(filled ? (color ?? const Color(0xFFFFC83D)) : Colors.white.withValues(alpha: 0.28)));
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final r = s.width / 2, ri = r * 0.48;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : ri;
      final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.fill);
    canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.5)..style = PaintingStyle.stroke..strokeWidth = s.width * 0.05..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_StarPainter o) => o.color != color;
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 20, this.max = 3});
  final int stars;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (var i = 0; i < max; i++) Padding(padding: EdgeInsets.symmetric(horizontal: 1.r), child: StarIcon(size: size.r, filled: i < stars))],
      );
}

/// Glass/solid pill used in HUDs ("128 stars", "5-day streak").
class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.child, this.onTap, this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final pill = Container(
      height: 44.r,
      padding: EdgeInsets.symmetric(horizontal: 14.r),
      decoration: BoxDecoration(
        color: t.glass ? Colors.white.withValues(alpha: 0.14) : const Color(0xFF3E43A0),
        borderRadius: BorderRadius.circular(999),
        border: t.glass ? Border.all(color: Colors.white.withValues(alpha: 0.3)) : null,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [child]),
    );
    if (onTap == null) return Semantics(label: label, child: pill);
    return Bouncy(onTap: onTap, semanticLabel: label, child: pill);
  }
}

/// Small sparkle burst played over a correct answer.
class SparkleBurst extends StatelessWidget {
  const SparkleBurst({super.key, required this.trigger, this.size = 120, this.color = const Color(0xFFFFD777)});
  final int trigger;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (trigger == 0) return const SizedBox.shrink();
    return IgnorePointer(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (var i = 0; i < 8; i++)
              Transform.rotate(
                angle: i * math.pi / 4,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: StarIcon(size: size * 0.16, color: i.isEven ? color : Colors.white),
                ),
              ),
          ],
        ).animate(key: ValueKey(trigger)).scaleXY(begin: 0.3, end: 1.2, duration: 500.ms, curve: Curves.easeOut).fadeOut(delay: 250.ms, duration: 300.ms),
      ),
    );
  }
}

/// Wraps a child in a little horizontal shake whenever [trigger] changes.
class Shake extends StatelessWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) => trigger == 0 ? child : child.animate(key: ValueKey(trigger)).shakeX(hz: 5, amount: 6, duration: 420.ms);
}

/// Avatar or buddy face in a circle, with the equipped hat on top.
class ProfileFace extends StatelessWidget {
  const ProfileFace({super.key, required this.asset, required this.bg, required this.size, this.hatEmoji, this.ring});
  final String asset;
  final Color bg;
  final double size;
  final String? hatEmoji;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.12,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle, border: ring == null ? null : Border.all(color: ring!, width: size * 0.05)),
            padding: EdgeInsets.all(size * 0.1),
            child: SvgPicture.asset(asset),
          ),
          if (hatEmoji != null) Positioned(top: -size * 0.06, child: Text(hatEmoji!, style: TextStyle(fontSize: size * 0.36))),
        ],
      ),
    );
  }
}

extension ColorTools on Color {
  Color darken([double a = 0.2]) => Color.lerp(this, Colors.black, a)!;
  Color lighten([double a = 0.2]) => Color.lerp(this, Colors.white, a)!;
}

/// Centers content and caps it so tablets don't get stretched layouts.
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child, this.max = 1100});
  final Widget child;
  final double max;
  @override
  Widget build(BuildContext context) => Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: max.r), child: child));
}

/// Plain emoji rendering helper that scales nicely.
class Emo extends StatelessWidget {
  const Emo(this.e, {super.key, required this.size});
  final String e;
  final double size;
  @override
  Widget build(BuildContext context) => Text(e, textAlign: TextAlign.center, style: TextStyle(fontSize: size, height: 1.15), textScaler: TextScaler.noScaling);
}

/// Convenience: themed text in Fredoka.
Text kidTitle(String s, {double size = 26, Color? color, TextAlign? align, int? maxLines}) =>
    Text(s, textAlign: align, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis, style: ThemeService.to.t.display(size.r, color: color));

Text kidText(String s, {double size = 15, Color? color, TextAlign? align, FontWeight weight = FontWeight.w700, int? maxLines}) =>
    Text(s, textAlign: align, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis, style: ThemeService.to.t.body(size.r, color: color ?? ThemeService.to.t.onBgMuted, weight: weight));
