import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/theme/kid_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/models/activity.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/screen_time_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import '../../routes/app_routes.dart';

/// Shared logic for every game: instructions, rounds, feedback and scoring.
/// Children are never punished: mistakes only lower the star count, and
/// every finished activity earns at least one star.
abstract class GameController extends GetxController {
  late final Activity activity = Get.arguments as Activity;

  final rnd = math.Random();
  final round = 0.obs;
  final mistakes = 0.obs;
  final sparkle = 0.obs;
  final shake = 0.obs;
  bool _finished = false;

  AgeGroup get age => ProfileService.to.current.value?.age ?? AgeGroup.little;
  KidTheme get theme => ThemeService.to.t;

  int get totalRounds;

  /// Spoken and shown at the top of the screen.
  String get instruction;

  /// Music-heavy games pause the background track.
  bool get pausesMusic => false;

  void setup();

  @override
  void onInit() {
    super.onInit();
    ScreenTimeService.to.enterKidArea();
    if (pausesMusic) AudioService.to.pauseMusic();
    setup();
  }

  @override
  void onReady() {
    super.onReady();
    Future.delayed(const Duration(milliseconds: 350), speakInstruction);
  }

  void speakInstruction() => TtsService.to.say(instruction);

  void good({String? say, bool sound = true}) {
    sparkle.value++;
    if (sound) AudioService.to.play(Sfx.correct);
    HapticFeedback.lightImpact();
    if (say != null) {
      TtsService.to.say(say);
    }
  }

  void bad({String? say}) {
    mistakes.value++;
    shake.value++;
    AudioService.to.play(Sfx.wrong, volume: 0.55);
    HapticFeedback.mediumImpact();
    say == null ? TtsService.to.tryAgain() : TtsService.to.say(say);
  }

  int get stars => mistakes.value <= 1 ? 3 : (mistakes.value <= 3 ? 2 : 1);

  Future<void> finish({Duration delay = const Duration(milliseconds: 900)}) async {
    if (_finished) return;
    _finished = true;
    final result = await ProfileService.to.recordActivity(activity, stars);
    await Future<void>.delayed(delay);
    Get.offNamed(Routes.celebration, arguments: {'activity': activity, 'result': result});
  }

  /// Advance to the next round, or finish after the last one.
  Future<void> nextRound({Duration wait = const Duration(milliseconds: 1100), VoidCallback? build}) async {
    await Future<void>.delayed(wait);
    if (isClosed) return;
    if (round.value + 1 >= totalRounds) {
      await finish(delay: Duration.zero);
    } else {
      round.value++;
      build?.call();
      speakInstruction();
    }
  }

  List<T> shuffled<T>(Iterable<T> items) => items.toList()..shuffle(rnd);

  @override
  void onClose() {
    TtsService.to.stop();
    if (pausesMusic) AudioService.to.resumeMusic();
    super.onClose();
  }
}

/// Standard game frame: back, replay instruction, progress, playfield.
class GameScaffold extends StatelessWidget {
  const GameScaffold({super.key, required this.c, required this.child, this.trailing, this.showProgress = true, this.playfieldColor, this.padPlayfield = true});
  final GameController c;
  final Widget child;
  final Widget? trailing;
  final bool showProgress;

  /// Light playfield (Tiny Planet) – Dream Worlds uses glass.
  final Color? playfieldColor;
  final bool padPlayfield;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final tint = t.worldColor(c.activity.worldId);
    return Scaffold(
      body: KidBackground(
        tint: tint,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(12.r, 8.r, 12.r, 6.r),
                    child: Row(
                      children: [
                        RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: Get.back),
                        SizedBox(width: 10.r),
                        RoundButton(icon: Icons.volume_up_rounded, label: 'Hear instructions again', color: t.accent, onTap: c.speakInstruction),
                        SizedBox(width: 12.r),
                        Expanded(child: Obx(() {
                          c.round.value;
                          return Text(c.instruction, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.display(19.r, weight: FontWeight.w600));
                        })),
                        if (trailing != null) ...[trailing!, SizedBox(width: 10.r)],
                        if (showProgress && c.totalRounds > 1)
                          Obx(() => Row(
                                children: [
                                  for (var i = 0; i < c.totalRounds; i++)
                                    AnimatedContainer(
                                      duration: 300.ms,
                                      margin: EdgeInsets.only(left: 5.r),
                                      width: i == c.round.value ? 22.r : 14.r,
                                      height: 14.r,
                                      decoration: BoxDecoration(
                                        color: i < c.round.value ? const Color(0xFF5FD3A8) : (i == c.round.value ? t.accent : Colors.white24),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                ],
                              )),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: padPlayfield ? EdgeInsets.fromLTRB(12.r, 0, 12.r, 12.r) : EdgeInsets.zero,
                      child: padPlayfield
                          ? Panel(
                              padding: EdgeInsets.all(10.r),
                              color: t.glass ? null : (playfieldColor ?? Color.lerp(tint, Colors.white, 0.82)),
                              child: SizedBox.expand(child: child),
                            )
                          : child,
                    ),
                  ),
                ],
              ),
              // Celebration sparkle over the whole screen on each correct answer.
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(child: Obx(() => SparkleBurst(trigger: c.sparkle.value, size: 260.r))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A big tappable choice card used by several games.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({super.key, required this.onTap, required this.child, this.state = 0, this.width = 150, this.height = 160, this.label, this.color});
  final VoidCallback onTap;
  final Widget child;

  /// 0 = idle, 1 = correct, -1 = wrong.
  final int state;
  final double width;
  final double height;
  final String? label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final ring = state == 1 ? const Color(0xFF2E9E74) : (state == -1 ? const Color(0xFFE0553A) : Colors.transparent);
    Widget card = AnimatedContainer(
      duration: 200.ms,
      width: width.r,
      height: height.r,
      decoration: BoxDecoration(
        color: color ?? (t.glass ? Colors.white.withValues(alpha: 0.16) : Colors.white),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ring == Colors.transparent && t.glass ? Colors.white30 : ring, width: 5.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), offset: Offset(0, 6.r))],
      ),
      alignment: Alignment.center,
      child: child,
    );
    if (state == -1) card = card.animate(key: UniqueKey()).shakeX(hz: 5, amount: 6, duration: 400.ms);
    if (state == 1) card = card.animate(key: const ValueKey('ok')).scaleXY(begin: 1, end: 1.08, duration: 200.ms).then().scaleXY(begin: 1.08, end: 1, duration: 200.ms);
    return Bouncy(onTap: onTap, sound: null, semanticLabel: label, child: card);
  }
}

/// Floating mascot helper shown in the corner of some games.
class Helper extends StatelessWidget {
  const Helper({super.key, required this.text, this.mood = 'happy', this.size = 92});
  final String text;
  final String mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Character(t.mascot(mood), size: size.r, idle: Idle.bounce),
        Padding(padding: EdgeInsets.only(bottom: (size * 0.55).r), child: SpeechBubble(text, maxWidth: 190, fontSize: 14)),
      ],
    );
  }
}

/// Utility: run [f] after [ms] unless the controller closed.
void later(GetxController c, int ms, VoidCallback f) {
  Timer(Duration(milliseconds: ms), () {
    if (!c.isClosed) f();
  });
}
