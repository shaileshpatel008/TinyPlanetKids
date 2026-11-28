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
// Counting – tap each object to count it, then choose the number.
// =====================================================================
class CountingController extends GameController {
  final target = 3.obs;
  final emoji = '🍎'.obs;
  final spots = <Offset>[].obs;
  final order = <int>[].obs;
  final options = <int>[].obs;
  final optionState = <int>[].obs;

  @override
  int get totalRounds => age.pick(3, 4, 5);

  int get maxN {
    final m = activity.param<int>('max', 5);
    return age.pick(math.min(m, 5), math.min(m, 10), m);
  }

  @override
  String get instruction => order.length < target.value ? 'Tap each one to count!' : 'How many are there?';

  @override
  void speakInstruction() => TtsService.to.say(order.length < target.value ? 'Tap each one to count them!' : 'How many are there?');

  @override
  void setup() => _build();

  void _build() {
    target.value = 1 + rnd.nextInt(maxN) + (maxN > 6 && rnd.nextBool() ? 2 : 0);
    target.value = target.value.clamp(1, maxN);
    emoji.value = countables[rnd.nextInt(countables.length)];
    order.clear();
    spots.assignAll(_scatter(target.value));
    final opts = {target.value};
    while (opts.length < 3) {
      final o = target.value + rnd.nextInt(5) - 2;
      if (o >= 1 && o <= 20) opts.add(o);
    }
    options.assignAll(shuffled(opts));
    optionState.assignAll(List.filled(3, 0));
  }

  List<Offset> _scatter(int n) {
    final out = <Offset>[];
    var tries = 0;
    while (out.length < n && tries < 2000) {
      tries++;
      final p = Offset(0.06 + rnd.nextDouble() * 0.82, 0.08 + rnd.nextDouble() * 0.76);
      if (out.every((q) => (q - p).distance > (n > 10 ? 0.14 : 0.19))) out.add(p);
    }
    while (out.length < n) {
      out.add(Offset(0.1 + 0.8 * rnd.nextDouble(), 0.1 + 0.8 * rnd.nextDouble()));
    }
    return out;
  }

  void tapItem(int i) {
    if (order.contains(i)) return;
    order.add(i);
    AudioService.to.play(Sfx.pop);
    TtsService.to.say(numberWords[order.length]);
    if (order.length == target.value) later(this, 900, speakInstruction);
  }

  void choose(int i) {
    if (optionState.contains(1)) return;
    if (options[i] == target.value) {
      optionState[i] = 1;
      good(say: '${numberWords[target.value]}! That\'s right!');
      nextRound(wait: const Duration(milliseconds: 1500), build: _build);
    } else {
      optionState[i] = -1;
      bad(say: 'Let\'s count again!');
      later(this, 600, () {
        optionState[i] = 0;
        order.clear();
      });
    }
  }
}

class CountingView extends GetView<CountingController> {
  const CountingView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return GameScaffold(
      c: controller,
      child: Row(children: [
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            return Obx(() {
              final size = math.min(76.r, box.maxHeight / (controller.target.value > 10 ? 5 : 3.6));
              return Stack(children: [
                for (var i = 0; i < controller.spots.length; i++)
                  Positioned(
                    left: controller.spots[i].dx * (box.maxWidth - size),
                    top: controller.spots[i].dy * (box.maxHeight - size),
                    child: Bouncy(
                      onTap: () => controller.tapItem(i),
                      sound: null,
                      semanticLabel: 'Count this one',
                      child: SizedBox(
                        width: size,
                        height: size,
                        child: Stack(clipBehavior: Clip.none, children: [
                          Center(child: Emo(controller.emoji.value, size: size * 0.82).animate(onPlay: (c) => c.repeat(reverse: true), delay: (i * 130).ms).rotate(begin: -0.03, end: 0.03, duration: 900.ms)),
                          if (controller.order.contains(i))
                            Positioned(
                              right: -6.r,
                              top: -6.r,
                              child: Container(
                                width: 32.r,
                                height: 32.r,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: t.accent, width: 3.r)),
                                child: Text('${controller.order.indexOf(i) + 1}', style: t.display(17.r, color: t.ink)),
                              ).animate().scaleXY(begin: 0, end: 1, curve: Curves.elasticOut, duration: 500.ms),
                            ),
                        ]),
                      ),
                    ).animate(key: ValueKey('${controller.round.value}-$i')).fadeIn(delay: (60 * i).ms).scaleXY(begin: 0.4, end: 1, curve: Curves.easeOutBack),
                  ),
              ]);
            });
          }),
        ),
        SizedBox(
          width: 230.r,
          child: Panel(
            padding: EdgeInsets.all(12.r),
            color: t.glass ? null : Colors.white,
            child: Obx(() => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('You counted', style: t.body(14.r, color: t.onPanel.withValues(alpha: 0.7))),
                  Text('${controller.order.length}', style: t.display(68.r, color: t.glass ? t.accent : const Color(0xFF4B4FD1))),
                  Text('How many?', style: t.body(14.r, color: t.onPanel.withValues(alpha: 0.7))),
                  SizedBox(height: 8.r),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < controller.options.length; i++)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.r),
                        child: ChoiceCard(
                          onTap: () => controller.choose(i),
                          state: controller.optionState[i],
                          width: 52,
                          height: 56,
                          label: '${controller.options[i]}',
                          color: t.glass ? Colors.white24 : const Color(0xFFEEF0FA),
                          child: Text('${controller.options[i]}', style: t.display(28.r, color: t.onPanel)),
                        ),
                      ),
                  ]),
                ])),
          ),
        ),
      ]),
    );
  }
}

// =====================================================================
// Addition – a + b objects, choose the answer.
// =====================================================================
class AdditionController extends GameController {
  final a = 1.obs, b = 1.obs;
  final emoji = '🧁'.obs;
  final options = <int>[].obs;
  final state = <int>[].obs;
  final solved = false.obs;

  @override
  int get totalRounds => age.pick(3, 4, 5);

  int get maxSum => age.pick(4, math.min(activity.param<int>('max', 5), 7), activity.param<int>('max', 10));

  @override
  String get instruction => 'How many altogether?';

  @override
  void speakInstruction() => TtsService.to.say('${numberWords[a.value]} plus ${numberWords[b.value]}. How many altogether?');

  @override
  void setup() => _build();

  void _build() {
    final sum = 2 + rnd.nextInt(math.max(1, maxSum - 1));
    a.value = 1 + rnd.nextInt(sum - 1);
    b.value = sum - a.value;
    emoji.value = countables[rnd.nextInt(countables.length)];
    solved.value = false;
    final opts = {sum};
    while (opts.length < 3) {
      final o = sum + rnd.nextInt(5) - 2;
      if (o >= 1) opts.add(o);
    }
    options.assignAll(shuffled(opts));
    state.assignAll(List.filled(3, 0));
  }

  void choose(int i) {
    if (solved.value) return;
    if (options[i] == a.value + b.value) {
      state[i] = 1;
      solved.value = true;
      good(say: '${numberWords[a.value]} plus ${numberWords[b.value]} makes ${numberWords[a.value + b.value]}!');
      nextRound(wait: const Duration(milliseconds: 1900), build: _build);
    } else {
      state[i] = -1;
      bad(say: 'Count them all together!');
      later(this, 600, () => state[i] = 0);
    }
  }
}

class AdditionView extends GetView<AdditionController> {
  const AdditionView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    Widget plate(int n, Color c) => Container(
          padding: EdgeInsets.all(12.r),
          constraints: BoxConstraints(minWidth: 110.r, maxWidth: 230.r),
          decoration: BoxDecoration(color: t.glass ? Colors.white.withValues(alpha: 0.14) : Colors.white, borderRadius: BorderRadius.circular(24.r), border: Border.all(color: c.withValues(alpha: 0.6), width: 3)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Wrap(alignment: WrapAlignment.center, spacing: 2.r, runSpacing: 2.r, children: [
              for (var i = 0; i < n; i++)
                Emo(controller.emoji.value, size: 38.r).animate(onPlay: (cc) => cc.repeat(reverse: true), delay: (i * 120).ms).moveY(end: -5, duration: 800.ms),
            ]),
            Text('$n', style: t.display(32.r, color: t.glass ? Colors.white : t.ink)),
          ]),
        );
    return GameScaffold(
      c: controller,
      child: Obx(() {
        controller.round.value;
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              plate(controller.a.value, const Color(0xFFFF8FB1)),
              Padding(padding: EdgeInsets.symmetric(horizontal: 14.r), child: Text('+', style: t.display(54.r, color: t.worldColor('numbers')))),
              plate(controller.b.value, const Color(0xFF8E7CFF)),
              Padding(padding: EdgeInsets.symmetric(horizontal: 14.r), child: Text('=', style: t.display(54.r, color: t.worldColor('numbers')))),
              Container(
                width: 96.r,
                height: 104.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: controller.solved.value ? const Color(0xFFC9F2E1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: controller.solved.value ? const Color(0xFF2E9E74) : (t.glass ? Colors.white54 : const Color(0xFFF2A98C)), width: 4.r),
                ),
                child: Text(controller.solved.value ? '${controller.a.value + controller.b.value}' : '?', style: t.display(58.r, color: controller.solved.value ? const Color(0xFF1B2250) : (t.glass ? Colors.white : t.ink))),
              ),
            ]),
            Shake(
              trigger: controller.shake.value,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < controller.options.length; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.r),
                    child: ChoiceCard(
                      onTap: () => controller.choose(i),
                      state: controller.state[i],
                      width: 84,
                      height: 76,
                      label: '${controller.options[i]}',
                      color: [const Color(0xFFFFC83D), const Color(0xFF5FD3A8), const Color(0xFF4DA3FF)][i],
                      child: Text('${controller.options[i]}', style: t.display(40.r, color: const Color(0xFF1B2250))),
                    ),
                  ),
              ]),
            ),
          ],
        );
      }),
    );
  }
}
