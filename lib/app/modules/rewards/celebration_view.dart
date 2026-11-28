import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/library.dart';
import '../../data/content/worlds.dart';
import '../../data/models/activity.dart';
import '../../data/services/access.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import '../../routes/app_routes.dart';
import 'collection_view.dart';

class CelebrationController extends GetxController {
  late final Activity activity = (Get.arguments as Map)['activity'] as Activity;
  late final RewardResult result = (Get.arguments as Map)['result'] as RewardResult;
  final confetti = ConfettiController(duration: const Duration(seconds: 3));

  Activity? get next {
    final w = worldById(activity.worldId);
    final i = activity.index + 1;
    return i < w.activities.length ? w.activities[i] : null;
  }

  @override
  void onReady() {
    super.onReady();
    confetti.play();
    AudioService.to.play(Sfx.success);
    for (var i = 0; i < result.stars; i++) {
      Future.delayed(Duration(milliseconds: 500 + 300 * i), () => AudioService.to.play(Sfx.star, volume: 0.7));
    }
    final name = ProfileService.to.me.name;
    TtsService.to.say(result.stars == 3 ? 'Amazing, $name! Three stars!' : 'Well done, $name!');
  }

  void playNext() {
    final n = next;
    if (n == null) {
      Get.back();
      return;
    }
    if (!Access.canPlay(n)) {
      Get.back();
      Access.openPaywall(reason: 'The next level is part of the membership. To see options, please answer:');
      return;
    }
    Get.offNamed(Routes.game(n.type), arguments: n);
  }

  void replay() => Get.offNamed(Routes.game(activity.type), arguments: activity);

  @override
  void onClose() {
    confetti.dispose();
    super.onClose();
  }
}

class CelebrationView extends GetView<CelebrationController> {
  const CelebrationView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final r = controller.result;
    final col = r.collectibleId == null ? null : collectibles.firstWhere((c) => c.$1 == r.collectibleId);
    final name = ProfileService.to.me.name;
    return Scaffold(
      body: KidBackground(
        child: Stack(
          children: [
            // Spinning light rays
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: CustomPaint(size: Size.square(900.r), painter: _RaysPainter(t.accent))
                      .animate(onPlay: (c) => c.repeat())
                      .rotate(duration: const Duration(seconds: 20)),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: controller.confetti,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.06,
                numberOfParticles: 18,
                gravity: 0.2,
                colors: const [Color(0xFFFFD777), Color(0xFFFF8FB8), Color(0xFF5FE0C8), Color(0xFFB9A6FF), Colors.white],
              ),
            ),
            SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Character(t.mascot('cheer'), size: 200.r, idle: Idle.bounce, semanticLabel: '${t.mascotName} cheering')
                      .animate()
                      .scaleXY(begin: 0.2, end: 1, curve: Curves.elasticOut, duration: 900.ms),
                  SizedBox(width: 26.r),
                  SizedBox(
                    width: 400.r,
                    child: Panel(
                      padding: EdgeInsets.fromLTRB(22.r, 16.r, 22.r, 18.r),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < 3; i++)
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 4.r),
                                  child: StarIcon(size: (i == 1 ? 66 : 52).r, filled: i < r.stars)
                                      .animate(delay: (500 + 300 * i).ms)
                                      .scaleXY(begin: 0, end: 1, curve: Curves.elasticOut, duration: 800.ms)
                                      .rotate(begin: -0.2, end: 0),
                                ),
                            ],
                          ),
                          SizedBox(height: 8.r),
                          Text(r.stars == 3 ? 'Amazing, $name!' : 'Well done, $name!', textAlign: TextAlign.center, style: t.display(32.r, color: t.onPanel)),
                          SizedBox(height: 4.r),
                          Text('+${r.starsEarned} ${r.starsEarned == 1 ? 'star' : 'stars'} for your collection', style: t.body(14.r, color: t.onPanel.withValues(alpha: 0.75))),
                          if (col != null) ...[
                            SizedBox(height: 12.r),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 8.r),
                              decoration: BoxDecoration(color: t.accent.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(18.r)),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                CollectibleTile(emoji: col.$2, size: 52.r, owned: true),
                                SizedBox(width: 10.r),
                                Flexible(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('New ${t.collectibleName == 'Stickers' ? 'sticker' : 'Dream Card'}!', style: t.display(17.r, color: t.onPanel, weight: FontWeight.w600)),
                                    Text(col.$3, style: t.body(13.r, color: t.onPanel.withValues(alpha: 0.75))),
                                  ]),
                                ),
                              ]),
                            ).animate(delay: 1400.ms).fadeIn().scaleXY(begin: 0.6, end: 1, curve: Curves.easeOutBack).then().shimmer(duration: 1200.ms),
                          ],
                          SizedBox(height: 16.r),
                          Row(
                            children: [
                              RoundButton(icon: Icons.replay_rounded, label: 'Play again', onTap: controller.replay, color: t.glass ? Colors.white24 : const Color(0xFFEEF0FA), iconColor: t.onPanel),
                              SizedBox(width: 10.r),
                              RoundButton(icon: Icons.map_rounded, label: 'Back to the world', onTap: Get.back, color: t.glass ? Colors.white24 : const Color(0xFFEEF0FA), iconColor: t.onPanel),
                              SizedBox(width: 10.r),
                              Expanded(child: KidButton(label: controller.next == null ? 'Done' : 'Next', icon: Icons.play_arrow_rounded, onTap: controller.playNext, expand: true, pulse: true)),
                            ],
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms).moveY(begin: 30, end: 0, curve: Curves.easeOutBack),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final paint = Paint()
      ..shader = RadialGradient(colors: [color.withValues(alpha: 0.4), color.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: c, radius: s.width / 2));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a - 0.07) * s.width / 2, c.dy + math.sin(a - 0.07) * s.width / 2)
        ..lineTo(c.dx + math.cos(a + 0.07) * s.width / 2, c.dy + math.sin(a + 0.07) * s.width / 2)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter o) => o.color != color;
}
