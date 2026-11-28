import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../data/content/worlds.dart';
import '../../data/models/activity.dart';
import '../../data/services/access.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/purchase_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/tts_service.dart';
import '../../routes/app_routes.dart';

enum NodeState { done, current, open, locked, premium }

class WorldController extends GetxController {
  late final World world = worldById(Get.arguments as String? ?? 'abc');
  final freePlay = false.obs;
  final scroll = ScrollController();

  @override
  void onReady() {
    super.onReady();
    TtsService.to.say('Welcome to ${ThemeService.to.t.worldName(world.id)}!');
    // Scroll so the current level is visible.
    final i = currentIndex;
    if (i > 2 && scroll.hasClients) {
      scroll.animateTo(math.min(scroll.position.maxScrollExtent, (i - 2) * 118.r), duration: 700.ms, curve: Curves.easeOutCubic);
    }
  }

  int get currentIndex {
    final p = ProfileService.to.me;
    final i = world.activities.indexWhere((a) => !p.isDone(a.id));
    return i < 0 ? world.activities.length - 1 : i;
  }

  NodeState stateOf(Activity a) {
    final p = ProfileService.to.me;
    if (!Access.canPlay(a)) return NodeState.premium;
    if (p.isDone(a.id)) return NodeState.done;
    final cur = currentIndex;
    if (a.index == cur) return NodeState.current;
    if (freePlay.value) return NodeState.open;
    return a.index < cur ? NodeState.open : NodeState.locked;
  }

  Future<void> open(Activity a) async {
    switch (stateOf(a)) {
      case NodeState.premium:
        AudioService.to.play(Sfx.tap);
        TtsService.to.say('This one is for members. Ask a grown-up!');
        await Access.openPaywall(reason: 'This level is part of the membership. To see options, please answer:');
      case NodeState.locked:
        AudioService.to.play(Sfx.wrong, volume: 0.5);
        TtsService.to.say('Finish the glowing level first!');
      default:
        AudioService.to.play(Sfx.whoosh);
        await Get.toNamed(Routes.game(a.type), arguments: a);
        update();
    }
  }

  @override
  void onClose() {
    scroll.dispose();
    super.onClose();
  }
}

class WorldView extends GetView<WorldController> {
  const WorldView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final w = controller.world;
    final color = t.worldColor(w.id);
    return Scaffold(
      body: KidBackground(
        tint: color,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12.r, 8.r, 12.r, 0),
                child: Row(children: [
                  RoundButton(icon: Icons.arrow_back_rounded, label: 'Back to map', onTap: Get.back),
                  SizedBox(width: 10.r),
                  SvgPicture.asset(t.worldArt(w.id), width: 46.r),
                  SizedBox(width: 8.r),
                  Expanded(child: kidTitle(t.worldName(w.id), size: 26, maxLines: 1)),
                  Obx(() {
                    final p = ProfileService.to.current.value!;
                    final got = w.activities.fold<int>(0, (s, a) => s + p.starsFor(a.id));
                    return InfoPill(label: '$got of ${w.activities.length * 3} stars', child: Row(children: [StarIcon(size: 20.r), SizedBox(width: 6.r), kidTitle('$got/${w.activities.length * 3}', size: 16)]));
                  }),
                  SizedBox(width: 10.r),
                  Obx(() => _ModeToggle(free: controller.freePlay.value, onChanged: (v) => controller.freePlay.value = v)),
                ]),
              ),
              Expanded(
                child: Obx(() {
                  // Rebuild when progress / membership change.
                  ProfileService.to.current.value;
                  PurchaseService.to.isPremium.value;
                  final free = controller.freePlay.value;
                  return GetBuilder<WorldController>(
                    builder: (_) => AnimatedSwitcher(
                      duration: 300.ms,
                      child: free ? _Grid(key: const ValueKey('grid'), c: controller) : _Trail(key: const ValueKey('trail'), c: controller),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.free, required this.onChanged});
  final bool free;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    Widget seg(String label, IconData icon, bool on, VoidCallback tap) => Bouncy(
          onTap: tap,
          semanticLabel: label,
          child: AnimatedContainer(
            duration: 200.ms,
            height: 40.r,
            padding: EdgeInsets.symmetric(horizontal: 12.r),
            decoration: BoxDecoration(color: on ? t.accent : Colors.transparent, borderRadius: BorderRadius.circular(999)),
            child: Row(children: [Icon(icon, size: 18.r, color: on ? t.onAccent : Colors.white), SizedBox(width: 4.r), Text(label, style: t.body(13.r, color: on ? t.onAccent : Colors.white, weight: FontWeight.w800))]),
          ),
        );
    return Container(
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999), border: Border.all(color: Colors.white30)),
      child: Row(children: [
        seg('Trail', Icons.route_rounded, !free, () => onChanged(false)),
        seg('Free play', Icons.grid_view_rounded, free, () => onChanged(true)),
      ]),
    );
  }
}

/// Winding glowing trail of levels (scrolls sideways).
class _Trail extends StatelessWidget {
  const _Trail({super.key, required this.c});
  final WorldController c;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final acts = c.world.activities;
    final step = 118.r;
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight;
      double yOf(int i) => h * (0.5 + 0.26 * math.sin(i * 1.1));
      final width = 90.r + step * acts.length;
      return SingleChildScrollView(
        controller: c.scroll,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: SizedBox(
          width: width,
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: Size(width, h),
                painter: _PathPainter([for (var i = 0; i < acts.length; i++) Offset(70.r + i * step, yOf(i))], c.currentIndex, t.accent),
              ),
              for (final a in acts)
                Positioned(
                  left: 70.r + a.index * step - 40.r,
                  top: yOf(a.index) - 40.r,
                  child: _Node(a: a, state: c.stateOf(a), onTap: () => c.open(a)).animate().fadeIn(delay: (40 * a.index).ms).scaleXY(begin: 0.5, end: 1, curve: Curves.easeOutBack),
                ),
              Positioned(
                left: 70.r + c.currentIndex * step + 34.r,
                top: yOf(c.currentIndex) - 74.r,
                child: IgnorePointer(child: Character(t.mascot('happy'), size: 64.r, idle: Idle.bounce)),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.a, required this.state, required this.onTap});
  final Activity a;
  final NodeState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final p = ProfileService.to.me;
    final size = (state == NodeState.current ? 80 : 66).r;
    final (Color bg, Color border) = switch (state) {
      NodeState.done => (t.accent, Colors.white),
      NodeState.current => (Colors.white, t.accent),
      NodeState.open => (t.worldColor(a.worldId), Colors.white),
      NodeState.locked || NodeState.premium => (Colors.white.withValues(alpha: 0.14), Colors.white38),
    };
    Widget circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 3.r),
        boxShadow: [
          if (state != NodeState.locked && state != NodeState.premium) BoxShadow(color: bg.withValues(alpha: t.glass ? 0.7 : 0.4), blurRadius: t.glass ? 22.r : 0, offset: t.glass ? Offset.zero : Offset(0, 5.r)),
        ],
      ),
      alignment: Alignment.center,
      child: switch (state) {
        NodeState.premium => Icon(Icons.lock_rounded, color: t.accent, size: 26.r),
        NodeState.locked => Icon(Icons.lock_outline_rounded, color: Colors.white70, size: 24.r),
        _ => Emo(a.type.glyph, size: size * 0.42),
      },
    );
    if (state == NodeState.current) {
      circle = circle.animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(end: 1.08, duration: 800.ms, curve: Curves.easeInOut);
    }
    return Bouncy(
      onTap: onTap,
      sound: null,
      semanticLabel: '${a.title}${state == NodeState.premium ? ', members only' : state == NodeState.done ? ', finished' : ''}',
      child: SizedBox(
        width: 80.r,
        height: 112.r,
        child: Column(children: [
          SizedBox(height: 80.r, child: Center(child: circle)),
          if (state == NodeState.done) StarRow(stars: p.starsFor(a.id), size: 14),
          SizedBox(
            width: 110.r,
            child: Text(a.title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.visible, softWrap: false, style: t.body(11.5.r, color: Colors.white, weight: FontWeight.w800)),
          ),
        ]),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.pts, this.current, this.color);
  final List<Offset> pts;
  final int current;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (pts.length < 2) return;
    Path build(int from, int to) {
      final p = Path()..moveTo(pts[from].dx, pts[from].dy);
      for (var i = from + 1; i <= to; i++) {
        final a = pts[i - 1], b = pts[i];
        final mid = (a.dx + b.dx) / 2;
        p.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
      }
      return p;
    }

    canvas.drawPath(build(0, pts.length - 1), Paint()..color = Colors.white.withValues(alpha: 0.15)..strokeWidth = 20..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
    if (current > 0) {
      canvas.drawPath(build(0, current), Paint()..color = color..strokeWidth = 6..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_PathPainter o) => o.current != current || o.pts.length != pts.length;
}

/// Free play: every level as a card, play any open one.
class _Grid extends StatelessWidget {
  const _Grid({super.key, required this.c});
  final WorldController c;

  @override
  Widget build(BuildContext context) {
    final t = ThemeService.to.t;
    final p = ProfileService.to.me;
    final cols = R.isTablet ? 6 : 5;
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16.r, 12.r, 16.r, 16.r),
      physics: const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 12.r, crossAxisSpacing: 12.r, childAspectRatio: 0.95),
      itemCount: c.world.activities.length,
      itemBuilder: (_, i) {
        final a = c.world.activities[i];
        final locked = !Access.canPlay(a);
        return Bouncy(
          onTap: () => c.open(a),
          sound: null,
          semanticLabel: '${a.title}${locked ? ', members only' : ''}',
          child: Panel(
            padding: EdgeInsets.all(8.r),
            radius: 22,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(color: t.worldColor(a.worldId).withValues(alpha: locked ? 0.25 : 0.55), borderRadius: BorderRadius.circular(16.r)),
                    child: Stack(alignment: Alignment.center, children: [
                      Emo(a.type.glyph, size: 40.r),
                      if (locked)
                        Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: BoxDecoration(color: t.ink, shape: BoxShape.circle),
                          child: Icon(Icons.lock_rounded, color: t.accent, size: 20.r),
                        ),
                    ]),
                  ),
                ),
                SizedBox(height: 6.r),
                Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.display(14.r, color: t.onPanel, weight: FontWeight.w600)),
                locked ? Text('Ask a grown-up', style: t.body(11.r, color: t.glass ? t.accent : const Color(0xFF4B4FD1), weight: FontWeight.w800)) : StarRow(stars: p.starsFor(a.id), size: 14),
              ],
            ),
          ),
        ).animate().fadeIn(delay: (25 * i).ms).moveY(begin: 16, end: 0);
      },
    );
  }
}
