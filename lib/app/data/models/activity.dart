enum GameType {
  trace,
  soundMatch,
  bubbles,
  buildWord,
  story,
  counting,
  addition,
  shapeSort,
  colorMix,
  memory,
  pattern,
  maze,
  jigsaw,
  coloring,
  music,
  sorting,
  sequence,
}

extension GameTypeX on GameType {
  /// Icon glyph shown on level nodes / cards.
  String get glyph => switch (this) {
        GameType.trace => '✏️',
        GameType.soundMatch => '👂',
        GameType.bubbles => '🫧',
        GameType.buildWord => '🔤',
        GameType.story => '📖',
        GameType.counting => '🔢',
        GameType.addition => '➕',
        GameType.shapeSort => '🔷',
        GameType.colorMix => '🎨',
        GameType.memory => '🃏',
        GameType.pattern => '🧩',
        GameType.maze => '🌀',
        GameType.jigsaw => '🧩',
        GameType.coloring => '🖍️',
        GameType.music => '🎵',
        GameType.sorting => '🧺',
        GameType.sequence => '🪥',
      };
}

/// One playable level inside a world.
class Activity {
  const Activity({
    required this.id,
    required this.worldId,
    required this.index,
    required this.type,
    required this.title,
    this.params = const {},
  });

  final String id;
  final String worldId;

  /// Position inside the world (0-based). The first few are free.
  final int index;
  final GameType type;
  final String title;
  final Map<String, Object> params;

  T param<T>(String key, T fallback) {
    final v = params[key];
    return v is T ? v : fallback;
  }
}

class World {
  const World({
    required this.id,
    required this.skill,
    required this.activities,
  });

  final String id;

  /// Parent-facing skill name, e.g. "Letters & phonics".
  final String skill;
  final List<Activity> activities;
}
