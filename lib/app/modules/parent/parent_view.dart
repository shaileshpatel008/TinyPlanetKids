import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/kid_theme.dart';
import '../../core/utils/day_key.dart';
import '../../core/utils/responsive.dart';
import '../../data/content/worlds.dart';
import '../../data/models/child_profile.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/purchase_service.dart';
import '../../data/services/review_service.dart';
import '../../data/services/settings_service.dart';
import '../../routes/app_routes.dart';
import 'parent_controller.dart';

/// Calm, adult-styled area. Everything here is behind the parental gate.
const _ink = Color(0xFF1B2250);
const _muted = Color(0xFF5A607F);
const _accent = Color(0xFF4B4FD1);
const _bg = Color(0xFFF6F7FB);
const _line = Color(0xFFE6E8F2);

TextStyle _f(double s, {Color c = _ink, FontWeight w = FontWeight.w700, bool display = false}) =>
    TextStyle(fontFamily: display ? 'Fredoka' : 'Nunito', fontSize: s.r, color: c, fontWeight: w, height: 1.25);

class ParentView extends GetView<ParentController> {
  const ParentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Row(
          children: [
            _Rail(c: controller),
            Expanded(
              child: Obx(() => AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                      key: ValueKey(controller.tab.value),
                      child: switch (controller.tab.value) {
                        ParentTab.overview => _Overview(c: controller),
                        ParentTab.children => _Children(c: controller),
                        ParentTab.screenTime => const _ScreenTime(),
                        ParentTab.membership => _Membership(c: controller),
                        ParentTab.settings => _Settings(c: controller),
                      },
                    ),
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.c});
  final ParentController c;

  @override
  Widget build(BuildContext context) {
    final items = [
      (ParentTab.overview, Icons.dashboard_rounded, 'Progress'),
      (ParentTab.children, Icons.family_restroom_rounded, 'Children'),
      (ParentTab.screenTime, Icons.timer_rounded, 'Screen time'),
      (ParentTab.membership, Icons.workspace_premium_rounded, 'Membership'),
      (ParentTab.settings, Icons.settings_rounded, 'Settings'),
    ];
    return Container(
      width: 186.r,
      decoration: const BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: _line))),
      padding: EdgeInsets.fromLTRB(10.r, 12.r, 10.r, 12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            SvgPicture.asset('assets/svg/avatar_pip.svg', width: 28.r),
            SizedBox(width: 8.r),
            Flexible(child: Text('Parent Zone', maxLines: 1, overflow: TextOverflow.ellipsis, style: _f(17, display: true))),
          ]),
          SizedBox(height: 12.r),
          Expanded(
            child: SingleChildScrollView(
              child: Obx(() => Column(
                    children: [
                      for (final it in items)
                        Padding(
                          padding: EdgeInsets.only(bottom: 4.r),
                          child: Material(
                            color: c.tab.value == it.$1 ? const Color(0xFFECEBFF) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12.r),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12.r),
                              onTap: () => c.tab.value = it.$1,
                              child: Container(
                                height: 44.r,
                                padding: EdgeInsets.symmetric(horizontal: 10.r),
                                child: Row(children: [
                                  Icon(it.$2, size: 19.r, color: c.tab.value == it.$1 ? _accent : const Color(0xFF3E4466)),
                                  SizedBox(width: 10.r),
                                  Expanded(child: Text(it.$3, style: _f(13.5, c: c.tab.value == it.$1 ? _accent : const Color(0xFF3E4466), w: FontWeight.w800))),
                                ]),
                              ),
                            ),
                          ),
                        ),
                    ],
                  )),
            ),
          ),
          SizedBox(
            height: 46.r,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFFC83D), foregroundColor: _ink, shape: const StadiumBorder()),
              onPressed: () => Get.offAllNamed(ProfileService.to.profiles.length > 1 ? Routes.whoPlaying : Routes.home),
              icon: Icon(Icons.rocket_launch_rounded, size: 18.r),
              label: Text('Back to kids', style: _f(14, display: true, w: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r), side: const BorderSide(color: _line)),
        child: Padding(padding: padding ?? EdgeInsets.all(14.r), child: child),
      );
}

Widget _page(String title, List<Widget> children, {Widget? trailing}) => ListView(
      padding: EdgeInsets.fromLTRB(18.r, 14.r, 18.r, 18.r),
      children: [
        Row(children: [Expanded(child: Text(title, style: _f(24, display: true))), ?trailing]),
        SizedBox(height: 12.r),
        ...children,
      ],
    );

// ---------------- Overview ----------------
class _Overview extends StatelessWidget {
  const _Overview({required this.c});
  final ParentController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ps = ProfileService.to.profiles;
      final p = c.viewing.value ?? ProfileService.to.current.value;
      if (p == null) return const SizedBox.shrink();
      final days = lastDays(7);
      final mins = days.map((d) => p.minutes[d] ?? 0).toList();
      final week = mins.fold<int>(0, (a, b) => a + b);
      final weekActs = days.fold<int>(0, (s, d) => s + (p.activitiesByDay[d] ?? 0));
      return _page(
        '${p.name}\'s progress',
        trailing: ps.length > 1
            ? SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [for (final x in ps) ButtonSegment(value: x.id, label: Text(x.name, style: _f(12)))],
                selected: {p.id},
                onSelectionChanged: (s) => c.viewing.value = ps.firstWhere((x) => x.id == s.first),
              )
            : null,
        [
          Row(children: [
            Expanded(child: _Stat('This week', '${week ~/ 60}h ${week % 60}m', Icons.schedule_rounded)),
            SizedBox(width: 10.r),
            Expanded(child: _Stat('Activities this week', '$weekActs', Icons.task_alt_rounded)),
            SizedBox(width: 10.r),
            Expanded(child: _Stat('Stars earned', '${p.totalStars}', Icons.star_rounded)),
            SizedBox(width: 10.r),
            Expanded(child: _Stat('Day streak', '${p.streak}', Icons.local_fire_department_rounded)),
          ]),
          SizedBox(height: 10.r),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 5, child: _Card(child: _MinutesChart(days: days, mins: mins))),
            SizedBox(width: 10.r),
            Expanded(flex: 6, child: _Card(child: _Skills(p: p))),
          ]),
          SizedBox(height: 10.r),
          _Card(
            child: Row(children: [
              Icon(Icons.lightbulb_rounded, color: const Color(0xFFFFB000), size: 22.r),
              SizedBox(width: 10.r),
              Expanded(child: Text(_tip(p), style: _f(13))),
            ]),
          ),
        ],
      );
    });
  }

  String _tip(ChildProfile p) {
    final abcDone = worldById('abc').activities.where((a) => p.isDone(a.id)).length;
    if (abcDone < 3) return 'Try at home: point at things that start with the "b" sound, like ball, banana and bus.';
    final numDone = worldById('numbers').activities.where((a) => p.isDone(a.id)).length;
    if (numDone < 3) return 'Try at home: count the stairs together out loud, one step at a time.';
    return 'Try at home: ask ${p.name} to spot shapes in the kitchen – circles, squares and triangles!';
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.icon);
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => _Card(
        padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 10.r),
        child: Row(children: [
          Icon(icon, color: _accent, size: 22.r),
          SizedBox(width: 8.r),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: _f(20, display: true))),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: _f(11, c: _muted)),
            ]),
          ),
        ]),
      );
}

/// Single-series bar chart (minutes per day). Tap a bar to read its value.
class _MinutesChart extends StatefulWidget {
  const _MinutesChart({required this.days, required this.mins});
  final List<String> days;
  final List<int> mins;
  @override
  State<_MinutesChart> createState() => _MinutesChartState();
}

class _MinutesChartState extends State<_MinutesChart> {
  int sel = 6;
  @override
  Widget build(BuildContext context) {
    final maxV = math.max(30, widget.mins.reduce(math.max));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Minutes per day', style: _f(13, w: FontWeight.w800)),
      Text('${weekdayOfKey(widget.days[sel])}: ${widget.mins[sel]} min', style: _f(12, c: _muted)),
      SizedBox(height: 8.r),
      SizedBox(
        height: 120.r,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Semantics(
                  label: '${weekdayOfKey(widget.days[i])}, ${widget.mins[i]} minutes',
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => sel = i),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        margin: EdgeInsets.symmetric(horizontal: 5.r),
                        height: math.max(2, 100.r * widget.mins[i] / maxV),
                        decoration: BoxDecoration(color: i == sel ? _accent : _accent.withValues(alpha: 0.55), borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                      ),
                      SizedBox(height: 4.r),
                      Text(weekdayOfKey(widget.days[i]), style: _f(10, c: _muted)),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    ]);
  }
}

class _Skills extends StatelessWidget {
  const _Skills({required this.p});
  final ChildProfile p;
  @override
  Widget build(BuildContext context) {
    const t = KidThemes.tinyPlanet;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Skills', style: _f(13, w: FontWeight.w800)),
      SizedBox(height: 6.r),
      for (final w in worlds)
        Padding(
          padding: EdgeInsets.only(bottom: 6.r),
          child: Builder(builder: (_) {
            final done = w.activities.where((a) => p.isDone(a.id)).length;
            final pct = done / w.activities.length;
            return Row(children: [
              SizedBox(width: 120.r, child: Text(w.skill, maxLines: 1, overflow: TextOverflow.ellipsis, style: _f(11.5))),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: pct, minHeight: 8.r, backgroundColor: const Color(0xFFECEBFF), color: t.worldColor(w.id).withValues(alpha: 1)),
                ),
              ),
              SizedBox(width: 8.r),
              SizedBox(width: 42.r, child: Text('$done/${w.activities.length}', textAlign: TextAlign.right, style: _f(11, c: _muted))),
            ]);
          }),
        ),
    ]);
  }
}

// ---------------- Children ----------------
class _Children extends StatelessWidget {
  const _Children({required this.c});
  final ParentController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ps = ProfileService.to.profiles;
      final max = PurchaseService.to.isPremium.value ? AppConfig.maxProfiles : AppConfig.maxFreeProfiles;
      return _page(
        'Children',
        trailing: FilledButton.icon(onPressed: c.addChild, icon: const Icon(Icons.add_rounded), label: Text('Add child (${ps.length}/$max)', style: _f(13, c: Colors.white))),
        [
          for (final p in ps)
            Padding(
              padding: EdgeInsets.only(bottom: 10.r),
              child: _Card(
                child: Row(children: [
                  CircleAvatar(radius: 26.r, backgroundColor: avatarById(p.avatar).color, child: Padding(padding: EdgeInsets.all(5.r), child: SvgPicture.asset(avatarById(p.avatar).asset))),
                  SizedBox(width: 12.r),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.name, style: _f(17, display: true)),
                      Text('${p.totalStars} stars · ${p.progress.length} levels finished · ${KidThemes.byId(p.themeId).name} look', style: _f(12, c: _muted)),
                    ]),
                  ),
                  DropdownButton<AgeGroup>(
                    value: p.age,
                    underline: const SizedBox.shrink(),
                    items: [for (final a in AgeGroup.values) DropdownMenuItem(value: a, child: Text('Ages ${a.label}', style: _f(13)))],
                    onChanged: (a) {
                      if (a == null) return;
                      p.age = a;
                      ProfileService.to.save(p);
                    },
                  ),
                  SizedBox(width: 6.r),
                  IconButton(
                    tooltip: 'Rename',
                    icon: const Icon(Icons.edit_rounded, color: _ink),
                    onPressed: () async {
                      final ctrl = TextEditingController(text: p.name);
                      final name = await Get.dialog<String>(AlertDialog(
                        title: const Text('Child\'s name or nickname'),
                        content: TextField(controller: ctrl, maxLength: 16, autofocus: true),
                        actions: [
                          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
                          TextButton(onPressed: () => Get.back(result: ctrl.text), child: const Text('Save')),
                        ],
                      ));
                      if (name != null && name.trim().isNotEmpty) {
                        p.name = name.trim();
                        await ProfileService.to.save(p);
                      }
                    },
                  ),
                  IconButton(
                    tooltip: 'Reset progress',
                    icon: const Icon(Icons.restart_alt_rounded, color: _ink),
                    onPressed: () async {
                      final ok = await Get.dialog<bool>(AlertDialog(
                        title: Text('Reset ${p.name}\'s progress?'),
                        content: const Text('Stars, levels and collection go back to zero.'),
                        actions: [
                          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Get.back(result: true), child: const Text('Reset')),
                        ],
                      ));
                      if (ok == true) await ProfileService.to.resetProgress(p);
                    },
                  ),
                  IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFB3361F)), onPressed: () => c.deleteChild(p)),
                ]),
              ),
            ),
          _Card(
            child: Row(children: [
              Icon(Icons.verified_user_rounded, color: const Color(0xFF2E9E74), size: 22.r),
              SizedBox(width: 10.r),
              Expanded(child: Text('Profiles store only a first name or nickname, an age group and a buddy – on this device only. No photos, birthdays, surnames or contact details.', style: _f(12.5))),
            ]),
          ),
        ],
      );
    });
  }
}

// ---------------- Screen time ----------------
class _ScreenTime extends StatelessWidget {
  const _ScreenTime();

  Future<void> _pickTime(Rx<int> target) async {
    final v = target.value;
    final t = await showTimePicker(context: Get.context!, initialTime: TimeOfDay(hour: v ~/ 60, minute: v % 60));
    if (t != null) target.value = t.hour * 60 + t.minute;
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsService.to;
    return Obx(() {
      final limit = s.dailyLimit.value;
      return _page('Screen time', [
        _Card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Daily play limit', style: _f(14, w: FontWeight.w800))),
              Text(limit == 0 ? 'No limit' : '$limit min', style: _f(18, c: _accent, display: true)),
            ]),
            Slider(
              value: (limit == 0 ? 120 : limit).toDouble(),
              min: 15,
              max: 120,
              divisions: 7,
              label: limit == 0 ? 'No limit' : '$limit min',
              onChanged: (v) => s.dailyLimit.value = v >= 120 ? 0 : v.round(),
            ),
            Text('When time is up, ${KidThemes.tinyPlanet.mascotName} falls asleep and the kids area rests until tomorrow. You can grant 15 more minutes with the grown-ups check.', style: _f(12, c: _muted)),
          ]),
        ),
        SizedBox(height: 10.r),
        _Card(
          padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 2.r),
          child: Column(children: [
            SwitchListTile(
              value: s.bedtimeOn.value,
              onChanged: (v) => s.bedtimeOn.value = v,
              title: Text('Bedtime lock', style: _f(14, w: FontWeight.w800)),
              subtitle: Text('Rest from ${SettingsService.formatMinutes(s.bedtimeStart.value)} to ${SettingsService.formatMinutes(s.bedtimeEnd.value)}', style: _f(12, c: _muted)),
            ),
            if (s.bedtimeOn.value)
              Row(children: [
                SizedBox(width: 14.r),
                OutlinedButton(onPressed: () => _pickTime(s.bedtimeStart), child: Text('Starts ${SettingsService.formatMinutes(s.bedtimeStart.value)}')),
                SizedBox(width: 10.r),
                OutlinedButton(onPressed: () => _pickTime(s.bedtimeEnd), child: Text('Ends ${SettingsService.formatMinutes(s.bedtimeEnd.value)}')),
              ]),
            SwitchListTile(
              value: s.breakReminders.value,
              onChanged: (v) => s.breakReminders.value = v,
              title: Text('Break reminders', style: _f(14, w: FontWeight.w800)),
              subtitle: Text('A friendly stretch break every ${AppConfig.breakReminderMinutes} minutes', style: _f(12, c: _muted)),
            ),
            SwitchListTile(
              value: s.fiveMinWarning.value,
              onChanged: (v) => s.fiveMinWarning.value = v,
              title: Text('5-minute warning', style: _f(14, w: FontWeight.w800)),
              subtitle: Text('A gentle heads-up before play time ends', style: _f(12, c: _muted)),
            ),
          ]),
        ),
      ]);
    });
  }
}

// ---------------- Membership ----------------
class _Membership extends StatelessWidget {
  const _Membership({required this.c});
  final ParentController c;

  @override
  Widget build(BuildContext context) {
    final iap = PurchaseService.to;
    return Obx(() => _page('Membership', [
          _Card(
            child: Row(children: [
              Icon(iap.isPremium.value ? Icons.workspace_premium_rounded : Icons.lock_open_rounded, color: iap.isPremium.value ? const Color(0xFFFFB000) : _muted, size: 34.r),
              SizedBox(width: 12.r),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(iap.activePlanLabel, style: _f(18, display: true)),
                  Text(
                    iap.isPremium.value
                        ? 'All worlds, levels and the Dream Worlds look are unlocked for up to ${AppConfig.maxProfiles} children.'
                        : 'Free plan: ${AppConfig.freeLevelsPerWorld} levels in every world, the Tiny Planet look and ${AppConfig.maxFreeProfiles} child profile.',
                    style: _f(12.5, c: _muted),
                  ),
                ]),
              ),
              if (!iap.isPremium.value)
                FilledButton(onPressed: () => Get.toNamed(Routes.paywall), child: Text('See plans', style: _f(13, c: Colors.white)))
              else if (iap.activeProductId.value != AppConfig.lifetimeId)
                OutlinedButton(onPressed: () => c.open(iap.manageSubscriptionsUrl), child: const Text('Manage or cancel')),
            ]),
          ),
          SizedBox(height: 10.r),
          _Card(
            child: Row(children: [
              Expanded(child: Text('Bought on another device or reinstalled? Restore your membership with the same store account.', style: _f(12.5))),
              SizedBox(width: 10.r),
              iap.state.value == PurchaseUiState.loading
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : OutlinedButton(onPressed: iap.restore, child: const Text('Restore purchases')),
            ]),
          ),
          if (iap.message.value.isNotEmpty) Padding(padding: EdgeInsets.only(top: 8.r), child: Text(iap.message.value, style: _f(12, c: _accent))),
          SizedBox(height: 10.r),
          Text('Payments are handled by ${GetPlatform.isIOS ? 'Apple' : 'Google Play'}. Subscriptions renew automatically until cancelled in your store account settings.', style: _f(11.5, c: _muted)),
        ]));
  }
}

// ---------------- Settings ----------------
class _Settings extends StatelessWidget {
  const _Settings({required this.c});
  final ParentController c;

  @override
  Widget build(BuildContext context) {
    final s = SettingsService.to;
    Widget link(IconData i, String label, VoidCallback onTap, {Color color = _ink}) => ListTile(
          dense: true,
          leading: Icon(i, color: color),
          title: Text(label, style: _f(14, c: color, w: FontWeight.w800)),
          trailing: Icon(Icons.chevron_right_rounded, color: color),
          onTap: onTap,
        );
    return Obx(() => _page('Settings', [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: _Card(
                padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 4.r),
                child: Column(children: [
                  SwitchListTile(value: s.sfx.value, onChanged: (v) => s.sfx.value = v, title: Text('Sound effects', style: _f(14, w: FontWeight.w800))),
                  SwitchListTile(value: s.music.value, onChanged: (v) => s.music.value = v, title: Text('Background music', style: _f(14, w: FontWeight.w800))),
                  SwitchListTile(value: s.voice.value, onChanged: (v) => s.voice.value = v, title: Text('Spoken instructions', style: _f(14, w: FontWeight.w800))),
                  ListTile(
                    dense: true,
                    title: Text('Narrator voice', style: _f(14, w: FontWeight.w800)),
                    trailing: DropdownButton<String>(
                      value: s.accent.value,
                      underline: const SizedBox.shrink(),
                      items: const [DropdownMenuItem(value: 'en-US', child: Text('US English')), DropdownMenuItem(value: 'en-GB', child: Text('UK English'))],
                      onChanged: (v) => v == null ? null : s.accent.value = v,
                    ),
                  ),
                  ListTile(dense: true, title: Text('App language', style: _f(14, w: FontWeight.w800)), trailing: Text('English · more coming', style: _f(12, c: _muted))),
                ]),
              ),
            ),
            SizedBox(width: 10.r),
            Expanded(
              child: _Card(
                padding: EdgeInsets.symmetric(horizontal: 4.r, vertical: 4.r),
                child: Column(children: [
                  link(Icons.privacy_tip_rounded, 'Privacy policy', () => Get.toNamed(Routes.legal, arguments: 'privacy')),
                  link(Icons.description_rounded, 'Terms & conditions', () => Get.toNamed(Routes.legal, arguments: 'terms')),
                  link(Icons.star_rate_rounded, 'Rate Tiny Planet Kids', ReviewService.to.openStorePage),
                  link(Icons.mail_rounded, 'Contact support', c.contactSupport),
                  link(Icons.delete_forever_rounded, 'Delete all data on this device', c.eraseAll, color: const Color(0xFFB3361F)),
                ]),
              ),
            ),
          ]),
          SizedBox(height: 10.r),
          _Card(
            child: Row(children: [
              Icon(Icons.shield_rounded, color: const Color(0xFF2E9E74), size: 26.r),
              SizedBox(width: 10.r),
              Expanded(
                child: Text('No ads · no tracking or analytics SDKs · no account needed · progress stays on this device · purchases, links and settings are behind a grown-ups check (COPPA & GDPR-K friendly).', style: _f(12.5)),
              ),
            ]),
          ),
          SizedBox(height: 8.r),
          Text('${AppConfig.storeTitle} · version ${c.version.value}', style: _f(11, c: _muted)),
        ]));
  }
}
