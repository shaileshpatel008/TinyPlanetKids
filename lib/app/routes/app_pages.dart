import 'package:get/get.dart';

import '../data/models/activity.dart';
import '../modules/games/creative_games.dart';
import '../modules/games/logic_games.dart';
import '../modules/games/math_games.dart';
import '../modules/games/phonics_games.dart';
import '../modules/games/shapes_games.dart';
import '../modules/games/story_game.dart';
import '../modules/games/trace_game.dart';
import '../modules/home/home_view.dart';
import '../modules/onboarding/onboarding_controller.dart';
import '../modules/onboarding/onboarding_view.dart';
import '../modules/parent/legal_view.dart';
import '../modules/parent/parent_controller.dart';
import '../modules/parent/parent_view.dart';
import '../modules/paywall/paywall_view.dart';
import '../modules/profiles/who_playing_view.dart';
import '../modules/rewards/celebration_view.dart';
import '../modules/rewards/collection_view.dart';
import '../modules/rewards/wardrobe_view.dart';
import '../modules/splash/splash_view.dart';
import '../modules/themes/themes_view.dart';
import '../modules/time_up/time_up_view.dart';
import '../modules/world/world_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static GetPage _game<C extends GetxController>(GameType t, GetPage Function(String) build) => build(Routes.game(t));

  static final pages = <GetPage>[
    GetPage(name: Routes.splash, page: () => const SplashView(), binding: BindingsBuilder.put(() => SplashController())),
    GetPage(name: Routes.onboarding, page: () => const OnboardingView(), binding: BindingsBuilder(() => Get.lazyPut(() => OnboardingController()))),
    GetPage(name: Routes.whoPlaying, page: () => const WhoPlayingView()),
    GetPage(name: Routes.home, page: () => const HomeView(), binding: BindingsBuilder(() => Get.lazyPut(() => HomeController()))),
    GetPage(name: Routes.world, page: () => const WorldView(), binding: BindingsBuilder(() => Get.lazyPut(() => WorldController())), transition: Transition.zoom),
    GetPage(name: Routes.celebration, page: () => const CelebrationView(), binding: BindingsBuilder(() => Get.lazyPut(() => CelebrationController())), transition: Transition.zoom),
    GetPage(name: Routes.collection, page: () => const CollectionView(), transition: Transition.downToUp),
    GetPage(name: Routes.wardrobe, page: () => const WardrobeView(), transition: Transition.downToUp),
    GetPage(name: Routes.themes, page: () => const ThemesView(), transition: Transition.downToUp),
    GetPage(name: Routes.paywall, page: () => const PaywallView(), binding: BindingsBuilder(() => Get.lazyPut(() => PaywallController())), transition: Transition.downToUp),
    GetPage(name: Routes.timeUp, page: () => const TimeUpView()),
    GetPage(name: Routes.parent, page: () => const ParentView(), binding: BindingsBuilder(() => Get.lazyPut(() => ParentController()))),
    GetPage(name: Routes.legal, page: () => const LegalView()),

    // ---- Games ----
    _game(GameType.trace, (n) => GetPage(name: n, page: () => const TraceView(), binding: BindingsBuilder(() => Get.lazyPut(() => TraceController())))),
    _game(GameType.soundMatch, (n) => GetPage(name: n, page: () => const SoundMatchView(), binding: BindingsBuilder(() => Get.lazyPut(() => SoundMatchController())))),
    _game(GameType.bubbles, (n) => GetPage(name: n, page: () => const BubblesView(), binding: BindingsBuilder(() => Get.lazyPut(() => BubblesController())))),
    _game(GameType.buildWord, (n) => GetPage(name: n, page: () => const BuildWordView(), binding: BindingsBuilder(() => Get.lazyPut(() => BuildWordController())))),
    _game(GameType.story, (n) => GetPage(name: n, page: () => const StoryView(), binding: BindingsBuilder(() => Get.lazyPut(() => StoryController())))),
    _game(GameType.counting, (n) => GetPage(name: n, page: () => const CountingView(), binding: BindingsBuilder(() => Get.lazyPut(() => CountingController())))),
    _game(GameType.addition, (n) => GetPage(name: n, page: () => const AdditionView(), binding: BindingsBuilder(() => Get.lazyPut(() => AdditionController())))),
    _game(GameType.shapeSort, (n) => GetPage(name: n, page: () => const ShapeSortView(), binding: BindingsBuilder(() => Get.lazyPut(() => ShapeSortController())))),
    _game(GameType.colorMix, (n) => GetPage(name: n, page: () => const ColorMixView(), binding: BindingsBuilder(() => Get.lazyPut(() => ColorMixController())))),
    _game(GameType.memory, (n) => GetPage(name: n, page: () => const MemoryView(), binding: BindingsBuilder(() => Get.lazyPut(() => MemoryController())))),
    _game(GameType.pattern, (n) => GetPage(name: n, page: () => const PatternView(), binding: BindingsBuilder(() => Get.lazyPut(() => PatternController())))),
    _game(GameType.maze, (n) => GetPage(name: n, page: () => const MazeView(), binding: BindingsBuilder(() => Get.lazyPut(() => MazeController())))),
    _game(GameType.jigsaw, (n) => GetPage(name: n, page: () => const JigsawView(), binding: BindingsBuilder(() => Get.lazyPut(() => JigsawController())))),
    _game(GameType.coloring, (n) => GetPage(name: n, page: () => const ColoringView(), binding: BindingsBuilder(() => Get.lazyPut(() => ColoringController())))),
    _game(GameType.music, (n) => GetPage(name: n, page: () => const MusicView(), binding: BindingsBuilder(() => Get.lazyPut(() => MusicController())))),
    _game(GameType.sorting, (n) => GetPage(name: n, page: () => const SortingView(), binding: BindingsBuilder(() => Get.lazyPut(() => SortingController())))),
    _game(GameType.sequence, (n) => GetPage(name: n, page: () => const SequenceView(), binding: BindingsBuilder(() => Get.lazyPut(() => SequenceController())))),
  ];
}
