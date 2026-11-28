import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/letter_strokes.dart';
import '../../data/content/words.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import 'game_base.dart';

class TraceController extends GameController {
  late List<String> chars;
  late List<List<Offset>> samples; // per stroke, unit coords
  final strokeIndex = 0.obs;
  final cursor = 0.obs; // progress inside the current stroke
  final drawn = <List<Offset>>[].obs; // finished + current finger trails
  final trailColor = const Color(0xFFFF7A59).obs;
  int _offPath = 0, _onPath = 0;

  double get tolerance => age.pick(0.14, 0.11, 0.085);

  @override
  int get totalRounds => chars.length;

  String get char => chars[round.value];
  bool get isDigit => RegExp(r'[0-9]').hasMatch(char);

  PicWord? get hint => isDigit ? null : wordsByLetter[char.toLowerCase()]?.first;

  @override
  String get instruction => isDigit ? 'Trace the number $char' : 'Trace the letter $char';

  @override
  void speakInstruction() {
    final h = hint;
    TtsService.to.say(isDigit ? 'Trace the number ${numberWords[int.parse(char)]}. Start at the green dot!' : 'Trace the letter $char. $char is for ${h?.word ?? ''}. Start at the green dot!');
  }

  @override
  void setup() {
    chars = activity.param<String>('chars', 'ABC').split('');
    _build();
  }

  void _build() {
    samples = [for (final s in glyphStrokes[char]!) resample(s, 0.035)];
    strokeIndex.value = 0;
    cursor.value = 0;
    drawn.clear();
    drawn.add([]);
  }

  void setColor(Color c) => trailColor.value = c;

  void penDown(Offset u) {
    _offPath = 0;
    _onPath = 0;
    if (drawn.isEmpty || drawn.last.isNotEmpty) drawn.add([]);
    penMove(u);
  }

  void penMove(Offset u) {
    if (strokeIndex.value >= samples.length) return;
    final pts = samples[strokeIndex.value];
    var moved = false;
    for (var j = cursor.value; j < math.min(pts.length, cursor.value + 6); j++) {
      if ((pts[j] - u).distance < tolerance) {
        cursor.value = j + 1;
        moved = true;
      }
    }
    final near = pts.any((p) => (p - u).distance < tolerance * 1.6);
    near ? _onPath++ : _offPath++;
    if (moved || near) {
      drawn.last.add(u);
      drawn.refresh();
    }
    if (cursor.value >= pts.length) _strokeDone();
  }

  void penUp() {
    if (_offPath > 10 && _offPath > _onPath) {
      mistakes.value++;
      TtsService.to.say('Follow the dotted path. You can do it!');
    }
  }

  void _strokeDone() {
    AudioService.to.play(Sfx.pop);
    strokeIndex.value++;
    cursor.value = 0;
    drawn.add([]);
    if (strokeIndex.value >= samples.length) {
      final h = hint;
      good(say: isDigit ? '${numberWords[int.parse(char)]}! Great tracing!' : '$char! $char is for ${h?.word ?? ''}!');
      nextRound(wait: const Duration(milliseconds: 1500), build: _build);
    }
  }
}

class TraceView extends GetView<TraceController> {
  const TraceView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final colors = [t.worldColor('abc'), const Color(0xFF4DA3FF), const Color(0xFF5FD3A8), const Color(0xFFB07CFF), const Color(0xFFFF6FAE)];
    return GameScaffold(
      c: controller,
      child: Row(
        children: [
          // Picture hint
          SizedBox(
            width: 170.r,
            child: Obx(() {
              controller.round.value;
              final h = controller.hint;
              return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (h != null) ...[
                  Emo(h.pic, size: 84.r),
                  SizedBox(height: 6.r),
                  Text('${controller.char} is for ${h.word}', textAlign: TextAlign.center, style: t.display(19.r, color: t.glass ? Colors.white : t.ink, weight: FontWeight.w600)),
                ] else ...[
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [for (var i = 0; i < int.parse(controller.char); i++) Emo('⭐', size: 26.r)],
                  ),
                  SizedBox(height: 6.r),
                  Text(numberWords[int.parse(controller.char)], style: t.display(22.r, color: t.glass ? Colors.white : t.ink)),
                ],
              ]);
            }),
          ),
          // Tracing board
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final side = math.min(box.maxWidth, box.maxHeight);
              return Center(
                child: Container(
                  width: side,
                  height: side,
                  decoration: BoxDecoration(color: t.glass ? Colors.white.withValues(alpha: 0.08) : Colors.white, borderRadius: BorderRadius.circular(22.r)),
                  child: _TraceBoard(c: controller, side: side),
                ),
              );
            }),
          ),
          // Crayons
          SizedBox(
            width: 84.r,
            child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final col in colors)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 5.r),
                        child: Bouncy(
                          onTap: () => controller.setColor(col),
                          semanticLabel: 'Crayon color',
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            transform: Matrix4.translationValues(controller.trailColor.value == col ? -10.r : 0, 0, 0),
                            width: 64.r,
                            height: 40.r,
                            child: CustomPaint(painter: _CrayonPainter(col)),
                          ),
                        ),
                      ),
                  ],
                )),
          ),
        ],
      ),
    );
  }
}

class _TraceBoard extends StatefulWidget {
  const _TraceBoard({required this.c, required this.side});
  final TraceController c;
  final double side;
  @override
  State<_TraceBoard> createState() => _TraceBoardState();
}

class _TraceBoardState extends State<_TraceBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _hint = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _hint.dispose();
    super.dispose();
  }

  double get pad => widget.side * 0.14;
  Offset toUnit(Offset p) => Offset((p.dx - pad) / (widget.side - 2 * pad), (p.dy - pad) / (widget.side - 2 * pad));

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return GestureDetector(
      onPanStart: (d) => c.penDown(toUnit(d.localPosition)),
      onPanUpdate: (d) => c.penMove(toUnit(d.localPosition)),
      onPanEnd: (_) => c.penUp(),
      child: AnimatedBuilder(
        animation: _hint,
        builder: (_, _) => Obx(() => CustomPaint(
              size: Size.square(widget.side),
              painter: _TracePainter(
                strokes: c.samples,
                stroke: c.strokeIndex.value,
                cursor: c.cursor.value,
                drawn: c.drawn.toList(),
                color: c.trailColor.value,
                pad: pad,
                hint: _hint.value,
                glow: ThemeService.to.t.glass,
                round: c.round.value,
              ),
            )),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({required this.strokes, required this.stroke, required this.cursor, required this.drawn, required this.color, required this.pad, required this.hint, required this.glow, required this.round});
  final List<List<Offset>> strokes;
  final int stroke, cursor, round;
  final List<List<Offset>> drawn;
  final Color color;
  final double pad, hint;
  final bool glow;

  @override
  void paint(Canvas canvas, Size s) {
    final scale = s.width - 2 * pad;
    Offset px(Offset u) => Offset(pad + u.dx * scale, pad + u.dy * scale);
    Path pathOf(List<Offset> pts) {
      final p = Path();
      for (var i = 0; i < pts.length; i++) {
        final q = px(pts[i]);
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      return p;
    }

    final w = scale * 0.13;
    // Wide soft guide.
    for (final st in strokes) {
      canvas.drawPath(pathOf(st), Paint()..color = const Color(0xFFB9BEDB).withValues(alpha: 0.35)..strokeWidth = w..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    }
    // Dotted center line.
    final dot = Paint()..color = const Color(0xFF8C93B8);
    for (final st in strokes) {
      for (var i = 0; i < st.length; i += 2) {
        canvas.drawCircle(px(st[i]), scale * 0.008, dot);
      }
    }
    // Completed strokes in color.
    final done = Paint()..color = color..strokeWidth = w * 0.72..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    if (glow) done.maskFilter = const MaskFilter.blur(BlurStyle.solid, 6);
    for (var i = 0; i < math.min(stroke, strokes.length); i++) {
      canvas.drawPath(pathOf(strokes[i]), done);
    }
    // Current stroke progress.
    if (stroke < strokes.length && cursor > 1) {
      canvas.drawPath(pathOf(strokes[stroke].sublist(0, cursor)), done);
    }
    // Finger trail (thin, sparkly).
    final trail = Paint()..color = Colors.white.withValues(alpha: 0.7)..strokeWidth = w * 0.18..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    for (final d in drawn) {
      if (d.length > 1) canvas.drawPath(pathOf(d), trail);
    }
    if (stroke < strokes.length) {
      final st = strokes[stroke];
      // Start dot + number.
      final start = px(st[math.min(cursor, st.length - 1)]);
      canvas.drawCircle(start, w * 0.5, Paint()..color = const Color(0xFF5FD3A8));
      final tp = TextPainter(
        text: TextSpan(text: '${stroke + 1}', style: TextStyle(fontFamily: 'Fredoka', fontSize: w * 0.55, fontWeight: FontWeight.w700, color: const Color(0xFF1B2250))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, start - Offset(tp.width / 2, tp.height / 2));
      // Ghost hint dot travelling along the remaining stroke.
      final rem = st.sublist(math.min(cursor, st.length - 1));
      if (rem.length > 1) {
        final idx = (hint * (rem.length - 1)).floor();
        canvas.drawCircle(px(rem[idx]), w * 0.28, Paint()..color = color.withValues(alpha: 0.55 * (1 - hint)));
      }
    }
  }

  @override
  bool shouldRepaint(_TracePainter o) => true;
}

class _CrayonPainter extends CustomPainter {
  _CrayonPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final body = Path()
      ..moveTo(0, s.height / 2)
      ..lineTo(s.width * 0.22, s.height * 0.2)
      ..lineTo(s.width, s.height * 0.2)
      ..lineTo(s.width, s.height * 0.8)
      ..lineTo(s.width * 0.22, s.height * 0.8)
      ..close();
    canvas.drawPath(body, Paint()..color = color);
    canvas.drawPath(body, Paint()..color = const Color(0xFF1B2250)..style = PaintingStyle.stroke..strokeWidth = 2..strokeJoin = StrokeJoin.round);
    canvas.drawRect(Rect.fromLTWH(s.width * 0.45, s.height * 0.2, s.width * 0.12, s.height * 0.6), Paint()..color = Colors.white.withValues(alpha: 0.45));
  }

  @override
  bool shouldRepaint(_CrayonPainter o) => o.color != color;
}
