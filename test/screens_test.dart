import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tiny_planet_kids/app/core/theme/kid_theme.dart';
import 'package:tiny_planet_kids/app/data/content/worlds.dart';
import 'package:tiny_planet_kids/app/data/models/activity.dart';
import 'package:tiny_planet_kids/app/data/models/child_profile.dart';
import 'package:tiny_planet_kids/app/data/services/profile_service.dart';
import 'package:tiny_planet_kids/app/data/services/purchase_service.dart';
import 'package:tiny_planet_kids/app/data/services/settings_service.dart';
import 'package:tiny_planet_kids/app/data/services/storage_service.dart';
import 'package:tiny_planet_kids/app/data/services/theme_service.dart';
import 'package:tiny_planet_kids/app/modules/parent/parent_controller.dart';
import 'package:tiny_planet_kids/app/routes/app_routes.dart';
import 'package:tiny_planet_kids/main.dart';

/// Renders every screen and game on a small phone, a big phone and a
/// tablet, in both themes, and fails on any layout overflow or exception.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('tpk_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => dir.path,
    );
    // Real fonts, so text measures like on a device.
    Future<void> loadFont(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(Future.value(ByteData.view(File(f).readAsBytesSync().buffer)));
      }
      await loader.load();
    }

    await loadFont('Fredoka', ['assets/fonts/Fredoka-Medium.ttf', 'assets/fonts/Fredoka-SemiBold.ttf', 'assets/fonts/Fredoka-Bold.ttf']);
    await loadFont('Nunito', ['assets/fonts/Nunito-SemiBold.ttf', 'assets/fonts/Nunito-Bold.ttf', 'assets/fonts/Nunito-ExtraBold.ttf']);
    final icons = File('/opt/flutter-sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) await loadFont('MaterialIcons', [icons.path]);

    for (final ch in ['flutter_tts', 'dev.fluttercommunity.plus/package_info', 'xyz.luan/audioplayers.global', 'xyz.luan/audioplayers.global/events']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
    // Audio players: accept calls, but fail fast when loading a source.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
      if (call.method.startsWith('setSource')) throw PlatformException(code: 'test');
      return null;
    });
    PurchaseService.storeEnabled = false;
    await initServices();
    SettingsService.to.voice.value = false;
    SettingsService.to.music.value = false;
    SettingsService.to.sfx.value = false;
    SettingsService.to.dailyLimit.value = 0;
    await StorageService.to.write(Keys.onboarded, true);
    await ProfileService.to.create(name: 'Mia', age: AgeGroup.little);
    await ProfileService.to.create(name: 'Leo', age: AgeGroup.tiny, avatar: 'bear');
  });

  const sizes = {
    'small phone': Size(667, 375),
    'big phone': Size(932, 430),
    'tablet': Size(1194, 834),
  };

  final firstOfEachGame = <Activity>[for (final t in GameType.values) allActivities.firstWhere((a) => a.type == t)];

  for (final theme in [KidThemes.tinyPlanet, KidThemes.dreamWorlds]) {
    for (final entry in sizes.entries) {
      testWidgets('all screens render – ${theme.name} – ${entry.key}', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        PurchaseService.to.isPremium.value = theme.premium;
        final p = ProfileService.to.me;
        p.themeId = theme.id;
        await ProfileService.to.save(p);
        ThemeService.to.theme.value = theme;

        await tester.pumpWidget(const TinyPlanetApp());
        await tester.pump(const Duration(seconds: 3)); // splash -> next screen

        Future<void> visit(String route, {Object? args}) async {
          final errors = <FlutterErrorDetails>[];
          final old = FlutterError.onError;
          FlutterError.onError = errors.add;
          Get.offAllNamed(route, arguments: args);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 800));
          FlutterError.onError = old;
          expect(errors.map((e) => e.toString()).join('\n----\n'), isEmpty, reason: '$route (${args ?? ''})');
        }

        await visit(Routes.onboarding);
        await visit(Routes.whoPlaying);
        await visit(Routes.home);
        for (final w in worldIds) {
          await visit(Routes.world, args: w);
        }
        await visit(Routes.collection);
        await visit(Routes.wardrobe);
        await visit(Routes.themes);
        await visit(Routes.paywall);
        await visit(Routes.timeUp);
        for (final tab in ParentTab.values) {
          await visit(Routes.parent, args: tab);
        }
        await visit(Routes.legal, args: 'privacy');
        await visit(Routes.legal, args: 'terms');
        for (final a in firstOfEachGame) {
          await visit(Routes.game(a.type), args: a);
        }
        final r = await ProfileService.to.recordActivity(firstOfEachGame.first, 3);
        await visit(Routes.celebration, args: {'activity': firstOfEachGame.first, 'result': r});

        // Let pending timers (delayed speech, sparkles) finish.
        Get.offAllNamed(Routes.legal, arguments: 'terms');
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(minutes: 2));
      });
    }
  }
}
