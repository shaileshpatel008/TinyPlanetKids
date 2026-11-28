import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/screen_time_service.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/theme_service.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    AudioService.to.play(Sfx.magic, volume: 0.6);
    Future.delayed(const Duration(milliseconds: 2200), _route);
  }

  void _route() {
    final onboarded = StorageService.to.read<bool>(Keys.onboarded) ?? false;
    final ps = ProfileService.to;
    if (!onboarded || !ps.hasProfiles) {
      Get.offAllNamed(Routes.onboarding);
    } else if (ScreenTimeService.to.isLocked) {
      Get.offAllNamed(Routes.timeUp);
    } else if (ps.profiles.length > 1) {
      Get.offAllNamed(Routes.whoPlaying);
    } else {
      Get.offAllNamed(Routes.home);
    }
  }
}

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    return Scaffold(
      body: KidBackground(
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Character(t.mascot('cheer'), size: 190.r, idle: Idle.bounce, semanticLabel: t.mascotName)
                  .animate()
                  .scaleXY(begin: 0, end: 1, duration: 700.ms, curve: Curves.elasticOut),
              SizedBox(width: 24.r),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tiny Planet', style: t.display(58.r)).animate().fadeIn(delay: 300.ms).moveX(begin: 30, end: 0, curve: Curves.easeOutBack),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 2.r),
                    decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(14.r)),
                    child: Text('KIDS', style: t.display(26.r, color: t.onAccent)),
                  ).animate().fadeIn(delay: 550.ms).scaleXY(begin: 0.4, end: 1, curve: Curves.elasticOut, duration: 800.ms).then().shimmer(duration: 1200.ms),
                  SizedBox(height: 10.r),
                  Text('ABC, phonics & math adventures', style: t.body(17.r, color: t.onBgMuted)).animate().fadeIn(delay: 800.ms),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
