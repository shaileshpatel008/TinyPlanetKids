import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/library.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import 'game_base.dart';

/// Read-along storybook: narrated with word-by-word highlighting.
class StoryController extends GameController {
  late Story story;
  final reading = false.obs;

  @override
  bool get pausesMusic => true;

  @override
  int get totalRounds => story.pages.length;

  String _hero(String s) => s.replaceAll('{hero}', theme.mascotName);
  String get title => _hero(story.title);
  StoryPage get page => story.pages[round.value];
  String get text => _hero(page.text);

  @override
  String get instruction => title;

  @override
  void setup() {
    final id = activity.param<String>('story', stories.first.id);
    story = stories.firstWhere((s) => s.id == id, orElse: () => stories.first);
  }

  @override
  void speakInstruction() => read();

  Future<void> read() async {
    reading.value = true;
    await TtsService.to.say(text);
    reading.value = false;
  }

  void next() {
    AudioService.to.play(Sfx.whoosh, volume: 0.6);
    if (round.value + 1 >= story.pages.length) {
      finish(delay: const Duration(milliseconds: 200));
    } else {
      round.value++;
      read();
    }
  }

  void prev() {
    if (round.value == 0) return;
    AudioService.to.play(Sfx.whoosh, volume: 0.6);
    round.value--;
    read();
  }
}

class StoryView extends GetView<StoryController> {
  const StoryView({super.key});

  static const _skies = [
    [Color(0xFF8FD3FF), Color(0xFFDDF3FF)],
    [Color(0xFF3B2A73), Color(0xFFFFB8A0)],
    [Color(0xFF14204A), Color(0xFF4B3A8C)],
  ];

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      padPlayfield: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12.r, 0, 12.r, 12.r),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26.r),
          child: Obx(() {
            final page = controller.page;
            final sky = _skies[page.sky.clamp(0, 2)];
            return Row(
              children: [
                // Scene
                Expanded(
                  flex: 11,
                  child: AnimatedContainer(
                    duration: 600.ms,
                    decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky)),
                    child: LayoutBuilder(builder: (context, box) {
                      return Stack(clipBehavior: Clip.hardEdge, children: [
                        if (page.sky == 2)
                          for (var i = 0; i < 14; i++)
                            Positioned(
                              left: (i * 97 % 100) / 100 * box.maxWidth,
                              top: (i * 37 % 50) / 100 * box.maxHeight,
                              child: StarIcon(size: (6 + i % 3 * 3).r, color: Colors.white).animate(onPlay: (c) => c.repeat(reverse: true), delay: (i * 150).ms).fadeOut(duration: 1400.ms, begin: 1),
                            ),
                        // Parallax hills
                        Positioned(
                          left: -40.r,
                          right: -40.r,
                          bottom: -10.r,
                          child: CustomPaint(size: Size(box.maxWidth + 80.r, box.maxHeight * 0.38), painter: _HillPainter(page.sky == 0 ? const Color(0xFF9BE08F) : const Color(0xFF8E6BB8)))
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .moveX(begin: 0, end: -16, duration: const Duration(seconds: 6)),
                        ),
                        Positioned(
                          left: -60.r,
                          right: -60.r,
                          bottom: -20.r,
                          child: CustomPaint(size: Size(box.maxWidth + 120.r, box.maxHeight * 0.26), painter: _HillPainter(page.sky == 0 ? const Color(0xFF6BCB77) : const Color(0xFF6E4F9C)))
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .moveX(begin: 0, end: -34, duration: const Duration(seconds: 6)),
                        ),
                        for (final (i, p) in page.props.indexed)
                          Positioned(
                            left: box.maxWidth * (0.12 + 0.72 * (page.props.length == 1 ? 0.75 : i / (page.props.length - 1))),
                            top: box.maxHeight * (0.12 + (i.isEven ? 0.0 : 0.16)),
                            child: Emo(p, size: 46.r).animate(key: ValueKey('${controller.round.value}-$i'), onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -10, duration: (1600 + 300 * i).ms, curve: Curves.easeInOut),
                          ),
                        AnimatedPositioned(
                          duration: 900.ms,
                          curve: Curves.easeInOutCubic,
                          left: box.maxWidth * page.heroX - 70.r,
                          bottom: box.maxHeight * 0.14,
                          child: Character(t.mascot(page.heroMood), size: 140.r, idle: page.heroMood == 'sleepy' ? Idle.breathe : Idle.bounce),
                        ),
                      ]);
                    }),
                  ),
                ),
                // Text page
                Expanded(
                  flex: 9,
                  child: Container(
                    color: const Color(0xFFFFF8EE),
                    padding: EdgeInsets.fromLTRB(22.r, 18.r, 22.r, 14.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(controller.title.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: t.body(11.r, color: const Color(0xFF8C74F0), weight: FontWeight.w800)),
                        SizedBox(height: 10.r),
                        Expanded(child: SingleChildScrollView(child: _ReadAlong(text: controller.text))),
                        Row(children: [
                          RoundButton(icon: Icons.chevron_left_rounded, label: 'Previous page', onTap: controller.round.value == 0 ? null : controller.prev, color: Colors.white, iconColor: const Color(0xFF2A1B4D)),
                          SizedBox(width: 8.r),
                          RoundButton(
                            icon: controller.reading.value ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                            label: 'Read to me',
                            onTap: controller.read,
                            color: const Color(0xFF8C74F0),
                            iconColor: Colors.white,
                            size: 56,
                          ),
                          SizedBox(width: 8.r),
                          RoundButton(icon: Icons.chevron_right_rounded, label: 'Next page', onTap: controller.next, color: Colors.white, iconColor: const Color(0xFF2A1B4D)),
                          const Spacer(),
                          Text('${controller.round.value + 1} / ${controller.totalRounds}', style: t.body(13.r, color: const Color(0xFF6B5F8A), weight: FontWeight.w800)),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _ReadAlong extends StatelessWidget {
  const _ReadAlong({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final tts = TtsService.to;
    final words = RegExp(r'\S+').allMatches(text).toList();
    return Obx(() {
      final s = tts.wordStart.value, e = tts.wordEnd.value;
      return Wrap(
        spacing: 8.r,
        runSpacing: 4.r,
        children: [
          for (final m in words)
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: EdgeInsets.symmetric(horizontal: 3.r),
              decoration: BoxDecoration(
                color: s >= 0 && m.start < e && m.end > s ? const Color(0xFFFFE58A) : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(m.group(0)!, style: TextStyle(fontFamily: 'Fredoka', fontSize: 27.r, fontWeight: FontWeight.w500, color: const Color(0xFF2A1B4D), height: 1.3)),
            ),
        ],
      );
    });
  }
}

class _HillPainter extends CustomPainter {
  _HillPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()..moveTo(0, s.height);
    p.lineTo(0, s.height * 0.5);
    for (var i = 0; i < 4; i++) {
      final x0 = s.width * i / 4, x1 = s.width * (i + 1) / 4;
      p.quadraticBezierTo((x0 + x1) / 2, i.isEven ? 0 : s.height * 0.25, x1, s.height * 0.5);
    }
    p.lineTo(s.width, s.height);
    p.close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HillPainter o) => o.color != color;
}
