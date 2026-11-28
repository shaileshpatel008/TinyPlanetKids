import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../routes/app_routes.dart';
import 'profile_service.dart';
import 'settings_service.dart';
import 'tts_service.dart';

/// Counts play time per child, enforces the daily limit and bedtime, and
/// gives gentle break reminders. Only runs while a child screen is open.
class ScreenTimeService extends GetxService with WidgetsBindingObserver {
  static ScreenTimeService get to => Get.find();

  Timer? _timer;
  bool _active = false;
  bool _foreground = true;
  int _sessionSeconds = 0;
  int _secondsSinceBreak = 0;
  bool _warned = false;

  /// Extra minutes granted by a parent today (via the parental gate).
  final bonusMinutes = 0.obs;
  String _bonusDay = '';

  final breakNudge = false.obs;

  ScreenTimeService init() {
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _tick());
    return this;
  }

  /// Child-facing screens call this in their controller's onInit / onClose.
  void enterKidArea() => _active = true;
  void leaveKidArea() => _active = false;

  int get limit {
    final p = ProfileService.to.current.value;
    final l = p?.dailyLimitMinutes ?? SettingsService.to.dailyLimit.value;
    return l;
  }

  int get remainingMinutes {
    final p = ProfileService.to.current.value;
    if (p == null || limit == 0) return 9999;
    _rollBonus();
    return limit + bonusMinutes.value - p.todayMinutes;
  }

  DateTime? _bedtimeSnoozeUntil;

  bool get _bedtimeSnoozed => _bedtimeSnoozeUntil != null && DateTime.now().isBefore(_bedtimeSnoozeUntil!);

  bool get isLocked => (SettingsService.to.isBedtimeNow && !_bedtimeSnoozed) || (limit > 0 && remainingMinutes <= 0);

  /// A parent allowed a little more play (daily limit and bedtime).
  void grantExtra(int minutes) {
    _rollBonus();
    bonusMinutes.value += minutes;
    _bedtimeSnoozeUntil = DateTime.now().add(Duration(minutes: minutes));
  }

  void _rollBonus() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (_bonusDay != today) {
      _bonusDay = today;
      bonusMinutes.value = 0;
    }
  }

  void _tick() {
    if (!_active || !_foreground || ProfileService.to.current.value == null) return;
    _sessionSeconds += 15;
    _secondsSinceBreak += 15;
    if (_sessionSeconds >= 60) {
      _sessionSeconds -= 60;
      ProfileService.to.addMinutes(1);
    }
    final s = SettingsService.to;
    if (s.fiveMinWarning.value && !_warned && limit > 0 && remainingMinutes == 5) {
      _warned = true;
      TtsService.to.say('Five more minutes of play today!');
    }
    if (s.breakReminders.value && _secondsSinceBreak >= AppConfig.breakReminderMinutes * 60) {
      _secondsSinceBreak = 0;
      breakNudge.value = true;
      TtsService.to.say('Time for a little stretch! Wiggle your arms and touch your toes.');
    }
    if (isLocked && Get.currentRoute != Routes.timeUp) {
      Get.offAllNamed(Routes.timeUp);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) _warned = false;
  }

  @override
  void onClose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
