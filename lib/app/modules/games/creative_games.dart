import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/library.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import 'game_base.dart';

// =====================================================================
// Coloring book – tap a part of the picture to fill it.
// Pages are vector regions in a 300 x 200 design space.
// =====================================================================
class Region {
  const Region(this.name, this.build);
  final String name;
  final Path Function() build;
}

Path _oval(double l, double t, double w, double h) => Path()..addOval(Rect.fromLTWH(l, t, w, h));
Path _rect(double l, double t, double w, double h, [double r = 6]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r)));
Path _poly(List<double> xy) {
  final p = Path()..moveTo(xy[0], xy[1]);
  for (var i = 2; i < xy.length; i += 2) {
    p.lineTo(xy[i], xy[i + 1]);
  }
  return p..close();
}

final Map<String, List<Region>> coloringPages = {
  'turtle': [
    Region('sun', () => _oval(250, 10, 40, 40)),
    Region('ground', () => Path()..moveTo(0, 170)..quadraticBezierTo(150, 150, 300, 170)..lineTo(300, 200)..lineTo(0, 200)..close()),
    Region('legs', () => Path()..addPath(_oval(80, 140, 28, 28), Offset.zero)..addPath(_oval(178, 140, 28, 28), Offset.zero)),
    Region('head', () => _oval(205, 92, 58, 48)),
    Region('shell', () => Path()..moveTo(64, 150)..quadraticBezierTo(70, 60, 150, 56)..quadraticBezierTo(228, 60, 232, 150)..close()),
    Region('spots', () => Path()..addPath(_poly([132, 82, 150, 74, 168, 82, 168, 102, 150, 110, 132, 102]), Offset.zero)..addPath(_poly([96, 114, 112, 108, 128, 114, 128, 132, 112, 138, 96, 132]), Offset.zero)..addPath(_poly([172, 114, 188, 108, 204, 114, 204, 132, 188, 138, 172, 132]), Offset.zero)),
  ],
  'rocket': [
    Region('planet', () => _oval(18, 120, 70, 70)),
    Region('flame', () => _poly([132, 168, 168, 168, 150, 198])),
    Region('fins', () => Path()..addPath(_poly([122, 120, 98, 168, 126, 162]), Offset.zero)..addPath(_poly([178, 120, 202, 168, 174, 162]), Offset.zero)),
    Region('body', () => Path()..moveTo(150, 14)..quadraticBezierTo(190, 50, 180, 168)..lineTo(120, 168)..quadraticBezierTo(110, 50, 150, 14)..close()),
    Region('window', () => _oval(134, 60, 32, 32)),
    Region('star', () => _poly([250, 30, 256, 44, 270, 46, 259, 55, 263, 69, 250, 61, 237, 69, 241, 55, 230, 46, 244, 44])),
  ],
  'house': [
    Region('sky sun', () => _oval(240, 14, 40, 40)),
    Region('grass', () => _rect(0, 168, 300, 32, 0)),
    Region('tree top', () => _oval(10, 60, 70, 70)),
    Region('tree trunk', () => _rect(38, 120, 14, 50, 3)),
    Region('walls', () => _rect(100, 90, 130, 80, 4)),
    Region('roof', () => _poly([90, 94, 165, 34, 240, 94])),
    Region('door', () => _rect(150, 124, 30, 46, 4)),
    Region('window', () => _rect(112, 106, 28, 26, 4)),
    Region('window 2', () => _rect(190, 106, 28, 26, 4)),
  ],
  'fish': [
    Region('sand', () => Path()..moveTo(0, 176)..quadraticBezierTo(150, 160, 300, 176)..lineTo(300, 200)..lineTo(0, 200)..close()),
    Region('seaweed', () => Path()..addPath(_rect(30, 110, 12, 70, 6), Offset.zero)..addPath(_rect(258, 120, 12, 60, 6), Offset.zero)),
    Region('tail', () => _poly([210, 100, 262, 66, 262, 134])),
    Region('body', () => _oval(70, 60, 150, 80)),
    Region('fin', () => _poly([130, 62, 160, 34, 170, 64])),
    Region('bubbles', () => Path()..addPath(_oval(60, 30, 16, 16), Offset.zero)..addPath(_oval(44, 8, 12, 12), Offset.zero)),
  ],
};

class ColoringController extends GameController {
  late List<Region> regions;
  late List<Path> paths;
  final fills = <int, Color>{}.obs;
  final color = const Color(0xFFFF5A4E).obs;

  static const palette = [
    Color(0xFFFF5A4E), Color(0xFFFF9A2E), Color(0xFFFFC83D), Color(0xFF6BCB77), Color(0xFF2EC4B6),
    Color(0xFF4DA3FF), Color(0xFF9B5DE5), Color(0xFFFF8FB1), Color(0xFFA8693F), Color(0xFFFFFFFF),
  ];

  @override
  int get totalRounds => 1;

  @override
  String get instruction => 'Pick a color and tap the picture!';

  @override
  void setup() {
    regions = coloringPages[activity.param<String>('page', 'turtle')] ?? coloringPages['turtle']!;
    paths = [for (final r in regions) r.build()];
  }

  void tapAt(Offset design) {
    for (var i = paths.length - 1; i >= 0; i--) {
      if (paths[i].contains(design)) {
        fills[i] = color.value;
        AudioService.to.play(Sfx.pop, volume: 0.7);
        if (fills.length == regions.length) TtsService.to.say('Beautiful! Tap done when you\'re finished.');
        return;
      }
    }
  }

  void done() {
    good(say: 'What a masterpiece!');
    finish();
  }
}

class ColoringView extends GetView<ColoringController> {
  const ColoringView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      playfieldColor: Colors.white,
      trailing: Obx(() => controller.fills.length >= math.min(3, controller.regions.length)
          ? KidButton(label: 'Done', icon: Icons.check_rounded, onTap: controller.done, height: 44, fontSize: 18, color: const Color(0xFF5FD3A8))
          : const SizedBox.shrink()),
      child: Row(children: [
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            final scale = math.min(box.maxWidth / 300, box.maxHeight / 200);
            return Center(
              child: GestureDetector(
                onTapDown: (d) => controller.tapAt(d.localPosition / scale),
                child: Obx(() => CustomPaint(
                      size: Size(300 * scale, 200 * scale),
                      painter: _ColoringPainter(controller.paths, Map.of(controller.fills), scale),
                    )),
              ),
            );
          }),
        ),
        SizedBox(width: 10.r),
        SizedBox(
          width: 120.r,
          child: Obx(() => GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 8.r,
                crossAxisSpacing: 8.r,
                shrinkWrap: true,
                children: [
                  for (final col in ColoringController.palette)
                    Bouncy(
                      onTap: () => controller.color.value = col,
                      semanticLabel: 'Paint color',
                      child: AnimatedContainer(
                        duration: 150.ms,
                        decoration: BoxDecoration(
                          color: col,
                          shape: BoxShape.circle,
                          border: Border.all(color: controller.color.value == col ? t.ink : const Color(0xFFE1E4F2), width: controller.color.value == col ? 4.r : 2),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), offset: Offset(0, 3.r))],
                        ),
                      ),
                    ),
                ],
              )),
        ),
      ]),
    );
  }
}

class _ColoringPainter extends CustomPainter {
  _ColoringPainter(this.paths, this.fills, this.scale);
  final List<Path> paths;
  final Map<int, Color> fills;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(scale);
    final outline = Paint()
      ..color = const Color(0xFF1B2250)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < paths.length; i++) {
      canvas.drawPath(paths[i], Paint()..color = fills[i] ?? Colors.white);
      canvas.drawPath(paths[i], outline);
    }
  }

  @override
  bool shouldRepaint(_ColoringPainter o) => true;
}

// =====================================================================
// Music – xylophone (Tiny Planet) / glowing jelly bells (Dream Worlds).
// Free play or follow a song.
// =====================================================================
class MusicController extends GameController {
  Song? song;
  final step = 0.obs;
  final last = (-1).obs;
  final played = 0.obs;

  static const names = ['C', 'D', 'E', 'F', 'G', 'A', 'B', 'C'];
  static const colors = [Color(0xFFFF5A4E), Color(0xFFFF9A2E), Color(0xFFFFC83D), Color(0xFF6BCB77), Color(0xFF2EC4B6), Color(0xFF4DA3FF), Color(0xFF8E7CFF), Color(0xFFFF6FAE)];

  @override
  bool get pausesMusic => true;

  @override
  int get totalRounds => 1;

  int? get target => song == null || step.value >= song!.notes.length ? null : song!.notes[step.value];

  @override
  String get instruction => song == null ? 'Play your own song!' : 'Play "${song!.title}" – tap the glowing one';

  @override
  void setup() {
    final id = activity.param<String>('song', '');
    song = songs.firstWhereOrNull((s) => s.id == id);
  }

  void hit(int i) {
    AudioService.to.note(i);
    last.value = i;
    played.value++;
    if (song != null) {
      if (i == target) {
        step.value++;
        if (step.value >= song!.notes.length) {
          good(say: 'You played ${song!.title}!', sound: false);
          finish(delay: const Duration(milliseconds: 1400));
        }
      }
    } else if (played.value == 24) {
      TtsService.to.say('What a lovely song! Tap done when you\'re finished.');
    }
  }

  void done() {
    good(say: 'Bravo! What a musician!', sound: false);
    finish();
  }
}

class MusicView extends GetView<MusicController> {
  const MusicView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      playfieldColor: const Color(0xFFF2E8FF),
      trailing: Obx(() => controller.song == null && controller.played.value >= 8
          ? KidButton(label: 'Done', icon: Icons.check_rounded, onTap: controller.done, height: 44, fontSize: 18, color: const Color(0xFF5FD3A8))
          : controller.song != null
              ? InfoPill(child: Text('${controller.step.value} / ${controller.song!.notes.length}', style: t.display(16.r)))
              : const SizedBox.shrink()),
      child: LayoutBuilder(builder: (context, box) {
        final w = (box.maxWidth - 16.r * 9) / 8;
        return Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: t.glass ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < 8; i++)
                  Padding(
                    padding: EdgeInsets.only(top: t.glass ? (i.isEven ? 10.r : 40.r) : 0),
                    child: Bouncy(
                      onTap: () => controller.hit(i),
                      sound: null,
                      semanticLabel: 'Note ${MusicController.names[i]}',
                      child: t.glass
                          ? _JellyBell(color: MusicController.colors[i], width: w, glow: controller.target == i, hit: controller.last.value == i ? controller.played.value : 0, label: MusicController.names[i])
                          : _Bar(color: MusicController.colors[i], width: w, height: box.maxHeight * (0.95 - i * 0.06), glow: controller.target == i, hit: controller.last.value == i ? controller.played.value : 0, label: MusicController.names[i]),
                    ),
                  ),
              ],
            ));
      }),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.color, required this.width, required this.height, required this.glow, required this.hit, required this.label});
  final Color color;
  final double width, height;
  final bool glow;
  final int hit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    Widget bar = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [BoxShadow(color: color.darken(0.25), offset: Offset(0, 6.r)), if (glow) BoxShadow(color: const Color(0xFFFFC83D).withValues(alpha: 0.9), blurRadius: 22.r, spreadRadius: 4.r)],
      ),
      padding: EdgeInsets.symmetric(vertical: 12.r),
      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        CircleAvatar(radius: 6.r, backgroundColor: Colors.white70),
        Column(children: [
          Icon(Icons.sentiment_very_satisfied_rounded, color: const Color(0xFF1B2250), size: width * 0.5),
          Text(label, style: t.display(22.r, color: const Color(0xFF1B2250))),
        ]),
        CircleAvatar(radius: 6.r, backgroundColor: Colors.white70),
      ]),
    );
    if (hit > 0) bar = bar.animate(key: ValueKey(hit)).scaleXY(begin: 0.92, end: 1, duration: 260.ms, curve: Curves.elasticOut);
    if (glow) bar = bar.animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(end: 1.04, duration: 500.ms);
    return bar;
  }
}

class _JellyBell extends StatelessWidget {
  const _JellyBell({required this.color, required this.width, required this.glow, required this.hit, required this.label});
  final Color color;
  final double width;
  final bool glow;
  final int hit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    Widget bell = SizedBox(
      width: width,
      child: Column(children: [
        Container(
          width: width,
          height: width * 0.8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(width), bottom: Radius.circular(width * 0.16)),
            gradient: RadialGradient(center: const Alignment(-0.3, -0.4), colors: [Colors.white, color.withValues(alpha: 0.8), color.withValues(alpha: 0.45)]),
            boxShadow: [BoxShadow(color: color.withValues(alpha: glow ? 0.95 : 0.5), blurRadius: glow ? 30.r : 14.r, spreadRadius: glow ? 4.r : 0)],
          ),
          alignment: Alignment.center,
          child: Icon(Icons.sentiment_very_satisfied_rounded, color: const Color(0xFF2A1B4D), size: width * 0.42),
        ),
        CustomPaint(size: Size(width, width * 0.9), painter: _TentaclePainter(color)),
        Text(label, style: t.display(20.r)),
      ]),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -8, duration: (1400 + width.toInt() % 5 * 120).ms, curve: Curves.easeInOut);
    if (hit > 0) bell = bell.animate(key: ValueKey(hit)).scaleXY(begin: 0.88, end: 1, duration: 300.ms, curve: Curves.elasticOut);
    return bell;
  }
}

class _TentaclePainter extends CustomPainter {
  _TentaclePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.8)
      ..strokeWidth = s.width * 0.06
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var k = 0; k < 4; k++) {
      final x = s.width * (0.2 + 0.2 * k);
      final path = Path()
        ..moveTo(x, 0)
        ..quadraticBezierTo(x + (k.isEven ? -8 : 8), s.height * 0.5, x, s.height * 0.9);
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_TentaclePainter o) => false;
}

// =====================================================================
// Sorting – drag each item into the right basket (or tap item, then bin).
// =====================================================================
class SortingController extends GameController {
  late SortSet set;
  late List<(String, String, int)> items;
  final done = <int>{}.obs;
  final selected = (-1).obs;
  final hotBin = (-1).obs;

  @override
  int get totalRounds => 1;

  @override
  String get instruction => set.title;

  @override
  void setup() {
    final id = activity.param<String>('set', 'homes');
    set = sortSets.firstWhere((s) => s.id == id, orElse: () => sortSets.first);
    items = shuffled(set.items).take(age.pick(4, 6, set.items.length)).toList();
  }

  void drop(int item, int bin) {
    selected.value = -1;
    final it = items[item];
    if (it.$3 == bin) {
      done.add(item);
      good(say: 'Yes! The ${it.$2} goes in ${set.bins[bin].$1.toLowerCase()}.');
      if (done.length == items.length) finish(delay: const Duration(milliseconds: 1500));
    } else {
      bad(say: 'Hmm, does the ${it.$2} go there? Try again!');
    }
  }

  void tapItem(int i) {
    selected.value = i;
    TtsService.to.say(items[i].$2);
  }

  void tapBin(int b) {
    if (selected.value >= 0) drop(selected.value, b);
  }
}

class SortingView extends GetView<SortingController> {
  const SortingView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final binColors = [const Color(0xFF7CC8FF), const Color(0xFFBFE6A8), const Color(0xFFC9F2C4), const Color(0xFFFFE3A8)];
    return GameScaffold(
      c: controller,
      child: Obx(() => Column(children: [
            Expanded(
              flex: 6,
              child: Row(children: [
                for (var b = 0; b < controller.set.bins.length; b++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(5.r),
                      child: DragTarget<int>(
                        onWillAcceptWithDetails: (_) {
                          controller.hotBin.value = b;
                          return true;
                        },
                        onLeave: (_) => controller.hotBin.value = -1,
                        onAcceptWithDetails: (d) {
                          controller.hotBin.value = -1;
                          controller.drop(d.data, b);
                        },
                        builder: (_, _, _) => Bouncy(
                          onTap: () => controller.tapBin(b),
                          sound: null,
                          semanticLabel: controller.set.bins[b].$1,
                          child: AnimatedContainer(
                            duration: 150.ms,
                            decoration: BoxDecoration(
                              color: binColors[b % binColors.length].withValues(alpha: t.glass ? 0.5 : 1),
                              borderRadius: BorderRadius.circular(22.r),
                              border: Border.all(color: controller.hotBin.value == b || controller.selected.value >= 0 ? t.accent : Colors.white, width: 4.r),
                            ),
                            child: Column(children: [
                              SizedBox(height: 6.r),
                              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Emo(controller.set.bins[b].$2, size: 30.r),
                                SizedBox(width: 6.r),
                                Text(controller.set.bins[b].$1, style: t.display(20.r, color: const Color(0xFF1B2250))),
                              ]),
                              Expanded(
                                child: Wrap(alignment: WrapAlignment.center, runAlignment: WrapAlignment.center, spacing: 4.r, children: [
                                  for (final i in controller.done.where((i) => controller.items[i].$3 == b))
                                    Emo(controller.items[i].$1, size: 40.r).animate().scaleXY(begin: 1.6, end: 1, curve: Curves.elasticOut, duration: 700.ms),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
            Expanded(
              flex: 3,
              child: Shake(
                trigger: controller.shake.value,
                child: Wrap(alignment: WrapAlignment.center, runAlignment: WrapAlignment.center, spacing: 14.r, runSpacing: 6.r, children: [
                  for (var i = 0; i < controller.items.length; i++)
                    if (!controller.done.contains(i))
                      Draggable<int>(
                        data: i,
                        feedback: Material(color: Colors.transparent, child: Emo(controller.items[i].$1, size: 66.r)),
                        childWhenDragging: Opacity(opacity: 0.25, child: Emo(controller.items[i].$1, size: 54.r)),
                        onDragStarted: () => TtsService.to.say(controller.items[i].$2),
                        child: Bouncy(
                          onTap: () => controller.tapItem(i),
                          semanticLabel: controller.items[i].$2,
                          child: Container(
                            width: 76.r,
                            height: 76.r,
                            decoration: BoxDecoration(
                              color: t.glass ? Colors.white.withValues(alpha: 0.16) : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: controller.selected.value == i ? t.accent : Colors.transparent, width: 4.r),
                            ),
                            alignment: Alignment.center,
                            child: Emo(controller.items[i].$1, size: 46.r),
                          ).animate(onPlay: (c) => c.repeat(reverse: true), delay: (i * 140).ms).moveY(end: -6, duration: 900.ms),
                        ),
                      ),
                ]),
              ),
            ),
          ])),
    );
  }
}

// =====================================================================
// Sequence – put the steps of a daily routine in order.
// =====================================================================
class SequenceController extends GameController {
  late Routine routine;
  final doneCount = 0.obs;
  late List<int> order;

  @override
  int get totalRounds => 1;

  @override
  String get instruction => '${routine.title}: what happens first?';

  @override
  void setup() {
    final id = activity.param<String>('routine', 'teeth');
    routine = routines.firstWhere((r) => r.id == id, orElse: () => routines.first);
    order = shuffled(List.generate(routine.steps.length, (i) => i));
    if (age == AgeGroup.tiny) doneCount.value = 1;
  }

  void tap(int step) {
    if (step == doneCount.value) {
      doneCount.value++;
      final s = routine.steps[step];
      if (doneCount.value == routine.steps.length) {
        good(say: '${s.$2}! You did it in the right order!');
        finish(delay: const Duration(milliseconds: 1500));
      } else {
        good(say: '${s.$2}. What comes next?');
      }
    } else {
      bad(say: 'Hmm, what do we do ${doneCount.value == 0 ? 'first' : 'next'}?');
    }
  }
}

class SequenceView extends GetView<SequenceController> {
  const SequenceView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final steps = controller.routine.steps;
    return GameScaffold(
      c: controller,
      child: Obx(() {
        final n = controller.doneCount.value;
        return Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < steps.length; i++)
              Container(
                width: 136.r,
                height: 120.r,
                margin: EdgeInsets.symmetric(horizontal: 6.r),
                decoration: BoxDecoration(
                  color: i < n ? (t.glass ? Colors.white.withValues(alpha: 0.2) : Colors.white) : Colors.transparent,
                  borderRadius: BorderRadius.circular(22.r),
                  border: Border.all(color: i == n ? t.accent : (i < n ? Colors.white : (t.glass ? Colors.white30 : const Color(0xFF9FD9C2))), width: 4.r),
                ),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: -10.r,
                    top: -10.r,
                    child: CircleAvatar(radius: 16.r, backgroundColor: const Color(0xFF4B4FD1), child: Text('${i + 1}', style: t.display(16.r, color: Colors.white))),
                  ),
                  if (i < n)
                    Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Emo(steps[i].$1, size: 50.r),
                        Text(steps[i].$2, textAlign: TextAlign.center, style: t.body(13.r, color: t.glass ? Colors.white : t.ink, weight: FontWeight.w800)),
                      ]).animate().scaleXY(begin: 0.4, end: 1, curve: Curves.elasticOut, duration: 600.ms),
                    ),
                ]),
              ),
          ]),
          Shake(
            trigger: controller.shake.value,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final i in controller.order)
                if (i >= n)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.r),
                    child: ChoiceCard(
                      onTap: () => controller.tap(i),
                      width: 130,
                      height: 112,
                      label: steps[i].$2,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Emo(steps[i].$1, size: 48.r),
                        Text(steps[i].$2, textAlign: TextAlign.center, style: t.body(13.r, color: t.glass ? Colors.white : t.ink, weight: FontWeight.w800)),
                      ]),
                    ),
                  ),
            ]),
          ),
        ]);
      }),
    );
  }
}
