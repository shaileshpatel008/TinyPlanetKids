import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/child_face.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../core/widgets/parental_gate.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/access.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import '../../routes/app_routes.dart';

class WhoPlayingView extends StatelessWidget {
  const WhoPlayingView({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => TtsService.to.say('Who\'s exploring today?'));
    return Scaffold(
      body: KidBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                right: 16.r,
                top: 12.r,
                child: InfoPill(
                  label: 'Parents area',
                  onTap: Access.openParentZone,
                  child: Row(children: [Icon(Icons.lock_rounded, color: Colors.white, size: 18.r), SizedBox(width: 6.r), kidText('Parents', size: 14, color: Colors.white)]),
                ),
              ),
              Center(
                child: Obx(() {
                  final t = ThemeService.to.t;
                  final ps = ProfileService.to.profiles;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      kidTitle('Who\'s exploring today?', size: 32),
                      SizedBox(height: 22.r),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 26.r,
                        runSpacing: 16.r,
                        children: [
                          for (final (i, p) in ps.indexed)
                            Bouncy(
                              semanticLabel: p.name,
                              onTap: () async {
                                await ProfileService.to.select(p);
                                Get.offAllNamed(Routes.home);
                              },
                              child: Column(children: [
                                childFace(p, t, 120.r, ring: t.worldColor(['abc', 'creativity', 'numbers', 'shapes'][i % 4])),
                                SizedBox(height: 6.r),
                                kidTitle(p.name, size: 22),
                                Row(mainAxisSize: MainAxisSize.min, children: [StarIcon(size: 16.r), SizedBox(width: 4.r), kidText('${p.totalStars} · age ${p.age.label}', size: 13)]),
                              ]),
                            ).animate().fadeIn(delay: (120 * i).ms).moveY(begin: 24, end: 0, curve: Curves.easeOutBack),
                          Bouncy(
                            semanticLabel: 'Add child',
                            onTap: () async {
                              if (!await ParentalGate.ask(reason: 'To add a child profile, please answer:')) return;
                              if (Access.canAddProfile) {
                                await Get.toNamed(Routes.onboarding, arguments: 'add');
                              } else {
                                await Get.toNamed(Routes.paywall);
                              }
                            },
                            child: Column(children: [
                              Container(
                                width: 120.r,
                                height: 120.r,
                                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white38, width: 4.r)),
                                child: Icon(Icons.add_rounded, size: 54.r, color: Colors.white70),
                              ),
                              SizedBox(height: 6.r),
                              kidTitle('Add child', size: 20, color: Colors.white70),
                            ]),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
