import '../data/models/activity.dart';

abstract class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const whoPlaying = '/who-is-playing';
  static const home = '/home';
  static const world = '/world';
  static const celebration = '/celebration';
  static const collection = '/collection';
  static const wardrobe = '/wardrobe';
  static const themes = '/themes';
  static const paywall = '/paywall';
  static const timeUp = '/time-up';
  static const parent = '/parent';
  static const legal = '/legal';

  static String game(GameType t) => '/game/${t.name}';
}
