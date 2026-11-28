import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/core/utils/responsive.dart';
import 'app/data/services/audio_service.dart';
import 'app/data/services/profile_service.dart';
import 'app/data/services/purchase_service.dart';
import 'app/data/services/review_service.dart';
import 'app/data/services/screen_time_service.dart';
import 'app/data/services/settings_service.dart';
import 'app/data/services/storage_service.dart';
import 'app/data/services/theme_service.dart';
import 'app/data/services/tts_service.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Kids play in landscape on phones and tablets.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await initServices();
  runApp(const TinyPlanetApp());
}

/// Order matters: storage first, then services that read from it.
Future<void> initServices() async {
  await Get.putAsync(() => StorageService().init(), permanent: true);
  Get.put(SettingsService().init(), permanent: true);
  await Get.putAsync(() => AudioService().init(), permanent: true);
  Get.put(ProfileService().init(), permanent: true);
  await Get.putAsync(() => PurchaseService().init(), permanent: true);
  Get.put(ThemeService().init(), permanent: true);
  await Get.putAsync(() => TtsService().init(), permanent: true);
  Get.put(ScreenTimeService().init(), permanent: true);
  Get.put(ReviewService(), permanent: true);
}

class TinyPlanetApp extends StatelessWidget {
  const TinyPlanetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Tiny Planet Kids',
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 280),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4B4FD1)),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        R.update(mq);
        // Respect larger text settings a little, without breaking layouts.
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 1.15)),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
