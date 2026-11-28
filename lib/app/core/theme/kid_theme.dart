import 'package:flutter/material.dart';

enum Backdrop { starfield, aurora }

/// A complete "look" for the app. Game logic, content and progress are
/// shared – a theme only changes colors, characters, world art, music and
/// reward styling. Add a new premium theme by adding one entry to [KidThemes].
class KidTheme {
  const KidTheme({
    required this.id,
    required this.name,
    required this.tagline,
    required this.premium,
    this.comingSoon = false,
    required this.bg,
    required this.bgDeep,
    required this.onBg,
    required this.onBgMuted,
    required this.accent,
    required this.accentShadow,
    required this.onAccent,
    required this.ink,
    required this.panel,
    required this.panelBorder,
    required this.onPanel,
    required this.blobs,
    required this.backdrop,
    required this.glass,
    required this.mascotName,
    required this.mascotPrefix,
    required this.worldNames,
    required this.worldColors,
    required this.worldArtPrefix,
    required this.collectibleName,
    required this.music,
    required this.usesBuddies,
    required this.previewEmoji,
  });

  final String id;
  final String name;
  final String tagline;
  final bool premium;
  final bool comingSoon;

  final Color bg;
  final Color bgDeep;
  final Color onBg;
  final Color onBgMuted;
  final Color accent;
  final Color accentShadow;
  final Color onAccent;
  final Color ink;

  /// Cards / panels on top of the background.
  final Color panel;
  final Color panelBorder;
  final Color onPanel;

  /// Soft moving color blobs (aurora) or twinkle tint (starfield).
  final List<Color> blobs;
  final Backdrop backdrop;

  /// Frosted-glass panels (Dream Worlds) vs solid cards (Tiny Planet).
  final bool glass;

  final String mascotName;

  /// `pip` -> assets/svg/pip_happy.svg, pip_cheer.svg, pip_sleepy.svg
  final String mascotPrefix;
  final Map<String, String> worldNames;
  final Map<String, Color> worldColors;

  /// `planet` -> assets/svg/planet_abc.svg ...
  final String worldArtPrefix;

  /// "Stickers" or "Dream Cards".
  final String collectibleName;
  final String music;

  /// Dream Worlds lets the child pick a buddy; Tiny Planet uses avatars.
  final bool usesBuddies;
  final String previewEmoji;

  String mascot([String mood = 'happy']) => 'assets/svg/${mascotPrefix}_$mood.svg';
  String worldArt(String worldId) => 'assets/svg/${worldArtPrefix}_$worldId.svg';
  String worldName(String id) => worldNames[id] ?? id;
  Color worldColor(String id) => worldColors[id] ?? accent;

  TextStyle display(double size, {Color? color, FontWeight weight = FontWeight.w700}) =>
      TextStyle(fontFamily: 'Fredoka', fontSize: size, fontWeight: weight, color: color ?? onBg, height: 1.1);
  TextStyle body(double size, {Color? color, FontWeight weight = FontWeight.w700}) =>
      TextStyle(fontFamily: 'Nunito', fontSize: size, fontWeight: weight, color: color ?? onBg, height: 1.3);
}

class KidThemes {
  KidThemes._();

  static const _worldIds = ['abc', 'numbers', 'shapes', 'logic', 'creativity', 'music', 'world', 'life'];

  static const tinyPlanet = KidTheme(
    id: 'tiny_planet',
    name: 'Tiny Planet',
    tagline: 'Bright cartoon planets with Pip',
    premium: false,
    bg: Color(0xFF2B2F77),
    bgDeep: Color(0xFF1E2160),
    onBg: Colors.white,
    onBgMuted: Color(0xFFC9CCF5),
    accent: Color(0xFFFFC83D),
    accentShadow: Color(0xFFD99B12),
    onAccent: Color(0xFF1B2250),
    ink: Color(0xFF1B2250),
    panel: Colors.white,
    panelBorder: Color(0xFFE1E4F2),
    onPanel: Color(0xFF1B2250),
    blobs: [Color(0xFFFFE58A), Color(0xFFFFFFFF)],
    backdrop: Backdrop.starfield,
    glass: false,
    mascotName: 'Pip',
    mascotPrefix: 'pip',
    worldArtPrefix: 'planet',
    collectibleName: 'Stickers',
    music: 'audio/music_tinyplanet.wav',
    usesBuddies: false,
    previewEmoji: '🪐',
    worldNames: {
      'abc': 'ABC & Phonics', 'numbers': 'Numbers & Math', 'shapes': 'Shapes & Colors', 'logic': 'Logic & Puzzles',
      'creativity': 'Creativity', 'music': 'Music', 'world': 'World & Science', 'life': 'Life Skills',
    },
    worldColors: {
      'abc': Color(0xFFFF7A59), 'numbers': Color(0xFFFFC83D), 'shapes': Color(0xFF2EC4B6), 'logic': Color(0xFF8E7CFF),
      'creativity': Color(0xFFFF6FAE), 'music': Color(0xFFB07CFF), 'world': Color(0xFF4DA3FF), 'life': Color(0xFF6BCB77),
    },
  );

  static const dreamWorlds = KidTheme(
    id: 'dream_worlds',
    name: 'Dream Worlds',
    tagline: 'Magical floating worlds with Luma',
    premium: true,
    bg: Color(0xFF241A45),
    bgDeep: Color(0xFF1A1236),
    onBg: Colors.white,
    onBgMuted: Color(0xFFE6DEFF),
    accent: Color(0xFFFFD777),
    accentShadow: Color(0xFFD69628),
    onAccent: Color(0xFF2A1B4D),
    ink: Color(0xFF2A1B4D),
    panel: Color(0x24FFFFFF),
    panelBorder: Color(0x55FFFFFF),
    onPanel: Colors.white,
    blobs: [Color(0xFFFF8FB8), Color(0xFF8C74F0), Color(0xFF5FE0C8)],
    backdrop: Backdrop.aurora,
    glass: true,
    mascotName: 'Luma',
    mascotPrefix: 'luma',
    worldArtPrefix: 'world',
    collectibleName: 'Dream Cards',
    music: 'audio/music_dreamworlds.wav',
    usesBuddies: true,
    previewEmoji: '🐉',
    worldNames: {
      'abc': 'Alphabet Isle', 'numbers': 'Number Peaks', 'shapes': 'Crystal Bay', 'logic': 'Puzzle Castle',
      'creativity': 'Art Garden', 'music': 'Melody Cove', 'world': 'Wild Woods', 'life': 'Cozy Village',
    },
    worldColors: {
      'abc': Color(0xFFFF8F7A), 'numbers': Color(0xFFF2B33D), 'shapes': Color(0xFF2FB6A0), 'logic': Color(0xFF8C74F0),
      'creativity': Color(0xFFF06A9E), 'music': Color(0xFF4C8FE0), 'world': Color(0xFF3FA35A), 'life': Color(0xFFF08A3E),
    },
  );

  /// Future premium themes – shown as "Coming soon" in the theme picker.
  static final oceanKingdom = _comingSoon('ocean_kingdom', 'Ocean Kingdom', 'Mermaids, whales and coral castles', const Color(0xFF0E4B6E), '🐳');
  static final dinoValley = _comingSoon('dino_valley', 'Dino Valley', 'Friendly dinosaurs and volcano fun', const Color(0xFF2F5A2A), '🦕');
  static final candyLand = _comingSoon('candy_land', 'Candy Land', 'Sweet hills and gummy friends', const Color(0xFF8A2E6B), '🍭');

  static KidTheme _comingSoon(String id, String name, String tagline, Color bg, String emoji) => KidTheme(
        id: id,
        name: name,
        tagline: tagline,
        premium: true,
        comingSoon: true,
        bg: bg,
        bgDeep: bg,
        onBg: Colors.white,
        onBgMuted: Colors.white70,
        accent: tinyPlanet.accent,
        accentShadow: tinyPlanet.accentShadow,
        onAccent: tinyPlanet.onAccent,
        ink: tinyPlanet.ink,
        panel: Colors.white,
        panelBorder: tinyPlanet.panelBorder,
        onPanel: tinyPlanet.ink,
        blobs: const [Colors.white],
        backdrop: Backdrop.starfield,
        glass: false,
        mascotName: 'Pip',
        mascotPrefix: 'pip',
        worldArtPrefix: 'planet',
        collectibleName: 'Stickers',
        music: tinyPlanet.music,
        usesBuddies: false,
        previewEmoji: emoji,
        worldNames: tinyPlanet.worldNames,
        worldColors: tinyPlanet.worldColors,
      );

  static List<KidTheme> get all => [tinyPlanet, dreamWorlds, oceanKingdom, dinoValley, candyLand];
  static List<KidTheme> get playable => all.where((t) => !t.comingSoon).toList();
  static KidTheme byId(String id) => playable.firstWhere((t) => t.id == id, orElse: () => tinyPlanet);
  static List<String> get worldIds => _worldIds;
}

/// Buddies (Dream Worlds) and avatars (Tiny Planet).
class Buddy {
  const Buddy(this.id, this.name, this.asset, this.tagline, this.color);
  final String id;
  final String name;
  final String asset;
  final String tagline;
  final Color color;
}

const buddies = [
  Buddy('luma', 'Luma', 'assets/svg/luma_happy.svg', 'A baby star-dragon who loves to explore', Color(0xFFB9A6FF)),
  Buddy('hoot', 'Prof. Hoot', 'assets/svg/hoot.svg', 'A wise owl who knows every letter', Color(0xFF7DB8EC)),
  Buddy('coco', 'Coco', 'assets/svg/coco.svg', 'A clever fox who counts everything', Color(0xFFFF9E62)),
  Buddy('mimi', 'Mimi', 'assets/svg/mimi.svg', 'A gentle bunny who loves art & music', Color(0xFFFF8FB8)),
];

const avatars = [
  Buddy('pip', 'Pip', 'assets/svg/avatar_pip.svg', '', Color(0xFFC9F2E1)),
  Buddy('bunny', 'Bunny', 'assets/svg/avatar_bunny.svg', '', Color(0xFFFFE3EC)),
  Buddy('bear', 'Bear', 'assets/svg/avatar_bear.svg', '', Color(0xFFFFEAD2)),
  Buddy('fox', 'Fox', 'assets/svg/avatar_fox.svg', '', Color(0xFFFFE0D1)),
  Buddy('kitty', 'Kitty', 'assets/svg/avatar_kitty.svg', '', Color(0xFFECE8FF)),
  Buddy('panda', 'Panda', 'assets/svg/avatar_panda.svg', '', Color(0xFFE6ECF5)),
];

Buddy buddyById(String id) => buddies.firstWhere((b) => b.id == id, orElse: () => buddies.first);
Buddy avatarById(String id) => avatars.firstWhere((b) => b.id == id, orElse: () => avatars[1]);
