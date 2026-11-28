import '../../core/utils/day_key.dart';

enum AgeGroup { tiny, little, big }

extension AgeGroupX on AgeGroup {
  String get label => switch (this) {
        AgeGroup.tiny => '2–3',
        AgeGroup.little => '4–5',
        AgeGroup.big => '6–8',
      };
  String get title => switch (this) {
        AgeGroup.tiny => 'Tiny Explorers',
        AgeGroup.little => 'Little Learners',
        AgeGroup.big => 'Star Readers',
      };

  /// 0, 1, 2 – handy for picking difficulty values.
  int get level => index;

  T pick<T>(T tiny, T little, T big) => switch (this) {
        AgeGroup.tiny => tiny,
        AgeGroup.little => little,
        AgeGroup.big => big,
      };
}

/// Everything we keep about a child. Only a first name or nickname is stored,
/// on this device. No photos, birthdays, surnames or contact details.
class ChildProfile {
  ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    this.avatar = 'bunny',
    this.buddy = 'luma',
    this.themeId = 'tiny_planet',
    this.stars = 0,
    this.totalStars = 0,
    Map<String, int>? progress,
    List<String>? collectibles,
    List<String>? hats,
    this.hat,
    this.streak = 0,
    this.lastPlayedDay,
    Map<String, int>? minutes,
    Map<String, int>? activitiesByDay,
    this.dailyLimitMinutes,
  })  : progress = progress ?? {},
        collectibles = collectibles ?? [],
        hats = hats ?? [],
        minutes = minutes ?? {},
        activitiesByDay = activitiesByDay ?? {};

  final String id;
  String name;
  AgeGroup age;

  /// Avatar used by the Tiny Planet theme (pip, bunny, bear, fox, kitty, panda).
  String avatar;

  /// Buddy used by the Dream Worlds theme (luma, hoot, coco, mimi).
  String buddy;
  String themeId;

  /// Spendable stars (wardrobe) and lifetime stars.
  int stars;
  int totalStars;

  /// activityId -> best stars (1..3).
  final Map<String, int> progress;
  final List<String> collectibles;
  final List<String> hats;
  String? hat;
  int streak;
  String? lastPlayedDay;

  /// dayKey -> minutes played.
  final Map<String, int> minutes;

  /// dayKey -> activities finished.
  final Map<String, int> activitiesByDay;

  /// Optional per-child override of the family daily limit.
  int? dailyLimitMinutes;

  int starsFor(String activityId) => progress[activityId] ?? 0;
  bool isDone(String activityId) => (progress[activityId] ?? 0) > 0;
  int get todayMinutes => minutes[dayKey()] ?? 0;
  int get todayActivities => activitiesByDay[dayKey()] ?? 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age.name,
        'avatar': avatar,
        'buddy': buddy,
        'themeId': themeId,
        'stars': stars,
        'totalStars': totalStars,
        'progress': progress,
        'collectibles': collectibles,
        'hats': hats,
        'hat': hat,
        'streak': streak,
        'lastPlayedDay': lastPlayedDay,
        'minutes': minutes,
        'activitiesByDay': activitiesByDay,
        'dailyLimitMinutes': dailyLimitMinutes,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> j) => ChildProfile(
        id: j['id'] as String,
        name: j['name'] as String? ?? 'Explorer',
        age: AgeGroup.values.firstWhere((a) => a.name == j['age'], orElse: () => AgeGroup.little),
        avatar: j['avatar'] as String? ?? 'bunny',
        buddy: j['buddy'] as String? ?? 'luma',
        themeId: j['themeId'] as String? ?? 'tiny_planet',
        stars: (j['stars'] as num?)?.toInt() ?? 0,
        totalStars: (j['totalStars'] as num?)?.toInt() ?? 0,
        progress: _intMap(j['progress']),
        collectibles: _strList(j['collectibles']),
        hats: _strList(j['hats']),
        hat: j['hat'] as String?,
        streak: (j['streak'] as num?)?.toInt() ?? 0,
        lastPlayedDay: j['lastPlayedDay'] as String?,
        minutes: _intMap(j['minutes']),
        activitiesByDay: _intMap(j['activitiesByDay']),
        dailyLimitMinutes: (j['dailyLimitMinutes'] as num?)?.toInt(),
      );

  static Map<String, int> _intMap(dynamic v) =>
      v is Map ? v.map((k, e) => MapEntry(k.toString(), (e as num).toInt())) : <String, int>{};
  static List<String> _strList(dynamic v) => v is List ? v.map((e) => e.toString()).toList() : <String>[];
}
