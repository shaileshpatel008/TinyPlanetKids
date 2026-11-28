import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/kid_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/purchase_service.dart';
import 'onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Obx(() {
        final t = controller.step.value >= 2 ? controller.chosenTheme : KidThemes.tinyPlanet;
        return KidBackground(
          theme: t,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a), child: c)),
                    child: KeyedSubtree(key: ValueKey(controller.step.value), child: _step(controller.step.value, t)),
                  ),
                ),
                if (controller.step.value > (controller.addingChild ? 0 : 0) && !(controller.step.value == 0))
                  Positioned(left: 14.r, top: 10.r, child: RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: controller.back)),
                if (controller.step.value > 0)
                  Positioned(
                    top: 26.r,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 1; i <= 3; i++)
                          AnimatedContainer(
                            duration: 300.ms,
                            margin: EdgeInsets.symmetric(horizontal: 3.r),
                            width: i == controller.step.value ? 44.r : 30.r,
                            height: 8.r,
                            decoration: BoxDecoration(color: i <= controller.step.value ? t.accent : Colors.white24, borderRadius: BorderRadius.circular(4)),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _step(int s, KidTheme t) => switch (s) {
        0 => _Welcome(c: controller),
        1 => _Age(c: controller),
        2 => _Look(c: controller),
        _ => _Buddy(c: controller, t: t),
      };
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.c});
  final OnboardingController c;

  @override
  Widget build(BuildContext context) {
    const t = KidThemes.tinyPlanet;
    Widget point(IconData i, Color bg, String s) => Padding(
          padding: EdgeInsets.only(bottom: 10.r),
          child: Row(children: [
            Container(width: 38.r, height: 38.r, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12.r)), child: Icon(i, size: 22.r, color: t.ink)),
            SizedBox(width: 12.r),
            Expanded(child: Text(s, style: t.body(15.r, color: t.ink, weight: FontWeight.w800))),
          ]),
        );
    return Row(
      children: [
        Expanded(
          flex: 9,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(left: 30.r, bottom: 60.r, child: Character('assets/svg/avatar_bunny.svg', size: 88.r, delay: 300.ms)),
              Positioned(right: 20.r, bottom: 70.r, child: Character('assets/svg/avatar_bear.svg', size: 84.r, delay: 700.ms)),
              Character(t.mascot('happy'), size: 170.r, idle: Idle.bounce, semanticLabel: 'Pip'),
            ],
          ),
        ),
        Expanded(
          flex: 11,
          child: Padding(
            padding: EdgeInsets.fromLTRB(0, 24.r, 28.r, 24.r),
            child: Center(
              child: SingleChildScrollView(
                child: Panel(
                  theme: t,
                  padding: EdgeInsets.all(24.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome to Tiny Planet!', style: t.display(30.r, color: t.ink)),
                      SizedBox(height: 6.r),
                      Text('Playful learning that grows with your child, from first ABCs to early math.', style: t.body(15.r, color: const Color(0xFF4A5078))),
                      SizedBox(height: 14.r),
                      point(Icons.auto_awesome_rounded, const Color(0xFFFFE9A8), '80+ levels across 8 learning worlds'),
                      point(Icons.verified_user_rounded, const Color(0xFFC9F2E1), 'No ads, ever. Safe & private for kids'),
                      point(Icons.insights_rounded, const Color(0xFFE3DEFF), 'Adapts to ages 2–8 · progress for parents'),
                      SizedBox(height: 6.r),
                      KidButton(label: 'Get started', onTap: c.next, pulse: true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _Age extends StatelessWidget {
  const _Age({required this.c});
  final OnboardingController c;

  @override
  Widget build(BuildContext context) {
    const t = KidThemes.tinyPlanet;
    final cards = [
      (AgeGroup.tiny, 'assets/svg/avatar_bunny.svg', const Color(0xFFFFF4D6)),
      (AgeGroup.little, 'assets/svg/avatar_fox.svg', const Color(0xFFE0F7EE)),
      (AgeGroup.big, 'assets/svg/avatar_bear.svg', const Color(0xFFECE8FF)),
    ];
    return Column(
      children: [
        SizedBox(height: 48.r),
        Text('How old is your child?', style: t.display(30.r)),
        SizedBox(height: 4.r),
        Text('We\'ll pick the right games and difficulty. You can change it later.', style: t.body(14.r, color: t.onBgMuted)),
        const Spacer(),
        Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, card) in cards.indexed)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.r),
                    child: Bouncy(
                      onTap: () => c.age.value = card.$1,
                      semanticLabel: 'Ages ${card.$1.label}',
                      child: AnimatedContainer(
                        duration: 250.ms,
                        width: 200.r,
                        height: 180.r,
                        decoration: BoxDecoration(
                          color: card.$3,
                          borderRadius: BorderRadius.circular(26.r),
                          border: Border.all(color: c.age.value == card.$1 ? t.accent : Colors.transparent, width: 5.r),
                          boxShadow: c.age.value == card.$1 ? [BoxShadow(color: t.accent.withValues(alpha: 0.5), blurRadius: 24.r)] : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Character(card.$2, size: 76.r, delay: Duration(milliseconds: i * 250)),
                            Text(card.$1.label, style: t.display(32.r, color: t.ink)),
                            Text(card.$1.title, style: t.body(14.r, color: const Color(0xFF4A5078), weight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: (120 * i).ms).moveY(begin: 30, end: 0, curve: Curves.easeOutBack),
                  ),
              ],
            )),
        const Spacer(),
        KidButton(label: 'Next', icon: Icons.arrow_forward_rounded, onTap: c.next),
        SizedBox(height: 22.r),
      ],
    );
  }
}

class _Look extends StatelessWidget {
  const _Look({required this.c});
  final OnboardingController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final t = c.chosenTheme;
      final premium = PurchaseService.to.isPremium.value;
      Widget card(KidTheme th, String preview) {
        final sel = c.themeId.value == th.id;
        return Bouncy(
          onTap: () => c.themeId.value = th.id,
          semanticLabel: th.name,
          child: AnimatedContainer(
            duration: 250.ms,
            width: 300.r,
            height: 200.r,
            decoration: BoxDecoration(
              color: th.bgDeep,
              borderRadius: BorderRadius.circular(26.r),
              border: Border.all(color: sel ? th.accent : Colors.white24, width: sel ? 5.r : 2),
              boxShadow: sel ? [BoxShadow(color: th.accent.withValues(alpha: 0.45), blurRadius: 30.r)] : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: KidBackground(
              theme: th,
              child: Stack(
                children: [
                  Positioned(left: 14.r, top: 20.r, child: SvgPicture.asset(th.worldArt('abc'), width: 64.r)),
                  Positioned(left: 90.r, top: 8.r, child: SvgPicture.asset(th.worldArt('music'), width: 48.r)),
                  Positioned(right: 10.r, bottom: 16.r, child: Character(preview, size: 104.r)),
                  Positioned(
                    left: 16.r,
                    bottom: 14.r,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(th.name, style: th.display(24.r)),
                      Text(th.tagline, style: th.body(12.r, color: th.onBgMuted)),
                      SizedBox(height: 4.r),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 3.r),
                        decoration: BoxDecoration(color: th.premium ? th.accent : const Color(0xFF5FD3A8), borderRadius: BorderRadius.circular(999)),
                        child: Text(th.premium ? (premium ? 'UNLOCKED' : 'MEMBERS · ${AppConfig.trialDays}-DAY FREE TRIAL') : 'FREE', style: th.body(10.r, color: th.ink, weight: FontWeight.w800)),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return Column(
        children: [
          SizedBox(height: 48.r),
          Text('Choose your world look', style: t.display(30.r)),
          SizedBox(height: 4.r),
          Text('Same games and progress, different magic. Switch any time.', style: t.body(14.r, color: t.onBgMuted)),
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            card(KidThemes.tinyPlanet, KidThemes.tinyPlanet.mascot('happy')).animate().fadeIn().moveX(begin: -30, end: 0),
            SizedBox(width: 24.r),
            card(KidThemes.dreamWorlds, KidThemes.dreamWorlds.mascot('happy')).animate().fadeIn(delay: 150.ms).moveX(begin: 30, end: 0),
          ]),
          const Spacer(),
          KidButton(label: 'Next', icon: Icons.arrow_forward_rounded, onTap: c.next),
          SizedBox(height: 22.r),
        ],
      );
    });
  }
}

class _Buddy extends StatelessWidget {
  const _Buddy({required this.c, required this.t});
  final OnboardingController c;
  final KidTheme t;

  @override
  Widget build(BuildContext context) {
    final list = t.usesBuddies ? buddies : avatars;
    return Obx(() {
      final sel = t.usesBuddies ? c.buddy.value : c.avatar.value;
      final b = list.firstWhere((e) => e.id == sel, orElse: () => list.first);
      final display = c.name.value.trim().isEmpty ? 'explorer' : c.name.value.trim();
      return SingleChildScrollView(
        child: SizedBox(
          height: (R.size.height - MediaQuery.of(context).padding.vertical).clamp(320.0, 2000.0),
          child: Row(
            children: [
              Expanded(
                flex: 8,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SpeechBubble('Nice to meet you, $display!'),
                    SizedBox(height: 6.r),
                    AnimatedSwitcher(
                      duration: 300.ms,
                      transitionBuilder: (w, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: w),
                      child: Character(b.asset, key: ValueKey(b.id), size: 170.r, idle: Idle.bounce, semanticLabel: b.name),
                    ),
                    if (t.usesBuddies) ...[
                      Text(b.name, style: t.display(26.r)),
                      Text(b.tagline, style: t.body(13.r, color: t.onBgMuted)),
                    ],
                  ],
                ),
              ),
              Expanded(
                flex: 11,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(0, 52.r, 24.r, 18.r),
                  child: Panel(
                    theme: t,
                    padding: EdgeInsets.all(18.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.usesBuddies ? 'Choose your buddy' : 'Make your explorer', style: t.display(24.r, color: t.onPanel)),
                        SizedBox(height: 10.r),
                        Text('Child\'s first name or nickname', style: t.body(13.r, color: t.onPanel.withValues(alpha: 0.75))),
                        SizedBox(height: 6.r),
                        TextField(
                          controller: c.nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 16,
                          style: t.display(20.r, color: const Color(0xFF1B2250), weight: FontWeight.w600),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'e.g. Mia',
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 10.r),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: BorderSide.none),
                          ),
                        ),
                        SizedBox(height: 4.r),
                        Text('Saved only on this device. No surname, photo or email.', style: t.body(11.r, color: t.onPanel.withValues(alpha: 0.65))),
                        SizedBox(height: 10.r),
                        Wrap(
                          spacing: 10.r,
                          runSpacing: 8.r,
                          children: [
                            for (final x in list)
                              Bouncy(
                                onTap: () => t.usesBuddies ? c.buddy.value = x.id : c.avatar.value = x.id,
                                semanticLabel: x.name,
                                child: AnimatedContainer(
                                  duration: 200.ms,
                                  width: 60.r,
                                  height: 60.r,
                                  padding: EdgeInsets.all(5.r),
                                  decoration: BoxDecoration(
                                    color: t.usesBuddies ? x.color.withValues(alpha: 0.35) : x.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: x.id == sel ? t.accent : Colors.transparent, width: 4.r),
                                  ),
                                  child: SvgPicture.asset(x.asset),
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        Align(
                          alignment: Alignment.centerRight,
                          child: KidButton(label: c.addingChild ? 'Add child' : 'Let\'s play!', icon: Icons.rocket_launch_rounded, onTap: c.next, pulse: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
