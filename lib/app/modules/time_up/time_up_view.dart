import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../core/widgets/parental_gate.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/screen_time_service.dart';
import '../../data/services/settings_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import '../../routes/app_routes.dart';

/// Friendly "time's up" screen (daily limit or bedtime).
class TimeUpView extends StatelessWidget {
  const TimeUpView({super.key});

  Future<void> _extend() async {
    if (!await ParentalGate.ask(reason: 'To allow 15 more minutes today, please answer:')) return;
    ScreenTimeService.to.grantExtra(15);
    AudioService.to.resumeMusic();
    Get.offAllNamed(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final bedtime = SettingsService.to.isBedtimeNow;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScreenTimeService.to.leaveKidArea();
      AudioService.to.pauseMusic();
      TtsService.to.say(bedtime ? '${t.mascotName} is sleepy. It\'s bedtime! Good night!' : 'Great learning today! ${t.mascotName} needs a rest. Let\'s play again tomorrow!');
    });
    return Scaffold(
      body: KidBackground(
        child: SafeArea(
          child: Stack(children: [
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(clipBehavior: Clip.none, children: [
                    Character(t.mascot('sleepy'), size: 210.r, idle: Idle.breathe, semanticLabel: '${t.mascotName} sleeping'),
                    Positioned(
                      right: -10.r,
                      top: 0,
                      child: Text('z z z', style: t.display(30.r, color: Colors.white70))
                          .animate(onPlay: (c) => c.repeat())
                          .moveY(begin: 10, end: -30, duration: 2200.ms)
                          .fadeOut(begin: 1, duration: 2200.ms),
                    ),
                  ]),
                  SizedBox(width: 30.r),
                  SizedBox(
                    width: 360.r,
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      kidTitle(bedtime ? 'It\'s bedtime!' : '${t.mascotName} is sleepy!', size: 36),
                      SizedBox(height: 8.r),
                      kidText(bedtime ? 'Sweet dreams. The worlds will be here tomorrow morning.' : 'Great learning today! Let\'s play again tomorrow.', size: 17),
                    ]),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16.r,
              bottom: 14.r,
              child: Row(children: [
                InfoPill(label: 'Grown-ups: 15 more minutes', onTap: _extend, child: kidText('Grown-ups: +15 min', size: 13, color: Colors.white)),
                SizedBox(width: 8.r),
                InfoPill(
                  label: 'Parents area',
                  onTap: () async {
                    if (await ParentalGate.ask(reason: 'To open the Parent Zone, please answer:')) Get.toNamed(Routes.parent);
                  },
                  child: Row(children: [Icon(Icons.lock_rounded, color: Colors.white, size: 16.r), SizedBox(width: 6.r), kidText('Parents', size: 13, color: Colors.white)]),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
