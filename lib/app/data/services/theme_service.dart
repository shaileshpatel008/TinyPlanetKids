import 'package:get/get.dart';

import '../../core/theme/kid_theme.dart';
import 'audio_service.dart';
import 'profile_service.dart';
import 'purchase_service.dart';

/// Resolves the active look from the current child's choice and the
/// family's membership. Premium themes fall back to Tiny Planet when the
/// membership ends (progress is never lost).
class ThemeService extends GetxService {
  static ThemeService get to => Get.find();

  final theme = KidThemes.tinyPlanet.obs;
  KidTheme get t => theme.value;

  ThemeService init() {
    _resolve();
    ever(ProfileService.to.current, (_) => _resolve());
    ever(PurchaseService.to.isPremium, (_) => _resolve());
    return this;
  }

  bool canUse(KidTheme th) => !th.comingSoon && (!th.premium || PurchaseService.to.isPremium.value);

  void _resolve() {
    final p = ProfileService.to.current.value;
    final wanted = KidThemes.byId(p?.themeId ?? KidThemes.tinyPlanet.id);
    final next = canUse(wanted) ? wanted : KidThemes.tinyPlanet;
    if (next.id != theme.value.id) theme.value = next;
    AudioService.to.playMusic(next.music);
  }

  Future<void> select(KidTheme th) async {
    final p = ProfileService.to.current.value;
    if (p == null || !canUse(th)) return;
    p.themeId = th.id;
    await ProfileService.to.save(p);
    _resolve();
  }
}
