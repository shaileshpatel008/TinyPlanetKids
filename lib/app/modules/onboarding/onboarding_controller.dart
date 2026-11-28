import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/theme/kid_theme.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/purchase_service.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import '../../routes/app_routes.dart';

/// Welcome -> age -> look (theme) -> name & buddy -> membership offer.
class OnboardingController extends GetxController {
  final step = 0.obs;
  final age = AgeGroup.little.obs;
  final themeId = KidThemes.tinyPlanet.id.obs;
  final avatar = 'bunny'.obs;
  final buddy = 'luma'.obs;
  final nameCtrl = TextEditingController();
  final name = ''.obs;

  /// Opened from the Parent Zone to add another child (skips welcome).
  bool get addingChild => Get.arguments == 'add';

  @override
  void onInit() {
    super.onInit();
    if (addingChild) step.value = 1;
    nameCtrl.addListener(() => name.value = nameCtrl.text);
  }

  @override
  void onReady() {
    super.onReady();
    if (!addingChild) TtsService.to.say('Welcome to Tiny Planet!');
  }

  KidTheme get chosenTheme => KidThemes.byId(themeId.value);

  void next() {
    if (step.value < 3) {
      step.value++;
      if (step.value == 1) TtsService.to.say('How old is our explorer?');
      if (step.value == 2) TtsService.to.say('Pick a world look!');
      if (step.value == 3) TtsService.to.say('Pick a buddy, and tell me your name!');
    } else {
      finish();
    }
  }

  void back() {
    if (step.value > (addingChild ? 1 : 0)) {
      step.value--;
    } else if (addingChild) {
      Get.back();
    }
  }

  Future<void> finish() async {
    final premiumTheme = chosenTheme.premium && !PurchaseService.to.isPremium.value;
    await ProfileService.to.create(
      name: name.value,
      age: age.value,
      avatar: avatar.value,
      buddy: buddy.value,
      themeId: themeId.value,
    );
    await StorageService.to.write(Keys.onboarded, true);
    TtsService.to.say('Nice to meet you, ${ProfileService.to.me.name}!');
    if (addingChild) {
      Get.back();
      return;
    }
    // Soft offer: parents can close it and keep playing the free worlds.
    // The paywall itself asks for the grown-up check before any purchase.
    Get.offAllNamed(Routes.home);
    if (premiumTheme || !PurchaseService.to.isPremium.value) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await Get.toNamed(Routes.paywall, arguments: {'fromOnboarding': true});
      ThemeService.to.theme.refresh();
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    super.onClose();
  }
}
