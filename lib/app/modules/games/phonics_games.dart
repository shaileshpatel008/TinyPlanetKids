import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/words.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import 'game_base.dart';

// =====================================================================
// Sound match – hear a sound, tap the picture that starts with it.
// =====================================================================
class SoundMatchController extends GameController {
  late List<String> letters;
  final choices = <PicWord>[].obs;
  final states = <int>[].obs;
  late PicWord answer;

  @override
  int get totalRounds => letters.length;
  String get letter => letters[round.value];
  String get sound => letterSounds[letter] ?? letter;

  @override
  String get instruction => 'Which one starts with "${letter.toUpperCase()}"?';

  @override
  void speakInstruction() => TtsService.to.say('Which one starts with $sound? $sound!');

  @override
  void setup() {
    final base = activity.param<String>('letters', 'abc').split('');
    letters = age == AgeGroup.big ? [...base, ...shuffled(base)] : base;
    _build();
  }

  void _build() {
    final n = age.pick(2, 3, 4);
    final pool = wordsByLetter[letter]!;
    answer = pool[rnd.nextInt(pool.length)];
    final others = shuffled(wordsByLetter.entries.where((e) => e.key != letter).expand((e) => e.value)).take(n - 1);
    choices.assignAll(shuffled([answer, ...others]));
    states.assignAll(List.filled(choices.length, 0));
  }

  void pick(int i) {
    if (states.contains(1)) return;
    final w = choices[i];
    if (w.word == answer.word) {
      states[i] = 1;
      good(say: '$sound, ${w.word}!');
      nextRound(wait: const Duration(milliseconds: 1600), build: _build);
    } else {
      states[i] = -1;
      bad(say: 'That\'s ${w.word}. Which one starts with $sound?');
      later(this, 600, () => states[i] = 0);
    }
  }
}

class SoundMatchView extends GetView<SoundMatchController> {
  const SoundMatchView({super.key});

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
            Bouncy(
              onTap: controller.speakInstruction,
              semanticLabel: 'Hear the sound again',
              child: Container(
                width: 130.r,
                height: 130.r,
                decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: t.accent.darken(0.2), offset: Offset(0, 6.r)), BoxShadow(color: t.accent.withValues(alpha: 0.5), blurRadius: 30.r)]),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(controller.letter, style: t.display(62.r, color: t.onAccent)),
                  Icon(Icons.volume_up_rounded, color: t.onAccent, size: 22.r),
                ]),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(end: 1.06, duration: 900.ms),
            ),
            Row(
              children: [
                for (var i = 0; i < controller.choices.length; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 7.r),
                    child: ChoiceCard(
                      onTap: () => controller.pick(i),
                      state: controller.states[i],
                      width: controller.choices.length > 3 ? 118 : 140,
                      height: 170,
                      label: controller.choices[i].word,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Emo(controller.choices[i].pic, size: 66.r),
                        SizedBox(height: 6.r),
                        Text(controller.choices[i].word, style: t.display(20.r, color: t.glass ? Colors.white : t.ink, weight: FontWeight.w600)),
                      ]),
                    ).animate(key: ValueKey('${controller.round.value}-$i')).fadeIn(delay: (100 * i).ms).moveY(begin: 30, end: 0, curve: Curves.easeOutBack),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

// =====================================================================
// Letter bubbles – pop every bubble showing the target letter.
// =====================================================================
class Bubble {
  Bubble(this.id, this.char, this.x, this.speed, this.offset, this.size, this.born);
  final int id;
  final String char;
  final double x, speed, offset, size, born;

  /// Vertical position (1.1 = just below the field, -0.35 = gone above).
  double y(double now) => 1.1 - (((now - born) * speed + offset) % 1.45);
}

class BubblesController extends GameController {
  late String letter;
  final bubbles = <Bubble>[].obs;
  final popped = <int>{}.obs;
  final found = 0.obs;
  int _ids = 0;
  final wobble = (-1).obs;
  final clock = Stopwatch()..start();
  double get now => clock.elapsedMilliseconds / 1000;

  int get goal => age.pick(3, 4, 6);

  @override
  int get totalRounds => 1;

  @override
  String get instruction => 'Pop every bubble with "$letter"!';

  @override
  void speakInstruction() => TtsService.to.say('Pop every bubble with the letter $letter. ${letterSounds[letter]}!');

  @override
  void setup() {
    letter = activity.param<String>('letter', 'b');
    final n = age.pick(7, 9, 11);
    for (var i = 0; i < n; i++) {
      bubbles.add(_spawn(i % 2 == 0 || i < 3, offset: 1.45 * i / n));
    }
  }

  Bubble _spawn(bool target, {double offset = 0}) {
    final other = 'abcdefghijklmnopqrstuvwxyz'.split('').where((c) => c != letter).toList();
    var ch = target ? letter : other[rnd.nextInt(other.length)];
    if (age == AgeGroup.big && rnd.nextBool()) ch = ch.toUpperCase();
    final speed = age.pick(0.06, 0.075, 0.09) + rnd.nextDouble() * 0.04;
    return Bubble(_ids++, ch, 0.04 + rnd.nextDouble() * 0.86, speed, offset, 0.7 + rnd.nextDouble() * 0.45, now);
  }

  void tap(Bubble b) {
    if (popped.contains(b.id)) return;
    if (b.char.toLowerCase() == letter) {
      popped.add(b.id);
      AudioService.to.play(Sfx.pop);
      found.value++;
      sparkle.value++;
      later(this, 450, () {
        final i = bubbles.indexWhere((e) => e.id == b.id);
        if (i >= 0) bubbles[i] = _spawn(rnd.nextDouble() < 0.5);
      });
      if (found.value >= goal) {
        good(say: 'You popped them all!');
        finish();
      }
    } else {
      wobble.value = b.id;
      bad(say: 'That one is ${b.char.toLowerCase()}. Find $letter!');
    }
  }
}

class BubblesView extends GetView<BubblesController> {
  const BubblesView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      trailing: Obx(() => InfoPill(child: Text('${controller.found.value} / ${controller.goal}', style: t.display(17.r)))),
      child: const _BubbleField(),
    );
  }
}

class _BubbleField extends StatefulWidget {
  const _BubbleField();
  @override
  State<_BubbleField> createState() => _BubbleFieldState();
}

class _BubbleFieldState extends State<_BubbleField> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
  final c = Get.find<BubblesController>();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return LayoutBuilder(builder: (context, box) {
      final base = math.min(box.maxWidth, box.maxHeight) * 0.26;
      return AnimatedBuilder(
        animation: _a,
        builder: (_, _) {
          final time = c.now;
          return Obx(() => Stack(children: [
                for (final b in c.bubbles)
                  Builder(builder: (_) {
                    final y = b.y(time);
                    final size = base * b.size;
                    final sway = math.sin(time * 0.8 + b.id) * 10;
                    final popped = c.popped.contains(b.id);
                    return Positioned(
                      left: b.x * (box.maxWidth - size) + sway,
                      top: y * box.maxHeight,
                      child: GestureDetector(
                        onTapDown: (_) => c.tap(b),
                        child: Semantics(
                          button: true,
                          label: 'Bubble ${b.char}',
                          child: AnimatedScale(
                            scale: popped ? 1.8 : 1,
                            duration: const Duration(milliseconds: 300),
                            child: AnimatedOpacity(
                              opacity: popped ? 0 : 1,
                              duration: const Duration(milliseconds: 300),
                              child: _BubbleArt(char: b.char, size: size, glass: t.glass, wobble: c.wobble.value == b.id ? c.shake.value : 0),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ]));
        },
      );
    });
  }
}

class _BubbleArt extends StatelessWidget {
  const _BubbleArt({required this.char, required this.size, required this.glass, required this.wobble});
  final String char;
  final double size;
  final bool glass;
  final int wobble;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return Shake(
      trigger: wobble,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.4, -0.45),
            colors: [Colors.white.withValues(alpha: 0.95), const Color(0xFFC9F7FF).withValues(alpha: 0.35), const Color(0xFFB9A6FF).withValues(alpha: 0.45), const Color(0xFFFF8FB8).withValues(alpha: 0.7)],
            stops: const [0, 0.35, 0.75, 1],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          char,
          style: t.display(size * 0.48, color: Colors.white).copyWith(shadows: const [Shadow(color: Color(0xFF2A1B4D), blurRadius: 0, offset: Offset(1.5, 1.5)), Shadow(color: Color(0xFF2A1B4D), blurRadius: 6)]),
        ),
      ),
    );
  }
}

// =====================================================================
// Build a word – tap the letters in order to spell the picture.
// =====================================================================
class BuildWordController extends GameController {
  late List<PicWord> words;
  final filled = <String>[].obs;
  final tiles = <String>[].obs;
  final used = <int>{}.obs;
  final wrongTile = (-1).obs;

  @override
  int get totalRounds => words.length;
  PicWord get word => words[round.value];

  @override
  String get instruction => 'Spell the word: tap the letters in order';

  @override
  void speakInstruction() => TtsService.to.say('Let\'s spell ${word.word}. ${word.word.split('').map((c) => letterSounds[c]).join(', ')}.');

  @override
  void setup() {
    final set = activity.param<int>('set', 0);
    final pool = age == AgeGroup.big ? hardWords : easyWords;
    final start = (set * 3) % pool.length;
    words = [for (var i = 0; i < age.pick(2, 3, 3); i++) pool[(start + i) % pool.length]];
    _build();
  }

  void _build() {
    filled.clear();
    used.clear();
    final extra = age.pick(0, 1, 2);
    final letters = word.word.split('');
    final other = shuffled('abcdefghijklmnoprstuw'.split('').where((c) => !letters.contains(c))).take(extra);
    tiles.assignAll(shuffled([...letters, ...other]));
  }

  void tap(int i) {
    if (used.contains(i) || filled.length >= word.word.length) return;
    final next = word.word[filled.length];
    if (tiles[i] == next) {
      used.add(i);
      filled.add(tiles[i]);
      AudioService.to.play(Sfx.pop);
      TtsService.to.say(letterSounds[tiles[i]] ?? tiles[i]);
      if (filled.length == word.word.length) {
        good(say: '${word.word.split('').join('-')}. ${word.word}!');
        nextRound(wait: const Duration(milliseconds: 1900), build: _build);
      }
    } else {
      wrongTile.value = i;
      bad(say: 'Hmm, listen: ${letterSounds[next]}');
    }
  }
}

class BuildWordView extends GetView<BuildWordController> {
  const BuildWordView({super.key});

  static const _tileColors = [Color(0xFFFF7A59), Color(0xFFFFC83D), Color(0xFF5FD3A8), Color(0xFF4DA3FF), Color(0xFFFF6FAE), Color(0xFFB07CFF)];

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      child: Obx(() {
        controller.round.value;
        final w = controller.word;
        final done = controller.filled.length == w.word.length;
        return Row(
          children: [
            Expanded(
              flex: 4,
              child: Center(
                child: Container(
                  width: 210.r,
                  height: 210.r,
                  decoration: BoxDecoration(color: t.glass ? Colors.white.withValues(alpha: 0.12) : Colors.white, borderRadius: BorderRadius.circular(30.r)),
                  alignment: Alignment.center,
                  child: Emo(w.pic, size: 120.r).animate(key: ValueKey(w.word)).scaleXY(begin: 0.3, end: 1, curve: Curves.elasticOut, duration: 900.ms),
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < w.word.length; i++)
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 6.r),
                        width: 78.r,
                        height: 90.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i < controller.filled.length ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: i < controller.filled.length ? (done ? const Color(0xFF5FD3A8) : Colors.white) : (t.glass ? Colors.white38 : const Color(0xFFA79CF0)), width: 4.r),
                        ),
                        child: i < controller.filled.length
                            ? Text(controller.filled[i], style: t.display(52.r, color: t.ink)).animate().scaleXY(begin: 0.3, end: 1, curve: Curves.elasticOut, duration: 600.ms)
                            : null,
                      ),
                  ]),
                  Shake(
                    trigger: controller.shake.value,
                    child: Wrap(alignment: WrapAlignment.center, spacing: 12.r, runSpacing: 10.r, children: [
                      for (var i = 0; i < controller.tiles.length; i++)
                        Bouncy(
                          onTap: () => controller.tap(i),
                          sound: null,
                          semanticLabel: 'Letter ${controller.tiles[i]}',
                          child: AnimatedOpacity(
                            duration: 200.ms,
                            opacity: controller.used.contains(i) ? 0.2 : 1,
                            child: Container(
                              width: 70.r,
                              height: 74.r,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _tileColors[i % _tileColors.length],
                                borderRadius: BorderRadius.circular(18.r),
                                boxShadow: [BoxShadow(color: _tileColors[i % _tileColors.length].darken(0.25), offset: Offset(0, 5.r))],
                              ),
                              child: Text(controller.tiles[i], style: t.display(42.r, color: const Color(0xFF1B2250))),
                            ),
                          ),
                        ).animate(key: ValueKey('${controller.round.value}-$i')).fadeIn(delay: (70 * i).ms).moveY(begin: 20, end: 0, curve: Curves.easeOutBack),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
