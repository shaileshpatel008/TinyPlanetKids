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

// =====================================================================
// Memory – flip cards and find the pairs.
// =====================================================================
const _decks = {
  'animals': ['🐶', '🐱', '🐰', '🦊', '🐼', '🐸', '🦁', '🐵'],
  'food': ['🍎', '🍌', '🍇', '🍓', '🍕', '🧁', '🍩', '🍉'],
  'colors': ['🔴', '🟠', '🟡', '🟢', '🔵', '🟣', '🟤', '⚪'],
  'nature': ['🌸', '🌻', '🍄', '🌳', '🌈', '⭐', '🌙', '☀️'],
};

class MemoryController extends GameController {
  final cards = <String>[].obs;
  final open = <int>[].obs;
  final matched = <int>{}.obs;
  bool _busy = false;

  int get pairs => age.pick(3, 6, 8);

  @override
  int get totalRounds => 1;

  @override
  String get instruction => 'Find the matching pairs!';

  @override
  int get stars => mistakes.value <= pairs ? 3 : (mistakes.value <= pairs * 2 ? 2 : 1);

  @override
  void setup() {
    final deck = _decks[activity.param<String>('deck', 'animals')] ?? _decks['animals']!;
    final pick = shuffled(deck).take(pairs).toList();
    cards.assignAll(shuffled([...pick, ...pick]));
  }

  void flip(int i) {
    if (_busy || open.contains(i) || matched.contains(i)) return;
    AudioService.to.play(Sfx.tap);
    open.add(i);
    if (open.length == 2) {
      _busy = true;
      final a = open[0], b = open[1];
      if (cards[a] == cards[b]) {
        later(this, 350, () {
          matched.addAll([a, b]);
          open.clear();
          _busy = false;
          good();
          if (matched.length == cards.length) {
            TtsService.to.say('You found them all!');
            finish();
          }
        });
      } else {
        mistakes.value++;
        later(this, 900, () {
          open.clear();
          _busy = false;
        });
      }
    }
  }
}

class MemoryView extends GetView<MemoryController> {
  const MemoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      trailing: Obx(() => InfoPill(child: Text('Pairs ${controller.matched.length ~/ 2} / ${controller.pairs}', style: t.display(16.r)))),
      child: LayoutBuilder(builder: (context, box) {
        final n = controller.cards.length;
        final cols = n <= 6 ? 3 : (n <= 12 ? 6 : 8);
        final rows = (n / cols).ceil();
        final gap = 10.r;
        final w = math.min((box.maxWidth - gap * (cols - 1)) / cols, ((box.maxHeight - gap * (rows - 1)) / rows) / 1.2);
        return Center(
          child: Obx(() => Wrap(
                spacing: gap,
                runSpacing: gap,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < n; i++)
                    SizedBox(
                      width: w,
                      height: w * 1.2,
                      child: _FlipCard(
                        front: controller.open.contains(i) || controller.matched.contains(i),
                        matched: controller.matched.contains(i),
                        emoji: controller.cards[i],
                        onTap: () => controller.flip(i),
                      ),
                    ).animate().fadeIn(delay: (40 * i).ms).scaleXY(begin: 0.6, end: 1, curve: Curves.easeOutBack),
                ],
              )),
        );
      }),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({required this.front, required this.matched, required this.emoji, required this.onTap});
  final bool front, matched;
  final String emoji;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return Bouncy(
      onTap: onTap,
      sound: null,
      semanticLabel: front ? emoji : 'Hidden card',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: front ? 1 : 0),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
        builder: (_, v, _) {
          final showFront = v >= 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..rotateY(math.pi * v),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(showFront ? math.pi : 0),
              child: LayoutBuilder(builder: (_, b) {
                return Container(
                  decoration: BoxDecoration(
                    color: showFront ? (matched ? const Color(0xFFC9F2E1) : Colors.white) : t.accent,
                    borderRadius: BorderRadius.circular(b.maxWidth * 0.18),
                    border: Border.all(color: matched ? const Color(0xFF2E9E74) : Colors.white, width: 3),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), offset: const Offset(0, 4))],
                    gradient: showFront ? null : LinearGradient(colors: [t.accent.lighten(0.2), t.accent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                  alignment: Alignment.center,
                  child: showFront ? Emo(emoji, size: b.maxWidth * 0.56) : StarIcon(size: b.maxWidth * 0.42, color: Colors.white),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}

// =====================================================================
// Maze – help the buddy reach the treat. Swipe or use the arrows.
// =====================================================================
class MazeController extends GameController {
  late int cols, rows;

  /// walls[r][c] = {top, right, bottom, left}
  late List<List<List<bool>>> walls;
  final pos = const math.Point<int>(0, 0).obs;
  final visited = <math.Point<int>>{}.obs;

  @override
  int get totalRounds => 1;

  @override
  String get instruction => 'Help ${theme.mascotName} reach the star!';

  @override
  void setup() {
    final big = activity.param<bool>('bigger', false);
    cols = age.pick(5, 7, big ? 10 : 9);
    rows = age.pick(3, 4, big ? 6 : 5);
    _generate(math.Random(activity.param<int>('seed', 1) * 31 + age.index));
    visited.add(pos.value);
  }

  void _generate(math.Random r) {
    walls = List.generate(rows, (_) => List.generate(cols, (_) => [true, true, true, true]));
    final seen = List.generate(rows, (_) => List.filled(cols, false));
    final stack = <math.Point<int>>[const math.Point(0, 0)];
    seen[0][0] = true;
    while (stack.isNotEmpty) {
      final cur = stack.last;
      final nbrs = <(math.Point<int>, int)>[];
      if (cur.y > 0 && !seen[cur.y - 1][cur.x]) nbrs.add((math.Point(cur.x, cur.y - 1), 0));
      if (cur.x < cols - 1 && !seen[cur.y][cur.x + 1]) nbrs.add((math.Point(cur.x + 1, cur.y), 1));
      if (cur.y < rows - 1 && !seen[cur.y + 1][cur.x]) nbrs.add((math.Point(cur.x, cur.y + 1), 2));
      if (cur.x > 0 && !seen[cur.y][cur.x - 1]) nbrs.add((math.Point(cur.x - 1, cur.y), 3));
      if (nbrs.isEmpty) {
        stack.removeLast();
        continue;
      }
      final (n, d) = nbrs[r.nextInt(nbrs.length)];
      walls[cur.y][cur.x][d] = false;
      walls[n.y][n.x][(d + 2) % 4] = false;
      seen[n.y][n.x] = true;
      stack.add(n);
    }
  }

  void move(int dir) {
    final p = pos.value;
    if (walls[p.y][p.x][dir]) {
      AudioService.to.play(Sfx.wrong, volume: 0.3);
      return;
    }
    final next = switch (dir) { 0 => math.Point(p.x, p.y - 1), 1 => math.Point(p.x + 1, p.y), 2 => math.Point(p.x, p.y + 1), _ => math.Point(p.x - 1, p.y) };
    if (visited.contains(next) && next != p) {
      // Backtracking is fine – it's how mazes are solved.
    }
    pos.value = next;
    visited.add(next);
    AudioService.to.play(Sfx.tap, volume: 0.5);
    if (next.x == cols - 1 && next.y == rows - 1) {
      good(say: 'You found the way!');
      finish(delay: const Duration(milliseconds: 1200));
    }
  }
}

class MazeView extends GetView<MazeController> {
  const MazeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    Widget arrow(IconData i, int d, String label) => RoundButton(icon: i, label: label, color: t.accent, onTap: () => controller.move(d), size: 58);
    return GameScaffold(
      c: controller,
      playfieldColor: const Color(0xFF6BCB77),
      child: Row(children: [
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            final cell = math.min(box.maxWidth / controller.cols, box.maxHeight / controller.rows);
            final w = cell * controller.cols, h = cell * controller.rows;
            Offset? start;
            return Center(
              child: GestureDetector(
                onPanStart: (d) => start = d.localPosition,
                onPanUpdate: (d) {
                  if (start == null) return;
                  final delta = d.localPosition - start!;
                  if (delta.distance > cell * 0.45) {
                    controller.move(delta.dx.abs() > delta.dy.abs() ? (delta.dx > 0 ? 1 : 3) : (delta.dy > 0 ? 2 : 0));
                    start = d.localPosition;
                  }
                },
                child: SizedBox(
                  width: w,
                  height: h,
                  child: Obx(() {
                    final p = controller.pos.value;
                    return Stack(children: [
                      CustomPaint(size: Size(w, h), painter: _MazePainter(controller.walls, controller.visited.toSet(), t.accent)),
                      Positioned(
                        left: (controller.cols - 1) * cell,
                        top: (controller.rows - 1) * cell,
                        child: SizedBox(width: cell, height: cell, child: Center(child: StarIcon(size: cell * 0.6).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(end: 1.2, duration: 700.ms))),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        left: p.x * cell,
                        top: p.y * cell,
                        child: SizedBox(width: cell, height: cell, child: Center(child: Character(t.mascot('happy'), size: cell * 0.9, idle: Idle.bounce))),
                      ),
                    ]);
                  }),
                ),
              ),
            );
          }),
        ),
        SizedBox(width: 10.r),
        SizedBox(
          width: 190.r,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Swipe or tap the arrows', textAlign: TextAlign.center, style: t.body(13.r, color: const Color(0xFF1B2250), weight: FontWeight.w800)),
            SizedBox(height: 10.r),
            arrow(Icons.keyboard_arrow_up_rounded, 0, 'Up'),
            SizedBox(height: 6.r),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              arrow(Icons.keyboard_arrow_left_rounded, 3, 'Left'),
              SizedBox(width: 58.r),
              arrow(Icons.keyboard_arrow_right_rounded, 1, 'Right'),
            ]),
            SizedBox(height: 6.r),
            arrow(Icons.keyboard_arrow_down_rounded, 2, 'Down'),
          ]),
        ),
      ]),
    );
  }
}

class _MazePainter extends CustomPainter {
  _MazePainter(this.walls, this.visited, this.trail);
  final List<List<List<bool>>> walls;
  final Set<math.Point<int>> visited;
  final Color trail;

  @override
  void paint(Canvas canvas, Size s) {
    final rows = walls.length, cols = walls[0].length;
    final cw = s.width / cols, ch = s.height / rows;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(14)), Paint()..color = const Color(0xFFFFE9B8));
    final v = Paint()..color = trail.withValues(alpha: 0.45);
    for (final p in visited) {
      canvas.drawCircle(Offset((p.x + 0.5) * cw, (p.y + 0.5) * ch), math.min(cw, ch) * 0.14, v);
    }
    final hedge = Paint()
      ..color = const Color(0xFF3FA34D)
      ..strokeWidth = math.min(cw, ch) * 0.16
      ..strokeCap = StrokeCap.round;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final x = c * cw, y = r * ch;
        final w = walls[r][c];
        if (w[0]) canvas.drawLine(Offset(x, y), Offset(x + cw, y), hedge);
        if (w[1]) canvas.drawLine(Offset(x + cw, y), Offset(x + cw, y + ch), hedge);
        if (w[2]) canvas.drawLine(Offset(x, y + ch), Offset(x + cw, y + ch), hedge);
        if (w[3]) canvas.drawLine(Offset(x, y), Offset(x, y + ch), hedge);
      }
    }
  }

  @override
  bool shouldRepaint(_MazePainter o) => o.visited.length != visited.length;
}

// =====================================================================
// Jigsaw – drag the pieces into place to finish the picture.
// =====================================================================
class JigsawController extends GameController {
  late int cols, rows;
  late int scene;
  final placed = <int>{}.obs;
  late List<int> tray;

  @override
  int get totalRounds => 1;

  @override
  String get instruction => 'Finish the picture! Drag each piece into place.';

  @override
  void setup() {
    scene = activity.param<int>('scene', 0);
    cols = age.pick(2, 3, 3);
    rows = age.pick(2, 2, 3);
    tray = shuffled(List.generate(cols * rows, (i) => i));
  }

  void drop(int piece, int slot) {
    if (piece == slot) {
      placed.add(piece);
      AudioService.to.play(Sfx.pop);
      sparkle.value++;
      if (placed.length == cols * rows) {
        good(say: 'Ta-da! You finished the puzzle!');
        finish(delay: const Duration(milliseconds: 1600));
      }
    } else {
      bad(say: 'Not quite! Try another spot.');
    }
  }

  /// Little ones can tap a piece to send it home.
  void tapPiece(int piece) {
    if (age == AgeGroup.tiny) drop(piece, piece);
  }
}

class JigsawView extends GetView<JigsawController> {
  const JigsawView({super.key});

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      c: controller,
      child: LayoutBuilder(builder: (context, box) {
        final boardH = box.maxHeight;
        final boardW = math.min(box.maxWidth * 0.62, boardH * 1.5);
        final bh = boardW / 1.5;
        final pw = boardW / controller.cols, ph = bh / controller.rows;
        final scene = _Scene(index: controller.scene, w: boardW, h: bh);
        Widget piece(int i, {double scale = 1}) {
          final c = i % controller.cols, r = i ~/ controller.cols;
          return SizedBox(
            width: pw * scale,
            height: ph * scale,
            child: FittedBox(
              child: SizedBox(
                width: pw,
                height: ph,
                child: ClipRect(
                  child: OverflowBox(
                    maxWidth: boardW,
                    maxHeight: bh,
                    alignment: Alignment(controller.cols == 1 ? 0 : -1 + 2 * c / (controller.cols - 1), controller.rows == 1 ? 0 : -1 + 2 * r / (controller.rows - 1)),
                    child: scene,
                  ),
                ),
              ),
            ),
          );
        }

        return Obx(() => Row(children: [
              // Board
              Container(
                width: boardW,
                height: bh,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14.r), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), offset: Offset(0, 5.r))]),
                clipBehavior: Clip.antiAlias,
                child: Stack(children: [
                  Opacity(opacity: 0.18, child: scene),
                  for (var i = 0; i < controller.cols * controller.rows; i++)
                    Positioned(
                      left: (i % controller.cols) * pw,
                      top: (i ~/ controller.cols) * ph,
                      child: DragTarget<int>(
                        onAcceptWithDetails: (d) => controller.drop(d.data, i),
                        builder: (_, cand, _) => Container(
                          width: pw,
                          height: ph,
                          decoration: BoxDecoration(border: Border.all(color: cand.isNotEmpty ? const Color(0xFFFFC83D) : Colors.white, width: cand.isNotEmpty ? 4 : 1.5)),
                          child: controller.placed.contains(i) ? piece(i).animate().scaleXY(begin: 1.2, end: 1, curve: Curves.easeOutBack, duration: 400.ms) : null,
                        ),
                      ),
                    ),
                ]),
              ),
              SizedBox(width: 14.r),
              // Tray
              Expanded(
                child: Shake(
                  trigger: controller.shake.value,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    runAlignment: WrapAlignment.center,
                    spacing: 10.r,
                    runSpacing: 10.r,
                    children: [
                      for (final i in controller.tray.where((i) => !controller.placed.contains(i)))
                        Draggable<int>(
                          data: i,
                          feedback: Material(color: Colors.transparent, child: Opacity(opacity: 0.9, child: piece(i))),
                          childWhenDragging: Opacity(opacity: 0.2, child: piece(i, scale: 0.7)),
                          child: Bouncy(
                            onTap: () => controller.tapPiece(i),
                            sound: Sfx.tap,
                            semanticLabel: 'Puzzle piece',
                            child: Container(
                              decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 3), borderRadius: BorderRadius.circular(8.r), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 6.r)]),
                              child: ClipRRect(borderRadius: BorderRadius.circular(6.r), child: piece(i, scale: 0.7)),
                            ).animate(onPlay: (c) => c.repeat(reverse: true), delay: (i * 170).ms).rotate(begin: -0.02, end: 0.02, duration: 1100.ms),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ]));
      }),
    );
  }
}

/// Painted puzzle pictures (day, sunset, night) with the theme mascot.
class _Scene extends StatelessWidget {
  const _Scene({required this.index, required this.w, required this.h});
  final int index;
  final double w, h;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final skies = [
      [const Color(0xFF8FD3FF), const Color(0xFFDDF3FF)],
      [const Color(0xFFFF9A6B), const Color(0xFFFFE0B0)],
      [const Color(0xFF14204A), const Color(0xFF4B3A8C)],
    ];
    final sky = skies[index % 3];
    return SizedBox(
      width: w,
      height: h,
      child: Stack(children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky)))),
        Positioned.fill(child: CustomPaint(painter: _ScenePainter(index % 3))),
        Positioned(left: w * 0.36, top: h * 0.3, child: Character(t.mascot(index == 2 ? 'sleepy' : 'cheer'), size: h * 0.5, idle: Idle.none)),
        Positioned(left: w * 0.08, top: h * 0.62, child: Emo(index == 2 ? '🦉' : '🌷', size: h * 0.16)),
        Positioned(right: w * 0.08, top: h * 0.6, child: Emo(index == 1 ? '🐞' : '🐰', size: h * 0.16)),
      ]),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.i);
  final int i;
  @override
  void paint(Canvas c, Size s) {
    if (i == 2) {
      c.drawCircle(Offset(s.width * 0.82, s.height * 0.18), s.height * 0.1, Paint()..color = const Color(0xFFFFE58A));
      final star = Paint()..color = Colors.white;
      for (var k = 0; k < 18; k++) {
        c.drawCircle(Offset(s.width * ((k * 37) % 100) / 100, s.height * ((k * 23) % 45) / 100), 1.8, star);
      }
    } else {
      c.drawCircle(Offset(s.width * 0.84, s.height * 0.18), s.height * 0.11, Paint()..color = const Color(0xFFFFC83D));
      final colors = [const Color(0xFFFF6FAE), const Color(0xFFFFC83D), const Color(0xFF5FD3A8), const Color(0xFF4DA3FF)];
      for (var k = 0; k < 4; k++) {
        c.drawArc(
          Rect.fromCenter(center: Offset(s.width * 0.5, s.height * 0.86), width: s.width * (0.86 - k * 0.09), height: s.height * (1.2 - k * 0.12)),
          math.pi,
          math.pi,
          false,
          Paint()..color = colors[k]..style = PaintingStyle.stroke..strokeWidth = s.height * 0.04,
        );
      }
    }
    final hill = Path()
      ..moveTo(0, s.height * 0.8)
      ..quadraticBezierTo(s.width * 0.5, s.height * 0.62, s.width, s.height * 0.8)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(hill, Paint()..color = i == 2 ? const Color(0xFF3B2E6E) : const Color(0xFF6BCB77));
  }

  @override
  bool shouldRepaint(_ScenePainter o) => o.i != i;
}
