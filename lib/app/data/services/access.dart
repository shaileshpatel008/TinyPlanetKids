import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../core/widgets/parental_gate.dart';
import '../../routes/app_routes.dart';
import '../models/activity.dart';
import 'profile_service.dart';
import 'purchase_service.dart';

/// Free vs premium rules in one place.
class Access {
  Access._();

  static bool get premium => PurchaseService.to.isPremium.value;

  static bool isFree(Activity a) => a.index < AppConfig.freeLevelsPerWorld;
  static bool canPlay(Activity a) => premium || isFree(a);

  static bool get canAddProfile {
    final n = ProfileService.to.profiles.length;
    return n < (premium ? AppConfig.maxProfiles : AppConfig.maxFreeProfiles);
  }

  /// Kid tapped something locked: grown-up check, then the paywall.
  static Future<void> openPaywall({String reason = 'To see membership options, please answer:'}) async {
    if (await ParentalGate.ask(reason: reason)) {
      await Get.toNamed(Routes.paywall);
    }
  }

  static Future<void> openParentZone() async {
    if (await ParentalGate.ask(reason: 'To open the Parent Zone, please answer:')) {
      await Get.toNamed(Routes.parent);
    }
  }
}
