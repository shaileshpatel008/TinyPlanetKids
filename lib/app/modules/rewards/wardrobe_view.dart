import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/child_face.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/library.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';

/// Spend stars on hats for your avatar / buddy.
class WardrobeView extends StatelessWidget {
  const WardrobeView({super.key});

  Future<void> _tap(String id, String name, int cost) async {
    final p = ProfileService.to.me;
    if (p.hat == id) {
      await ProfileService.to.equipHat(null);
      return;
    }
    final owned = p.hats.contains(id);
    final ok = await ProfileService.to.buyHat(id, cost);
    if (ok) {
      AudioService.to.play(owned ? Sfx.pop : Sfx.magic);
      if (!owned) TtsService.to.say('Ta-da! A new $name!');
    } else {
      AudioService.to.play(Sfx.wrong, volume: 0.5);
      TtsService.to.say('You need ${cost - p.stars} more stars. Play a game to earn them!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidBackground(
        child: SafeArea(
          child: Obx(() {
            final t = ThemeService.to.t;
            final p = ProfileService.to.current.value!;
            return Row(
              children: [
                SizedBox(
                  width: 320.r,
                  child: Stack(children: [
                    Positioned(left: 12.r, top: 8.r, child: RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: Get.back)),
                    Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        AnimatedSwitcher(
                          duration: 400.ms,
                          transitionBuilder: (w, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: w),
                          child: KeyedSubtree(key: ValueKey(p.hat), child: childFace(p, t, 190.r)),
                        ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(end: -8.r, duration: 1500.ms, curve: Curves.easeInOut),
                        SizedBox(height: 10.r),
                        Container(width: 170.r, height: 18.r, decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(99))),
                        SizedBox(height: 6.r),
                        kidTitle(p.name, size: 24),
                      ]),
                    ),
                  ]),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(0, 14.r, 16.r, 14.r),
                    child: Panel(
                      padding: EdgeInsets.all(16.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text('Dress up!', style: t.display(26.r, color: t.onPanel)),
                            const Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 6.r),
                              decoration: BoxDecoration(color: t.accent.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(99)),
                              child: Row(children: [StarIcon(size: 20.r), SizedBox(width: 6.r), Text('${p.stars}', style: t.display(18.r, color: t.onPanel))]),
                            ),
                          ]),
                          SizedBox(height: 4.r),
                          Text('Tap to wear. Tap again to take it off.', style: t.body(13.r, color: t.onPanel.withValues(alpha: 0.7))),
                          SizedBox(height: 12.r),
                          Expanded(
                            child: GridView.count(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10.r,
                              crossAxisSpacing: 10.r,
                              childAspectRatio: 1.25,
                              children: [
                                for (final (i, h) in hats.indexed)
                                  Bouncy(
                                    onTap: () => _tap(h.$1, h.$3, h.$4),
                                    sound: null,
                                    semanticLabel: '${h.$3}${p.hats.contains(h.$1) ? '' : ', ${h.$4} stars'}',
                                    child: AnimatedContainer(
                                      duration: 200.ms,
                                      decoration: BoxDecoration(
                                        color: t.glass ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFF4F5FB),
                                        borderRadius: BorderRadius.circular(18.r),
                                        border: Border.all(color: p.hat == h.$1 ? t.accent : Colors.transparent, width: 4.r),
                                      ),
                                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                        Opacity(opacity: p.hats.contains(h.$1) || p.stars >= h.$4 ? 1 : 0.55, child: Emo(h.$2, size: 40.r)),
                                        SizedBox(height: 4.r),
                                        p.hats.contains(h.$1)
                                            ? Text(p.hat == h.$1 ? 'Wearing' : 'Yours', style: t.body(12.r, color: t.onPanel, weight: FontWeight.w800))
                                            : Row(mainAxisSize: MainAxisSize.min, children: [StarIcon(size: 14.r), SizedBox(width: 3.r), Text('${h.$4}', style: t.body(13.r, color: t.onPanel, weight: FontWeight.w800))]),
                                      ]),
                                    ),
                                  ).animate().fadeIn(delay: (50 * i).ms).scaleXY(begin: 0.8, end: 1, curve: Curves.easeOutBack),
                              ],
                            ),
                          ),
                        ],
                      ),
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
