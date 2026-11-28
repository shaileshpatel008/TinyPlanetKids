import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/kid_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/services/access.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/purchase_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';

/// Pick the look of the whole app. Locked themes never ask the child to
/// buy – they say "Ask a grown-up" and go through the parental gate.
class ThemesView extends StatelessWidget {
  const ThemesView({super.key});

  Future<void> _pick(KidTheme th) async {
    final ts = ThemeService.to;
    if (th.comingSoon) {
      TtsService.to.say('${th.name} is coming soon!');
      return;
    }
    if (!ts.canUse(th)) {
      TtsService.to.say('${th.name} is for members. Ask a grown-up!');
      await Access.openPaywall(reason: '${th.name} is included in the membership. To see options, please answer:');
      if (!ts.canUse(th)) return;
    }
    AudioService.to.play(Sfx.magic);
    await ts.select(th);
    TtsService.to.say('Welcome to ${th.name}!');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidBackground(
        child: SafeArea(
          child: Obx(() {
            final cur = ThemeService.to.t;
            PurchaseService.to.isPremium.value;
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12.r, 8.r, 12.r, 6.r),
                  child: Row(children: [
                    RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: Get.back),
                    SizedBox(width: 12.r),
                    kidTitle('World looks', size: 28),
                    SizedBox(width: 12.r),
                    Flexible(child: kidText('Your games and stars stay the same in every look.', size: 13)),
                  ]),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(18.r, 8.r, 18.r, 18.r),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: KidThemes.all.length,
                    separatorBuilder: (_, _) => SizedBox(width: 16.r),
                    itemBuilder: (_, i) {
                      final th = KidThemes.all[i];
                      final selected = th.id == cur.id;
                      final usable = ThemeService.to.canUse(th);
                      final badge = th.comingSoon
                          ? 'COMING SOON'
                          : selected
                              ? 'IN USE'
                              : !th.premium
                                  ? 'FREE'
                                  : usable
                                      ? 'UNLOCKED'
                                      : 'MEMBERS · ${AppConfig.trialDays}-DAY TRIAL';
                      return Bouncy(
                        onTap: () => _pick(th),
                        semanticLabel: '${th.name}, $badge',
                        child: AnimatedContainer(
                          duration: 250.ms,
                          width: 250.r,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26.r),
                            border: Border.all(color: selected ? cur.accent : Colors.white24, width: selected ? 5.r : 2),
                            boxShadow: selected ? [BoxShadow(color: cur.accent.withValues(alpha: 0.5), blurRadius: 26.r)] : null,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: KidBackground(
                            theme: th,
                            child: Stack(children: [
                              if (!th.comingSoon) ...[
                                Positioned(left: 16.r, top: 18.r, child: SvgPicture.asset(th.worldArt('abc'), width: 62.r)),
                                Positioned(right: 18.r, top: 30.r, child: SvgPicture.asset(th.worldArt('shapes'), width: 46.r)),
                                Positioned(right: 8.r, bottom: 70.r, child: Character(th.mascot('happy'), size: 110.r)),
                              ] else
                                Positioned.fill(child: Center(child: Opacity(opacity: 0.85, child: Emo(th.previewEmoji, size: 90.r)))),
                              Positioned(
                                left: 16.r,
                                right: 16.r,
                                bottom: 14.r,
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(th.name, style: th.display(24.r)),
                                  Text(th.tagline, maxLines: 2, style: th.body(12.r, color: th.onBgMuted)),
                                  SizedBox(height: 6.r),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 3.r),
                                    decoration: BoxDecoration(color: th.comingSoon ? Colors.white24 : (selected ? const Color(0xFF5FD3A8) : th.accent), borderRadius: BorderRadius.circular(99)),
                                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                                      if (!usable && !th.comingSoon) ...[Icon(Icons.lock_rounded, size: 12.r, color: th.ink), SizedBox(width: 4.r)],
                                      Text(badge, style: th.body(10.r, color: th.comingSoon ? Colors.white : th.ink, weight: FontWeight.w800)),
                                    ]),
                                  ),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                      ).animate().fadeIn(delay: (90 * i).ms).moveX(begin: 40, end: 0, curve: Curves.easeOutCubic);
                    },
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
