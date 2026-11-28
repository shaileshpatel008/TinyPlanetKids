import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import 'game_base.dart';

// ---------------------------------------------------------------------
// Shape geometry (unit square paths).
// ---------------------------------------------------------------------
class ShapeDef {
  const ShapeDef(this.id, this.name, this.color);
  final String id, name;
  final Color color;
}

const shapeDefs = [
  ShapeDef('circle', 'circle', Color(0xFFFF6FAE)),
  ShapeDef('square', 'square', Color(0xFFFFC83D)),
  ShapeDef('triangle', 'triangle', Color(0xFF8E7CFF)),
  ShapeDef('star', 'star', Color(0xFFFF7A59)),
  ShapeDef('heart', 'heart', Color(0xFFFF5A7A)),
  ShapeDef('diamond', 'diamond', Color(0xFF2EC4B6)),
  ShapeDef('hexagon', 'hexagon', Color(0xFF4DA3FF)),
  ShapeDef('oval', 'oval', Color(0xFF6BCB77)),
];

Path shapePath(String id, Size s) {
  final w = s.width, h = s.height;
  switch (id) {
    case 'circle':
      return Path()..addOval(Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.84, h * 0.84));
    case 'oval':
      return Path()..addOval(Rect.fromLTWH(w * 0.04, h * 0.2, w * 0.92, h * 0.6));
    case 'square':
      return Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.12, h * 0.12, w * 0.76, h * 0.76), Radius.circular(w * 0.08)));
    case 'triangle':
      return Path()
        ..moveTo(w * 0.5, h * 0.08)
        ..lineTo(w * 0.94, h * 0.88)
        ..lineTo(w * 0.06, h * 0.88)
        ..close();
    case 'diamond':
      return Path()
        ..moveTo(w * 0.5, h * 0.04)
        ..lineTo(w * 0.92, h * 0.5)
        ..lineTo(w * 0.5, h * 0.96)
        ..lineTo(w * 0.08, h * 0.5)
        ..close();
    case 'hexagon':
      final p = Path();
      for (var i = 0; i < 6; i++) {
        final a = math.pi / 3 * i;
        final q = Offset(w / 2 + w * 0.44 * math.cos(a), h / 2 + h * 0.44 * math.sin(a));
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      return p..close();
    case 'heart':
      return Path()
        ..moveTo(w * 0.5, h * 0.9)
        ..cubicTo(w * 0.12, h * 0.66, w * 0.0, h * 0.42, w * 0.14, h * 0.24)
        ..cubicTo(w * 0.28, h * 0.06, w * 0.46, h * 0.14, w * 0.5, h * 0.3)
        ..cubicTo(w * 0.54, h * 0.14, w * 0.72, h * 0.06, w * 0.86, h * 0.24)
        ..cubicTo(w * 1.0, h * 0.42, w * 0.88, h * 0.66, w * 0.5, h * 0.9)
        ..close();
    case 'star':
    default:
      final p = Path();
      for (var i = 0; i < 10; i++) {
        final a = -math.pi / 2 + i * math.pi / 5;
        final r = i.isEven ? 0.47 : 0.22;
        final q = Offset(w / 2 + w * r * math.cos(a), h * 0.53 + h * r * math.sin(a));
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      return p..close();
  }
}

class ShapePainter extends CustomPainter {
  ShapePainter(this.id, {required this.fill, this.stroke, this.dashed = false, this.face = false});
  final String id;
  final Color fill;
  final Color? stroke;
  final bool dashed;
  final bool face;

  @override
  void paint(Canvas canvas, Size s) {
    final path = shapePath(id, s);
    canvas.drawPath(path, Paint()..color = fill);
    if (stroke != null) {
      final paint = Paint()..color = stroke!..style = PaintingStyle.stroke..strokeWidth = s.width * 0.05..strokeJoin = StrokeJoin.round;
      if (!dashed) {
        canvas.drawPath(path, paint);
      } else {
        for (final m in path.computeMetrics()) {
          var d = 0.0;
          while (d < m.length) {
            canvas.drawPath(m.extractPath(d, math.min(d + s.width * 0.08, m.length)), paint);
            d += s.width * 0.14;
          }
        }
      }
    }
    if (face) {
      final ink = Paint()..color = const Color(0xFF1B2250);
      final cy = id == 'triangle' ? s.height * 0.62 : s.height * 0.5;
      canvas.drawCircle(Offset(s.width * 0.4, cy), s.width * 0.045, ink);
      canvas.drawCircle(Offset(s.width * 0.6, cy), s.width * 0.045, ink);
      final smile = Path()
        ..moveTo(s.width * 0.42, cy + s.height * 0.1)
        ..quadraticBezierTo(s.width * 0.5, cy + s.height * 0.17, s.width * 0.58, cy + s.height * 0.1);
      canvas.drawPath(smile, Paint()..color = const Color(0xFF1B2250)..style = PaintingStyle.stroke..strokeWidth = s.width * 0.035..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(ShapePainter o) => o.id != id || o.fill != fill || o.stroke != stroke || o.dashed != dashed;
}

Widget shapeWidget(String id, double size, {Color? fill, Color? stroke, bool dashed = false, bool face = true}) {
  final d = shapeDefs.firstWhere((e) => e.id == id);
  return CustomPaint(size: Size.square(size), painter: ShapePainter(id, fill: fill ?? d.color, stroke: stroke ?? Colors.white, dashed: dashed, face: face));
}

// =====================================================================
// Shape sorter – drag (or tap) each shape into its matching hole.
// =====================================================================
class ShapeSortController extends GameController {
  late List<ShapeDef> shapes;
  final placed = <String>{}.obs;
  final hover = RxnString();

  @override
  int get totalRounds => 1;

  @override
  String get instruction => 'Help the shapes find their homes!';

  @override
  void setup() {
    final set = activity.param<int>('set', 0);
    final n = age.pick(3, 4, 6);
    final base = [
      ['circle', 'square', 'triangle', 'star'],
      ['star', 'heart', 'diamond', 'circle', 'oval', 'square'],
      ['hexagon', 'oval', 'heart', 'diamond', 'triangle', 'star'],
    ][set % 3];
    final ids = base.take(n).toList();
    while (ids.length < n) {
      ids.add(shapeDefs.firstWhere((d) => !ids.contains(d.id)).id);
    }
    shapes = [for (final id in ids) shapeDefs.firstWhere((d) => d.id == id)];
  }

  void drop(String shape, String hole) {
    if (shape == hole) {
      place(shape);
    } else {
      final d = shapeDefs.firstWhere((e) => e.id == shape);
      bad(say: 'That\'s not the ${d.name}\'s home. Try another!');
    }
  }

  void place(String id) {
    if (placed.contains(id)) return;
    placed.add(id);
    final d = shapeDefs.firstWhere((e) => e.id == id);
    good(say: 'The ${d.name} is home!');
    if (placed.length == shapes.length) finish(delay: const Duration(milliseconds: 1500));
  }
}

class ShapeSortView extends GetView<ShapeSortController> {
  const ShapeSortView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final hole = math.min(100.r, R.size.width / (controller.shapes.length + 2.5));
    return GameScaffold(
      c: controller,
      child: Obx(() {
        final loose = controller.shapes.where((s) => !controller.placed.contains(s.id)).toList();
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Sorter box
            Container(
              padding: EdgeInsets.symmetric(horizontal: 18.r, vertical: 14.r),
              decoration: BoxDecoration(
                color: t.worldColor('shapes'),
                borderRadius: BorderRadius.circular(26.r),
                boxShadow: [BoxShadow(color: t.worldColor('shapes').darken(0.25), offset: Offset(0, 8.r))],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (final s in controller.shapes)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.r),
                    child: DragTarget<String>(
                      onWillAcceptWithDetails: (d) {
                        controller.hover.value = s.id;
                        return true;
                      },
                      onLeave: (_) => controller.hover.value = null,
                      onAcceptWithDetails: (d) {
                        controller.hover.value = null;
                        controller.drop(d.data, s.id);
                      },
                      builder: (_, _, _) {
                        final isPlaced = controller.placed.contains(s.id);
                        final hot = controller.hover.value == s.id;
                        return AnimatedContainer(
                          duration: 150.ms,
                          width: hole + 16.r,
                          height: hole + 16.r,
                          decoration: BoxDecoration(color: t.worldColor('shapes').darken(hot ? 0.3 : 0.18), borderRadius: BorderRadius.circular(20.r)),
                          alignment: Alignment.center,
                          child: isPlaced
                              ? shapeWidget(s.id, hole).animate().scaleXY(begin: 1.5, end: 1, curve: Curves.elasticOut, duration: 700.ms)
                              : shapeWidget(s.id, hole, fill: Colors.black.withValues(alpha: 0.22), stroke: Colors.white70, dashed: true, face: false),
                        );
                      },
                    ),
                  ),
              ]),
            ),
            // Loose pieces
            SizedBox(
              height: hole + 30.r,
              child: Shake(
                trigger: controller.shake.value,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (final (i, s) in loose.indexed)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.r),
                      child: Draggable<String>(
                        data: s.id,
                        feedback: Material(color: Colors.transparent, child: shapeWidget(s.id, hole * 1.15)),
                        childWhenDragging: Opacity(opacity: 0.25, child: shapeWidget(s.id, hole)),
                        onDragStarted: () {
                          AudioService.to.play(Sfx.tap);
                          TtsService.to.say(s.name);
                        },
                        child: Bouncy(
                          onTap: () => controller.place(s.id),
                          sound: null,
                          semanticLabel: '${s.name} shape',
                          child: shapeWidget(s.id, hole).animate(onPlay: (c) => c.repeat(reverse: true), delay: (i * 200).ms).moveY(begin: 0, end: -10, duration: 900.ms, curve: Curves.easeInOut),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
          ],
        );
      }),
    );
  }
}

// =====================================================================
// Color mixing – pick two paints to make the target color.
// =====================================================================
class Paint2 {
  const Paint2(this.id, this.name, this.color);
  final String id, name;
  final Color color;
}

const _paints = [
  Paint2('red', 'red', Color(0xFFFF4D4D)),
  Paint2('yellow', 'yellow', Color(0xFFFFD43B)),
  Paint2('blue', 'blue', Color(0xFF3D8BFF)),
  Paint2('white', 'white', Color(0xFFFFFFFF)),
];

const _mixes = {
  'red+yellow': ('orange', Color(0xFFFF9A2E)),
  'blue+yellow': ('green', Color(0xFF4CBF56)),
  'blue+red': ('purple', Color(0xFF9B5DE5)),
  'red+white': ('pink', Color(0xFFFF9EC4)),
  'blue+white': ('light blue', Color(0xFF9FD0FF)),
  'white+yellow': ('cream', Color(0xFFFFF0A8)),
};

class ColorMixController extends GameController {
  late List<String> targets;
  final sel = <String>[].obs;
  final mixColor = const Color(0xFFF1F2F8).obs;
  final mixName = ''.obs;
  bool _locked = false;

  List<Paint2> get paints => age == AgeGroup.big ? _paints : _paints.take(3).toList();

  @override
  int get totalRounds => targets.length;
  String get target => targets[round.value];
  Color get targetColor => _mixes.values.firstWhere((m) => m.$1 == target).$2;

  @override
  String get instruction => 'Mix two paints to make $target!';

  @override
  void setup() {
    final basic = ['orange', 'green', 'purple'];
    final extra = ['pink', 'light blue'];
    final r = activity.param<int>('round', 0);
    targets = age.pick(shuffled(basic).take(2).toList(), shuffled(basic), [...shuffled(basic).take(2 + r % 2), ...shuffled(extra).take(2)]);
  }

  void tapPaint(Paint2 p) {
    if (_locked) return;
    if (sel.contains(p.id)) {
      sel.remove(p.id);
    } else if (sel.length < 2) {
      sel.add(p.id);
    }
    AudioService.to.play(Sfx.pop);
    if (sel.length == 1) {
      mixColor.value = p.color;
      mixName.value = p.name;
      TtsService.to.say(p.name);
    } else if (sel.isEmpty) {
      mixColor.value = const Color(0xFFF1F2F8);
      mixName.value = '';
    }
    if (sel.length == 2) {
      final key = ([...sel]..sort()).join('+');
      final m = _mixes[key];
      if (m == null) return;
      mixColor.value = m.$2;
      mixName.value = m.$1;
      _locked = true;
      if (m.$1 == target) {
        good(say: '${sel[0]} and ${sel[1]} make ${m.$1}!');
        nextRound(wait: const Duration(milliseconds: 1800), build: _reset);
      } else {
        bad(say: 'That makes ${m.$1}! Let\'s try again for $target.');
        later(this, 1600, _reset);
      }
    }
  }

  void _reset() {
    sel.clear();
    mixColor.value = const Color(0xFFF1F2F8);
    mixName.value = '';
    _locked = false;
  }
}

class ColorMixView extends GetView<ColorMixController> {
  const ColorMixView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      child: Obx(() {
        controller.round.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final p in controller.paints)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 5.r),
                  child: Bouncy(
                    onTap: () => controller.tapPaint(p),
                    sound: null,
                    semanticLabel: '${p.name} paint',
                    child: AnimatedContainer(
                      duration: 200.ms,
                      width: 150.r,
                      height: 62.r,
                      padding: EdgeInsets.symmetric(horizontal: 10.r),
                      decoration: BoxDecoration(
                        color: t.glass ? Colors.white.withValues(alpha: 0.16) : Colors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: controller.sel.contains(p.id) ? t.accent : Colors.transparent, width: 4.r),
                      ),
                      child: Row(children: [
                        Container(width: 40.r, height: 40.r, decoration: BoxDecoration(color: p.color, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE1E4F2), width: 2))),
                        SizedBox(width: 10.r),
                        Text(p.name, style: t.display(20.r, color: t.glass ? Colors.white : t.ink, weight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
            ]),
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Make', style: t.display(22.r, color: t.glass ? Colors.white : t.ink)),
                SizedBox(width: 10.r),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 6.r),
                  decoration: BoxDecoration(color: controller.targetColor, borderRadius: BorderRadius.circular(99), boxShadow: [BoxShadow(color: controller.targetColor.withValues(alpha: 0.6), blurRadius: 18.r)]),
                  child: Text(controller.target, style: t.display(24.r, color: const Color(0xFF1B2250))),
                ).animate(key: ValueKey(controller.target)).scaleXY(begin: 0.5, end: 1, curve: Curves.elasticOut, duration: 800.ms),
              ]),
              SizedBox(height: 14.r),
              SizedBox(
                width: 240.r,
                height: 190.r,
                child: Stack(alignment: Alignment.center, children: [
                  Positioned(
                    top: 30.r,
                    child: AnimatedContainer(
                      duration: 500.ms,
                      curve: Curves.easeOut,
                      width: 200.r,
                      height: 56.r,
                      decoration: BoxDecoration(color: controller.mixColor.value, borderRadius: BorderRadius.all(Radius.elliptical(100.r, 28.r))),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(begin: 1, end: 1.04, duration: 900.ms),
                  ),
                  Positioned(
                    top: 56.r,
                    child: Container(
                      width: 220.r,
                      height: 120.r,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(bottom: Radius.circular(110.r)), border: Border.all(color: const Color(0xFFE1E4F2), width: 4)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          CircleAvatar(radius: 6.r, backgroundColor: const Color(0xFF1B2250)),
                          SizedBox(width: 30.r),
                          CircleAvatar(radius: 6.r, backgroundColor: const Color(0xFF1B2250)),
                        ]),
                        SizedBox(height: 6.r),
                        Icon(Icons.sentiment_very_satisfied_rounded, size: 28.r, color: const Color(0xFF1B2250)),
                      ]),
                    ),
                  ),
                ]),
              ),
              Text(controller.mixName.value.isEmpty ? 'Pick two paints' : controller.mixName.value, style: t.display(24.r, color: t.glass ? Colors.white : t.ink)),
            ]),
          ],
        );
      }),
    );
  }
}

// =====================================================================
// Patterns – what comes next?
// =====================================================================
class PatternController extends GameController {
  final seq = <String>[].obs;
  final options = <String>[].obs;
  final states = <int>[].obs;
  late String answer;

  @override
  int get totalRounds => age.pick(3, 4, 5);

  @override
  String get instruction => 'What comes next?';

  List<String> get pool {
    if (activity.param<bool>('numbers', false)) return ['1', '2', '3', '4', '5'];
    if (activity.param<bool>('shapes', false)) return ['🔴', '🟦', '🔺', '⭐', '💚'];
    return ['🍎', '🍌', '🍇', '🍓', '🍊', '🫐'];
  }

  @override
  void setup() => _build();

  void _build() {
    final hard = activity.param<bool>('hard', false);
    final p = shuffled(pool);
    final templates = age == AgeGroup.tiny
        ? [[0, 1]]
        : age == AgeGroup.little && !hard
            ? [[0, 1], [0, 0, 1], [0, 1, 1]]
            : [[0, 1, 2], [0, 0, 1, 1], [0, 1, 1], [0, 0, 1]];
    final tpl = templates[rnd.nextInt(templates.length)];
    final full = <String>[];
    for (var i = 0; full.length < math.max(6, tpl.length * 2 + 1); i++) {
      full.add(p[tpl[i % tpl.length]]);
    }
    answer = full.last;
    seq.assignAll(full.sublist(0, full.length - 1));
    final opts = {answer, ...p.take(3)}.take(3).toList();
    while (opts.length < 3) {
      opts.add(p[opts.length + 2]);
    }
    options.assignAll(shuffled(opts));
    states.assignAll(List.filled(options.length, 0));
  }

  void pick(int i) {
    if (states.contains(1)) return;
    if (options[i] == answer) {
      states[i] = 1;
      good();
      TtsService.to.cheer();
      nextRound(wait: const Duration(milliseconds: 1400), build: _build);
    } else {
      states[i] = -1;
      bad(say: 'Look at the pattern again!');
      later(this, 600, () => states[i] = 0);
    }
  }
}

class PatternView extends GetView<PatternController> {
  const PatternView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final isNum = controller.activity.param<bool>('numbers', false);
    Widget item(String s, double size) => isNum ? Text(s, style: t.display(size * 0.8, color: t.glass ? Colors.white : t.ink)) : Emo(s, size: size);
    return GameScaffold(
      c: controller,
      child: Obx(() {
        controller.round.value;
        final n = controller.seq.length + 1;
        final cell = math.min(86.r, (R.size.width - 80.r) / (n + 1));
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // The "train"
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final (i, s) in controller.seq.indexed)
                Container(
                  width: cell,
                  height: cell,
                  margin: EdgeInsets.symmetric(horizontal: 3.r),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: [const Color(0xFFFFC83D), const Color(0xFF5FD3A8), const Color(0xFFFF8FB1), const Color(0xFF7DB8EC)][i % 4].withValues(alpha: t.glass ? 0.4 : 1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: item(s, cell * 0.62),
                ).animate(key: ValueKey('${controller.round.value}-$i')).fadeIn(delay: (60 * i).ms).moveX(begin: -20, end: 0),
              Container(
                width: cell,
                height: cell,
                margin: EdgeInsets.symmetric(horizontal: 3.r),
                alignment: Alignment.center,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r), border: Border.all(color: t.accent, width: 4.r)),
                child: controller.states.contains(1) ? item(controller.answer, cell * 0.62) : Text('?', style: t.display(cell * 0.5, color: t.accent)),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeOut(begin: 1, duration: 900.ms, curve: Curves.easeInOut),
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < controller.options.length; i++)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.r),
                  child: ChoiceCard(
                    onTap: () => controller.pick(i),
                    state: controller.states[i],
                    width: 104,
                    height: 104,
                    label: controller.options[i],
                    child: item(controller.options[i], 58.r),
                  ),
                ),
            ]),
          ],
        );
      }),
    );
  }
}
