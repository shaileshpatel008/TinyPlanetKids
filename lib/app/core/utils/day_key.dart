/// `yyyy-mm-dd` keys used to store per-day stats.
String dayKey([DateTime? d]) {
  final t = d ?? DateTime.now();
  return '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
}

/// The last [n] day keys, oldest first (today is last).
List<String> lastDays(int n) {
  final now = DateTime.now();
  return List.generate(n, (i) => dayKey(now.subtract(Duration(days: n - 1 - i))));
}

const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String weekdayOfKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return weekdayShort[DateTime(p[0], p[1], p[2]).weekday - 1];
}
