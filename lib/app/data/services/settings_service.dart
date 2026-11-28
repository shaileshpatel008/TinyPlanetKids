import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import 'storage_service.dart';

/// Family-wide settings, editable in the Parent Zone.
class SettingsService extends GetxService {
  static SettingsService get to => Get.find();

  final sfx = true.obs;
  final music = true.obs;
  final voice = true.obs;

  /// 'en-US' or 'en-GB'.
  final accent = 'en-US'.obs;

  /// 0 = no limit.
  final dailyLimit = AppConfig.defaultDailyLimitMinutes.obs;
  final bedtimeOn = false.obs;

  /// Minutes after midnight.
  final bedtimeStart = (19 * 60 + 30).obs;
  final bedtimeEnd = (7 * 60).obs;
  final breakReminders = true.obs;
  final fiveMinWarning = true.obs;

  SettingsService init() {
    final j = StorageService.to.read<Map>(Keys.settings);
    if (j != null) {
      sfx.value = j['sfx'] as bool? ?? true;
      music.value = j['music'] as bool? ?? true;
      voice.value = j['voice'] as bool? ?? true;
      accent.value = j['accent'] as String? ?? 'en-US';
      dailyLimit.value = (j['dailyLimit'] as num?)?.toInt() ?? AppConfig.defaultDailyLimitMinutes;
      bedtimeOn.value = j['bedtimeOn'] as bool? ?? false;
      bedtimeStart.value = (j['bedtimeStart'] as num?)?.toInt() ?? 19 * 60 + 30;
      bedtimeEnd.value = (j['bedtimeEnd'] as num?)?.toInt() ?? 7 * 60;
      breakReminders.value = j['breakReminders'] as bool? ?? true;
      fiveMinWarning.value = j['fiveMinWarning'] as bool? ?? true;
    }
    everAll([sfx, music, voice, accent, dailyLimit, bedtimeOn, bedtimeStart, bedtimeEnd, breakReminders, fiveMinWarning], (_) => save());
    return this;
  }

  Future<void> save() => StorageService.to.write(Keys.settings, {
        'sfx': sfx.value,
        'music': music.value,
        'voice': voice.value,
        'accent': accent.value,
        'dailyLimit': dailyLimit.value,
        'bedtimeOn': bedtimeOn.value,
        'bedtimeStart': bedtimeStart.value,
        'bedtimeEnd': bedtimeEnd.value,
        'breakReminders': breakReminders.value,
        'fiveMinWarning': fiveMinWarning.value,
      });

  bool get isBedtimeNow {
    if (!bedtimeOn.value) return false;
    final n = DateTime.now();
    final m = n.hour * 60 + n.minute;
    final s = bedtimeStart.value, e = bedtimeEnd.value;
    return s <= e ? (m >= s && m < e) : (m >= s || m < e);
  }

  static String formatMinutes(int m) {
    final h = m ~/ 60, mm = m % 60;
    final hh = h % 12 == 0 ? 12 : h % 12;
    return '$hh:${mm.toString().padLeft(2, '0')} ${h < 12 ? 'am' : 'pm'}';
  }
}
