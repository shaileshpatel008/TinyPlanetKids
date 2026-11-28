import 'dart:math' as math;

import 'package:get/get.dart';

import '../../core/utils/day_key.dart';
import '../content/library.dart';
import '../models/activity.dart';
import '../models/child_profile.dart';
import 'storage_service.dart';

/// What a finished activity earned (shown on the celebration screen).
class RewardResult {
  RewardResult({required this.stars, required this.starsEarned, this.collectibleId, required this.firstTime, required this.improved});
  final int stars;
  final int starsEarned;
  final String? collectibleId;
  final bool firstTime;
  final bool improved;
}

class ProfileService extends GetxService {
  static ProfileService get to => Get.find();

  final profiles = <ChildProfile>[].obs;
  final current = Rxn<ChildProfile>();

  ProfileService init() {
    final raw = StorageService.to.read<List>(Keys.profiles) ?? const [];
    profiles.assignAll(raw.whereType<Map>().map((m) => ChildProfile.fromJson(Map<String, dynamic>.from(m))));
    final id = StorageService.to.read<String>(Keys.currentProfile);
    current.value = profiles.firstWhereOrNull((p) => p.id == id) ?? profiles.firstOrNull;
    return this;
  }

  bool get hasProfiles => profiles.isNotEmpty;
  ChildProfile get me => current.value!;

  Future<void> _persist() async {
    await StorageService.to.write(Keys.profiles, profiles.map((p) => p.toJson()).toList());
    await StorageService.to.write(Keys.currentProfile, current.value?.id);
  }

  /// Call after mutating a profile so every Obx listening rebuilds.
  Future<void> save([ChildProfile? p]) async {
    profiles.refresh();
    current.refresh();
    await _persist();
  }

  Future<ChildProfile> create({required String name, required AgeGroup age, String avatar = 'bunny', String buddy = 'luma', String themeId = 'tiny_planet'}) async {
    final p = ChildProfile(
      id: '${DateTime.now().microsecondsSinceEpoch}${math.Random().nextInt(999)}',
      name: name.trim().isEmpty ? 'Explorer' : name.trim(),
      age: age,
      avatar: avatar,
      buddy: buddy,
      themeId: themeId,
    );
    profiles.add(p);
    current.value = p;
    await _persist();
    return p;
  }

  Future<void> select(ChildProfile p) async {
    current.value = p;
    await _persist();
  }

  Future<void> delete(ChildProfile p) async {
    profiles.removeWhere((e) => e.id == p.id);
    if (current.value?.id == p.id) current.value = profiles.firstOrNull;
    await _persist();
  }

  Future<void> resetProgress(ChildProfile p) async {
    p.progress.clear();
    p.collectibles.clear();
    p.hats.clear();
    p.hat = null;
    p.stars = 0;
    p.totalStars = 0;
    p.streak = 0;
    await save(p);
  }

  /// Records a finished activity and hands out stars and a collectible.
  Future<RewardResult> recordActivity(Activity a, int stars) async {
    final p = me;
    final prev = p.starsFor(a.id);
    final firstTime = prev == 0;
    final improved = stars > prev;
    final earned = firstTime ? stars : (improved ? stars - prev : 1);
    if (improved) p.progress[a.id] = stars;
    p.stars += earned;
    p.totalStars += earned;

    String? collectible;
    if (firstTime) {
      final next = collectibles.firstWhereOrNull((c) => !p.collectibles.contains(c.$1));
      if (next != null) {
        p.collectibles.add(next.$1);
        collectible = next.$1;
      }
    }

    final today = dayKey();
    p.activitiesByDay[today] = (p.activitiesByDay[today] ?? 0) + 1;
    if (p.lastPlayedDay != today) {
      final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
      p.streak = p.lastPlayedDay == yesterday ? p.streak + 1 : 1;
      p.lastPlayedDay = today;
    }
    await save(p);
    return RewardResult(stars: stars, starsEarned: earned, collectibleId: collectible, firstTime: firstTime, improved: improved);
  }

  Future<void> addMinutes(int minutes) async {
    final p = current.value;
    if (p == null) return;
    final k = dayKey();
    p.minutes[k] = (p.minutes[k] ?? 0) + minutes;
    // Keep only the last 60 days.
    if (p.minutes.length > 60) {
      final keys = p.minutes.keys.toList()..sort();
      for (final old in keys.take(p.minutes.length - 60)) {
        p.minutes.remove(old);
      }
    }
    await save(p);
  }

  Future<bool> buyHat(String id, int cost) async {
    final p = me;
    if (p.hats.contains(id)) {
      p.hat = id;
      await save(p);
      return true;
    }
    if (p.stars < cost) return false;
    p.stars -= cost;
    p.hats.add(id);
    p.hat = id;
    await save(p);
    return true;
  }

  Future<void> equipHat(String? id) async {
    me.hat = id;
    await save();
  }
}
