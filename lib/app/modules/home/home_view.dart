import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/child_face.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/worlds.dart';
import '../../data/services/access.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/screen_time_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import '../../routes/app_routes.dart';

class HomeController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    ScreenTimeService.to.enterKidArea();
  }

  @override
  void onReady() {
    super.onReady();
    AudioService.to.resumeMusic();
    final p = ProfileService.to.current.value;
    TtsService.to.say(p == null ? 'Tap a world to fly!' : 'Hi ${p.name}! Tap a world to fly!');
  }

  void openWorld(String id) {
    AudioService.to.play(Sfx.whoosh);
    Get.toNamed(Routes.world, arguments: id);
  }
}

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const _pos = [
    Offset(0.17, 0.27), Offset(0.28, 0.73), Offset(0.39, 0.27), Offset(0.50, 0.73),
    Offset(0.61, 0.27), Offset(0.72, 0.73), Offset(0.83, 0.27), Offset(0.92, 0.73),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidBackground(
        child: SafeArea(
          child: Obx(() {
            final t = ThemeService.to.t;
            final p = ProfileService.to.current.value;
            if (p == null) return const SizedBox.shrink();
            final todayDone = p.todayActivities;
            return Column(
              children: [
                // ---------- HUD ----------
                Padding(
                  padding: EdgeInsets.fromLTRB(12.r, 8.r, 12.r, 0),
                  child: Row(
                    children: [
                      Bouncy(
                        semanticLabel: 'Switch player, ${p.name}',
                        onTap: () => Get.toNamed(Routes.whoPlaying),
                        child: InfoPill(
                          child: Row(children: [
                            childFace(p, t, 34.r),
                            SizedBox(width: 8.r),
                            ConstrainedBox(constraints: BoxConstraints(maxWidth: 110.r), child: kidTitle(p.name, size: 17, maxLines: 1)),
                          ]),
                        ),
                      ),
                      SizedBox(width: 8.r),
                      InfoPill(label: '${p.stars} stars', child: Row(children: [StarIcon(size: 20.r), SizedBox(width: 6.r), kidTitle('${p.stars}', size: 17)])),
                      SizedBox(width: 8.r),
                      InfoPill(
                        label: '${p.streak} day streak',
                        child: Row(children: [Icon(Icons.local_fire_department_rounded, color: const Color(0xFFFF7A59), size: 22.r), SizedBox(width: 4.r), kidTitle('${p.streak}', size: 17)]),
                      ),
                      const Spacer(),
                      if (R.size.width > 700)
                        InfoPill(
                          label: 'Daily quest, $todayDone of 3',
                          child: Row(children: [
                            kidText('Daily quest', size: 13, color: Colors.white),
                            SizedBox(width: 8.r),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: SizedBox(width: 64.r, height: 10.r, child: LinearProgressIndicator(value: math.min(1, todayDone / 3), backgroundColor: Colors.white24, color: t.accent)),
                            ),
                            SizedBox(width: 8.r),
                            kidText('${math.min(3, todayDone)}/3', size: 13, color: Colors.white),
                          ]),
                        ),
                      const Spacer(),
                      RoundButton(icon: Icons.style_rounded, label: 'My ${t.collectibleName}', color: const Color(0xFFFF8FB8), onTap: () => Get.toNamed(Routes.collection)),
                      SizedBox(width: 8.r),
                      RoundButton(icon: Icons.checkroom_rounded, label: 'Dress up', color: t.accent, onTap: () => Get.toNamed(Routes.wardrobe)),
                      SizedBox(width: 8.r),
                      RoundButton(icon: Icons.palette_rounded, label: 'Change world look', color: const Color(0xFF9EF0D6), onTap: () => Get.toNamed(Routes.themes)),
                      SizedBox(width: 8.r),
                      const RoundButton(icon: Icons.lock_rounded, label: 'Parents area', onTap: Access.openParentZone),
                    ],
                  ),
                ),
                // ---------- Map ----------
                Expanded(
                  child: LayoutBuilder(builder: (context, c) {
                    final size = math.min(118.r, c.maxHeight * 0.38);
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CustomPaint(size: Size(c.maxWidth, c.maxHeight), painter: _TrailPainter(_pos, t.accent)),
                        for (final (i, id) in worldIds.indexed)
                          Positioned(
                            left: _pos[i].dx * c.maxWidth - size * 0.62,
                            top: _pos[i].dy * c.maxHeight - size * 0.62,
                            width: size * 1.24,
                            child: _WorldBadge(id: id, size: size, index: i, onTap: () => controller.openWorld(id)),
                          ),
                        Positioned(
                          left: 6.r,
                          bottom: 4.r,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SpeechBubble(todayDone >= 3 ? 'Quest done! Super star!' : 'Tap a world!', maxWidth: 150),
                              Character(t.mascot(todayDone >= 3 ? 'cheer' : 'happy'), size: math.min(86.r, c.maxHeight * 0.3), idle: Idle.bounce, semanticLabel: t.mascotName),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _WorldBadge extends StatelessWidget {
  const _WorldBadge({required this.id, required this.size, required this.index, required this.onTap});
  final String id;
  final double size;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final p = ProfileService.to.me;
    final w = worldById(id);
    final done = w.activities.where((a) => p.isDone(a.id)).length;
    return Bouncy(
      onTap: onTap,
      sound: null,
      semanticLabel: '${t.worldName(id)}, $done of ${w.activities.length} done',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(t.worldArt(id), width: size, height: size)
              .animate(onPlay: (c) => c.repeat(reverse: true), delay: (index * 230).ms)
              .moveY(begin: 0, end: -7.r, duration: 2000.ms, curve: Curves.easeInOut),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 3.r),
            decoration: BoxDecoration(
              color: t.glass ? Colors.white.withValues(alpha: 0.18) : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: t.glass ? Border.all(color: Colors.white38) : null,
            ),
            child: Column(children: [
              Text(t.worldName(id), maxLines: 1, overflow: TextOverflow.ellipsis, style: t.display(12.5.r, color: t.glass ? Colors.white : t.ink, weight: FontWeight.w600)),
              Row(mainAxisSize: MainAxisSize.min, children: [
                StarIcon(size: 10.r),
                SizedBox(width: 3.r),
                Text('$done/${w.activities.length}', style: t.body(10.r, color: t.glass ? Colors.white70 : const Color(0xFF4A5078), weight: FontWeight.w800)),
              ]),
            ]),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (60 * index).ms).scaleXY(begin: 0.6, end: 1, curve: Curves.easeOutBack, duration: 500.ms);
  }
}

class _TrailPainter extends CustomPainter {
  _TrailPainter(this.pts, this.color);
  final List<Offset> pts;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final pts2 = pts.map((p) => Offset(p.dx * s.width, p.dy * s.height)).toList();
    for (var i = 0; i < pts2.length - 1; i++) {
      final a = pts2[i], b = pts2[i + 1];
      final d = (b - a).distance;
      final n = (d / 14).floor();
      for (var k = 1; k < n; k += 1) {
        final pt = Offset.lerp(a, b, k / n)!;
        canvas.drawCircle(pt, 1.6, paint..style = PaintingStyle.fill);
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter o) => o.color != color;
}
