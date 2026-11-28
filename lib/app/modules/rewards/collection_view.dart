import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/library.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';

/// A sticker (Tiny Planet) or a holographic Dream Card (Dream Worlds).
class CollectibleTile extends StatelessWidget {
  const CollectibleTile({super.key, required this.emoji, required this.size, required this.owned, this.tilt = 0});
  final String emoji;
  final double size;
  final bool owned;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    if (!owned) {
      return Container(
        width: size,
        height: t.glass ? size * 1.3 : size,
        decoration: BoxDecoration(
          shape: t.glass ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: t.glass ? BorderRadius.circular(size * 0.16) : null,
          border: Border.all(color: t.glass ? Colors.white24 : const Color(0xFFD9C68F), width: 2.5),
          color: t.glass ? Colors.white.withValues(alpha: 0.05) : null,
        ),
        alignment: Alignment.center,
        child: Text('?', style: t.display(size * 0.4, color: t.glass ? Colors.white38 : const Color(0xFF8C7A45))),
      );
    }
    if (!t.glass) {
      return Transform.rotate(
        angle: tilt,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2.r))]),
          alignment: Alignment.center,
          child: Emo(emoji, size: size * 0.56),
        ),
      );
    }
    // Holographic card: gradient frame + moving rainbow shimmer.
    return Container(
      width: size,
      height: size * 1.3,
      padding: EdgeInsets.all(size * 0.04),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.16),
        gradient: const LinearGradient(colors: [Color(0xFFFFD777), Color(0xFFFF8FB8), Color(0xFF9EF0D6), Color(0xFFB9A6FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: const Color(0xFFB9A6FF).withValues(alpha: 0.5), blurRadius: 14)],
      ),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFF3A2A6E), borderRadius: BorderRadius.circular(size * 0.13)),
        alignment: Alignment.center,
        child: Emo(emoji, size: size * 0.52),
      ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2600.ms, color: Colors.white54, angle: 0.8),
    );
  }
}

class CollectionView extends StatelessWidget {
  const CollectionView({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => TtsService.to.say('Your ${ThemeService.to.t.collectibleName}! Finish levels to win more.'));
    return Scaffold(
      body: KidBackground(
        child: SafeArea(
          child: Obx(() {
            final t = ThemeService.to.t;
            final p = ProfileService.to.current.value!;
            final cols = R.isTablet ? 10 : 8;
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12.r, 8.r, 12.r, 6.r),
                  child: Row(children: [
                    RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: Get.back),
                    SizedBox(width: 12.r),
                    kidTitle('My ${t.collectibleName}', size: 28),
                    const Spacer(),
                    InfoPill(child: kidText('${p.collectibles.length} of ${collectibles.length} collected', size: 14, color: Colors.white)),
                  ]),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.r, 0, 16.r, 14.r),
                    child: Panel(
                      color: t.glass ? null : const Color(0xFFFFF6E0),
                      padding: EdgeInsets.all(12.r),
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 10.r, crossAxisSpacing: 10.r, childAspectRatio: t.glass ? 0.78 : 1),
                        itemCount: collectibles.length,
                        itemBuilder: (_, i) {
                          final c = collectibles[i];
                          final owned = p.collectibles.contains(c.$1);
                          return LayoutBuilder(
                            builder: (_, box) => Center(
                              child: Bouncy(
                                onTap: owned ? () => TtsService.to.say(c.$3) : null,
                                semanticLabel: owned ? c.$3 : 'Not found yet',
                                child: CollectibleTile(emoji: c.$2, size: (t.glass ? box.maxHeight / 1.3 : box.maxWidth) * 0.92, owned: owned, tilt: (i % 3 - 1) * 0.08),
                              ),
                            ),
                          ).animate().fadeIn(delay: (15 * i).ms).scaleXY(begin: 0.7, end: 1, curve: Curves.easeOutBack);
                        },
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
