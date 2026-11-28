import '../models/activity.dart';
import 'library.dart';

/// The 8 learning worlds and their level trails. The first
/// `AppConfig.freeLevelsPerWorld` levels of every world are free.
const worldIds = ['abc', 'numbers', 'shapes', 'logic', 'creativity', 'music', 'world', 'life'];

final List<World> worlds = [
  World(id: 'abc', skill: 'Letters & phonics', activities: _abc()),
  World(id: 'numbers', skill: 'Numbers & counting', activities: _numbers()),
  World(id: 'shapes', skill: 'Shapes & colors', activities: _shapes()),
  World(id: 'logic', skill: 'Logic & memory', activities: _logic()),
  World(id: 'creativity', skill: 'Art & stories', activities: _creativity()),
  World(id: 'music', skill: 'Music & rhythm', activities: _music()),
  World(id: 'world', skill: 'Nature & science', activities: _science()),
  World(id: 'life', skill: 'Life skills', activities: _life()),
];

World worldById(String id) => worlds.firstWhere((w) => w.id == id);

Activity? activityById(String id) {
  for (final w in worlds) {
    for (final a in w.activities) {
      if (a.id == id) return a;
    }
  }
  return null;
}

List<Activity> get allActivities => [for (final w in worlds) ...w.activities];

class _B {
  _B(this.world);
  final String world;
  final list = <Activity>[];
  void add(GameType t, String title, [Map<String, Object> p = const {}]) {
    list.add(Activity(id: '${world}_${list.length}', worldId: world, index: list.length, type: t, title: title, params: p));
  }
}

List<Activity> _abc() {
  final b = _B('abc');
  const groups = [['A', 'B', 'C'], ['D', 'E', 'F'], ['G', 'H', 'I'], ['J', 'K', 'L'], ['M', 'N', 'O'], ['P', 'Q', 'R'], ['S', 'T', 'U'], ['V', 'W', 'X'], ['Y', 'Z']];
  for (var i = 0; i < groups.length; i++) {
    final g = groups[i];
    final label = '${g.first}–${g.last}';
    b.add(GameType.trace, 'Trace $label', {'chars': g.join()});
    b.add(GameType.soundMatch, 'Sounds $label', {'letters': g.join().toLowerCase()});
    b.add(GameType.bubbles, 'Pop ${g.first.toLowerCase()}', {'letter': g.first.toLowerCase()});
    if (i.isEven) b.add(GameType.buildWord, 'Build words', {'set': i});
    if (i % 3 == 1) b.add(GameType.story, 'Story time', {'story': stories[(i ~/ 3) % stories.length].id});
  }
  return b.list;
}

List<Activity> _numbers() {
  final b = _B('numbers');
  b.add(GameType.counting, 'Count to 5', {'max': 5});
  b.add(GameType.trace, 'Trace 1 2 3', {'chars': '123'});
  b.add(GameType.counting, 'Counting fun', {'max': 7});
  b.add(GameType.trace, 'Trace 4 5 6', {'chars': '456'});
  b.add(GameType.addition, 'Add it up', {'max': 5});
  b.add(GameType.trace, 'Trace 7 8 9 0', {'chars': '7890'});
  b.add(GameType.counting, 'Count to 10', {'max': 10});
  b.add(GameType.addition, 'Adding stars', {'max': 8});
  b.add(GameType.pattern, 'Number patterns', {'numbers': true});
  b.add(GameType.counting, 'Big counting', {'max': 15});
  b.add(GameType.addition, 'Add to 10', {'max': 10});
  return b.list;
}

List<Activity> _shapes() {
  final b = _B('shapes');
  b.add(GameType.shapeSort, 'Shape homes', {'set': 0});
  b.add(GameType.colorMix, 'Mix colors', {'round': 0});
  b.add(GameType.shapeSort, 'More shapes', {'set': 1});
  b.add(GameType.memory, 'Color pairs', {'deck': 'colors'});
  b.add(GameType.colorMix, 'Color magic', {'round': 1});
  b.add(GameType.shapeSort, 'Shape master', {'set': 2});
  b.add(GameType.pattern, 'Shape patterns', {'shapes': true});
  return b.list;
}

List<Activity> _logic() {
  final b = _B('logic');
  b.add(GameType.memory, 'Memory match', {'deck': 'animals'});
  b.add(GameType.pattern, 'What comes next?', {});
  b.add(GameType.maze, 'Bunny maze', {'seed': 1});
  b.add(GameType.jigsaw, 'Picture puzzle', {'scene': 0});
  b.add(GameType.memory, 'Food memory', {'deck': 'food'});
  b.add(GameType.maze, 'Twisty maze', {'seed': 7});
  b.add(GameType.pattern, 'Tricky patterns', {'hard': true});
  b.add(GameType.jigsaw, 'Sunny puzzle', {'scene': 1});
  b.add(GameType.maze, 'Giant maze', {'seed': 13, 'bigger': true});
  b.add(GameType.jigsaw, 'Night puzzle', {'scene': 2});
  return b.list;
}

List<Activity> _creativity() {
  final b = _B('creativity');
  b.add(GameType.coloring, 'Color the turtle', {'page': 'turtle'});
  b.add(GameType.story, 'Rainbow garden', {'story': 'rainbow_garden'});
  b.add(GameType.coloring, 'Color the rocket', {'page': 'rocket'});
  b.add(GameType.coloring, 'Color the house', {'page': 'house'});
  b.add(GameType.story, 'Blue balloon', {'story': 'blue_balloon'});
  b.add(GameType.coloring, 'Color the fish', {'page': 'fish'});
  return b.list;
}

List<Activity> _music() {
  final b = _B('music');
  b.add(GameType.music, 'Free play', {'song': ''});
  b.add(GameType.music, 'Twinkle, Twinkle', {'song': 'twinkle'});
  b.add(GameType.music, 'Hot Cross Buns', {'song': 'buns'});
  b.add(GameType.music, 'Mary\'s Lamb', {'song': 'mary'});
  b.add(GameType.story, 'Good night song', {'story': 'sleepy_moon'});
  return b.list;
}

List<Activity> _science() {
  final b = _B('world');
  b.add(GameType.sorting, 'Animal homes', {'set': 'homes'});
  b.add(GameType.sorting, 'Fruits & veggies', {'set': 'food'});
  b.add(GameType.sorting, 'Weather wear', {'set': 'weather'});
  b.add(GameType.sorting, 'Day & night', {'set': 'daynight'});
  b.add(GameType.memory, 'Nature memory', {'deck': 'nature'});
  return b.list;
}

List<Activity> _life() {
  final b = _B('life');
  b.add(GameType.sequence, 'Brush teeth', {'routine': 'teeth'});
  b.add(GameType.sequence, 'Wash hands', {'routine': 'hands'});
  b.add(GameType.sequence, 'Get dressed', {'routine': 'dressed'});
  b.add(GameType.sequence, 'Grow a plant', {'routine': 'seed'});
  b.add(GameType.sequence, 'Bedtime', {'routine': 'bedtime'});
  return b.list;
}
