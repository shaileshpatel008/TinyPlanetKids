import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_planet_kids/app/core/theme/kid_theme.dart';
import 'package:tiny_planet_kids/app/data/content/letter_strokes.dart';
import 'package:tiny_planet_kids/app/data/content/library.dart';
import 'package:tiny_planet_kids/app/data/content/words.dart';
import 'package:tiny_planet_kids/app/data/content/worlds.dart';
import 'package:tiny_planet_kids/app/data/models/activity.dart';
import 'package:tiny_planet_kids/app/data/models/child_profile.dart';
import 'package:tiny_planet_kids/app/modules/games/creative_games.dart';

void main() {
  test('every world has levels and unique activity ids', () {
    final ids = allActivities.map((a) => a.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final w in worlds) {
      expect(w.activities.length, greaterThanOrEqualTo(4), reason: w.id);
      for (var i = 0; i < w.activities.length; i++) {
        expect(w.activities[i].index, i);
      }
    }
    expect(allActivities.length, greaterThanOrEqualTo(80));
  });

  test('all traceable characters have stroke guides', () {
    for (final a in allActivities.where((a) => a.type == GameType.trace)) {
      for (final ch in a.param<String>('chars', '').split('')) {
        expect(glyphStrokes.containsKey(ch), isTrue, reason: 'missing strokes for $ch');
      }
    }
    for (final s in glyphStrokes.values.expand((e) => e)) {
      final r = resample(s, 0.035);
      expect(r.length, greaterThan(2));
      for (final p in r) {
        expect(p.dx, inInclusiveRange(-0.05, 1.05));
        expect(p.dy, inInclusiveRange(-0.05, 1.05));
      }
    }
  });

  test('phonics content covers the alphabet', () {
    for (final c in 'abcdefghijklmnopqrstuvwxyz'.split('')) {
      expect(letterSounds[c], isNotNull, reason: c);
      expect(wordsByLetter[c], isNotEmpty, reason: c);
    }
  });

  test('referenced stories, sort sets, routines, songs and pages exist', () {
    for (final a in allActivities) {
      switch (a.type) {
        case GameType.story:
          expect(stories.any((s) => s.id == a.param<String>('story', '')), isTrue, reason: a.id);
        case GameType.sorting:
          expect(sortSets.any((s) => s.id == a.param<String>('set', '')), isTrue, reason: a.id);
        case GameType.sequence:
          expect(routines.any((r) => r.id == a.param<String>('routine', '')), isTrue, reason: a.id);
        case GameType.coloring:
          expect(coloringPages.containsKey(a.param<String>('page', '')), isTrue, reason: a.id);
        case GameType.music:
          final s = a.param<String>('song', '');
          expect(s.isEmpty || songs.any((x) => x.id == s), isTrue, reason: a.id);
        default:
          break;
      }
    }
    for (final s in songs) {
      expect(s.notes.every((n) => n >= 0 && n < 8), isTrue);
    }
  });

  test('every theme asset exists on disk', () {
    final assets = <String>{
      for (final t in KidThemes.playable) ...[t.mascot('happy'), t.mascot('cheer'), t.mascot('sleepy'), for (final w in worldIds) t.worldArt(w)],
      for (final b in [...buddies, ...avatars]) b.asset,
      for (final t in KidThemes.playable) 'assets/${t.music}',
    };
    for (final a in assets) {
      expect(File(a).existsSync(), isTrue, reason: a);
    }
  });

  test('child profile survives a JSON round trip', () {
    final p = ChildProfile(id: '1', name: 'Mia', age: AgeGroup.big, avatar: 'fox', buddy: 'coco', themeId: 'dream_worlds', stars: 12)
      ..progress['abc_0'] = 3
      ..collectibles.add('c01')
      ..minutes['2026-11-27'] = 14;
    final q = ChildProfile.fromJson(p.toJson());
    expect(q.name, 'Mia');
    expect(q.age, AgeGroup.big);
    expect(q.starsFor('abc_0'), 3);
    expect(q.collectibles, ['c01']);
    expect(q.minutes['2026-11-27'], 14);
    expect(q.themeId, 'dream_worlds');
  });
}
