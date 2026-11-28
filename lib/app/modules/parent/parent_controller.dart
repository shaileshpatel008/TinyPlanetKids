import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/access.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/purchase_service.dart';
import '../../data/services/review_service.dart';
import '../../data/services/screen_time_service.dart';
import '../../data/services/storage_service.dart';
import '../../routes/app_routes.dart';

enum ParentTab { overview, children, screenTime, membership, settings }

class ParentController extends GetxController {
  final tab = ParentTab.overview.obs;
  final viewing = Rxn<ChildProfile>();
  final version = ''.obs;

  @override
  void onInit() {
    super.onInit();
    ScreenTimeService.to.leaveKidArea();
    AudioService.to.pauseMusic();
    viewing.value = ProfileService.to.current.value;
    final arg = Get.arguments;
    if (arg is ParentTab) tab.value = arg;
    PackageInfo.fromPlatform().then((i) => version.value = '${i.version} (${i.buildNumber})').catchError((_) => version.value = '1.0.0');
  }

  @override
  void onReady() {
    super.onReady();
    // A happy, calm moment for grown-ups: maybe ask for a rating.
    Future.delayed(const Duration(seconds: 2), ReviewService.to.maybeAskParent);
  }

  @override
  void onClose() {
    ScreenTimeService.to.enterKidArea();
    AudioService.to.resumeMusic();
    super.onClose();
  }

  Future<void> open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  Future<void> contactSupport() async {
    final uri = Uri(scheme: 'mailto', path: AppConfig.supportEmail, queryParameters: {'subject': 'Tiny Planet Kids support (v${version.value})'});
    if (!await launchUrl(uri)) {
      Get.snackbar('Email us', AppConfig.supportEmail, snackPosition: SnackPosition.BOTTOM, margin: const EdgeInsets.all(12));
    }
  }

  void addChild() {
    if (Access.canAddProfile) {
      Get.toNamed(Routes.onboarding, arguments: 'add');
    } else if (!PurchaseService.to.isPremium.value) {
      Get.toNamed(Routes.paywall);
    } else {
      Get.snackbar('Profile limit', 'Up to ${AppConfig.maxProfiles} child profiles per family.', snackPosition: SnackPosition.BOTTOM, margin: const EdgeInsets.all(12));
    }
  }

  Future<void> deleteChild(ChildProfile p) async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: Text('Delete ${p.name}?'),
      content: const Text('This removes this child\'s progress, stars and collection from this device. This can\'t be undone.'),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
        TextButton(onPressed: () => Get.back(result: true), child: const Text('Delete', style: TextStyle(color: Color(0xFFB3361F)))),
      ],
    ));
    if (ok != true) return;
    await ProfileService.to.delete(p);
    if (!ProfileService.to.hasProfiles) {
      await StorageService.to.write(Keys.onboarded, false);
      Get.offAllNamed(Routes.onboarding);
    } else {
      viewing.value = ProfileService.to.current.value;
    }
  }

  Future<void> eraseAll() async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: const Text('Delete all data on this device?'),
      content: const Text('All child profiles, progress and settings will be removed. Your membership stays with your store account and can be restored.'),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
        TextButton(onPressed: () => Get.back(result: true), child: const Text('Delete everything', style: TextStyle(color: Color(0xFFB3361F)))),
      ],
    ));
    if (ok != true) return;
    await StorageService.to.erase();
    ProfileService.to.profiles.clear();
    ProfileService.to.current.value = null;
    await PurchaseService.to.refreshEntitlement();
    Get.offAllNamed(Routes.onboarding);
  }
}
