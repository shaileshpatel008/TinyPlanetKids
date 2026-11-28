import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/kid_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/kid_background.dart';
import '../../core/widgets/kid_widgets.dart';
import '../../core/widgets/parental_gate.dart';
import '../../data/services/purchase_service.dart';
import '../../routes/app_routes.dart';

class PaywallController extends GetxController {
  final selected = PlanKind.yearly.obs;
  PurchaseService get iap => PurchaseService.to;

  @override
  void onInit() {
    super.onInit();
    iap.resetUiState();
    if (iap.plans.isEmpty || iap.plans.every((p) => p.product == null)) iap.loadProducts();
    ever(iap.state, (s) {
      if (s == PurchaseUiState.success) {
        Future.delayed(const Duration(milliseconds: 1600), () {
          if (Get.currentRoute == Routes.paywall) Get.back();
        });
      }
    });
  }

  Plan? get plan => iap.plans.firstWhereOrNull((p) => p.kind == selected.value);

  /// "Save 48%" from real store prices when both are known.
  String? get yearlySaving {
    final m = iap.plans.firstWhereOrNull((p) => p.kind == PlanKind.monthly)?.rawPrice;
    final y = iap.plans.firstWhereOrNull((p) => p.kind == PlanKind.yearly);
    final yr = y?.hasTrial == true && y?.product != null ? _recurringRaw(y!) : y?.rawPrice;
    if (m == null || yr == null || m <= 0 || yr <= 0) return 'BEST VALUE';
    final pct = ((1 - yr / (m * 12)) * 100).round();
    return pct > 0 ? 'SAVE $pct%' : 'BEST VALUE';
  }

  double? _recurringRaw(Plan p) {
    // Android trial offers report 0 for the first phase; derive from text.
    final digits = RegExp(r'[0-9]+[.,]?[0-9]*').firstMatch(p.recurringPrice)?.group(0);
    return digits == null ? p.rawPrice : double.tryParse(digits.replaceAll(',', '.'));
  }

  Future<void> purchase() async {
    final p = plan;
    if (p == null) return;
    if (!await ParentalGate.ask(reason: 'Purchases are for grown-ups. To continue, please answer:')) return;
    await iap.buy(p);
  }

  Future<void> restore() async {
    if (!await ParentalGate.ask(reason: 'To restore purchases, please answer:')) return;
    await iap.restore();
  }

  Future<void> openLink(String url) async {
    if (!await ParentalGate.ask(reason: 'This opens a web page. To continue, please answer:')) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}

class PaywallView extends GetView<PaywallController> {
  const PaywallView({super.key});

  String _ctaLabel(Plan? p) {
    if (p == null) return 'Continue';
    if (p.kind == PlanKind.yearly && p.hasTrial) return 'Start ${AppConfig.trialDays}-day free trial';
    if (p.kind == PlanKind.lifetime) return 'Unlock forever';
    return 'Subscribe';
  }

  String _fine(Plan? p) {
    if (p == null) return '';
    return switch (p.kind) {
      PlanKind.yearly => '${p.hasTrial ? 'Free for ${AppConfig.trialDays} days for new subscribers, then ' : ''}${p.recurringPrice} per year. '
          'Renews automatically until cancelled. Cancel anytime in your ${GetPlatform.isIOS ? 'App Store' : 'Google Play'} account settings at least 24 hours before the end of the trial or period.',
      PlanKind.monthly => '${p.recurringPrice} per month. Renews automatically until cancelled. Cancel anytime in your ${GetPlatform.isIOS ? 'App Store' : 'Google Play'} account settings at least 24 hours before renewal.',
      PlanKind.lifetime => '${p.price} once. No subscription, no renewals. Unlocks everything for this store account.',
    };
  }

  @override
  Widget build(BuildContext context) {
    const t = KidThemes.dreamWorlds;
    return Scaffold(
      body: KidBackground(
        theme: t,
        child: SafeArea(
          child: Obx(() {
            final iap = controller.iap;
            final p = controller.plan;
            final busy = iap.state.value == PurchaseUiState.purchasing || iap.state.value == PurchaseUiState.loading;
            final done = iap.isPremium.value;
            return Stack(
              children: [
                Row(
                  children: [
                    // Cast on a cloud
                    Expanded(
                      flex: 8,
                      child: Stack(alignment: Alignment.center, children: [
                        Positioned(left: 10.r, bottom: 70.r, child: Character('assets/svg/hoot.svg', size: 100.r, delay: 200.ms)),
                        Positioned(right: 4.r, bottom: 66.r, child: Character('assets/svg/mimi.svg', size: 100.r, delay: 500.ms)),
                        Positioned(right: 60.r, bottom: 40.r, child: Character('assets/svg/coco.svg', size: 92.r, delay: 800.ms)),
                        Positioned(top: 70.r, child: Character(done ? t.mascot('cheer') : t.mascot('happy'), size: 160.r, idle: Idle.bounce, semanticLabel: 'Luma and friends')),
                        Positioned(left: 0, right: 0, bottom: 20.r, child: Center(child: Container(width: 280.r, height: 40.r, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(99))))),
                      ]),
                    ),
                    Expanded(
                      flex: 11,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(0, 12.r, 16.r, 12.r),
                        child: Panel(
                          theme: t,
                          padding: EdgeInsets.fromLTRB(18.r, 14.r, 18.r, 10.r),
                          child: done ? const _Success(t: t) : _Plans(c: controller, t: t, p: p, busy: busy, cta: _ctaLabel(p), fine: _fine(p)),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(left: 14.r, top: 10.r, child: RoundButton(icon: Icons.close_rounded, label: 'Close', onTap: Get.back)),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.t});
  final KidTheme t;
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.auto_awesome_rounded, color: t.accent, size: 60.r).animate().scaleXY(begin: 0, end: 1, curve: Curves.elasticOut, duration: 900.ms),
          SizedBox(height: 10.r),
          Text('All worlds unlocked!', style: t.display(28.r)),
          SizedBox(height: 6.r),
          Text('Thank you for supporting Tiny Planet Kids.', style: t.body(14.r, color: t.onBgMuted)),
          SizedBox(height: 16.r),
          KidButton(label: 'Let\'s play!', onTap: Get.back, color: t.accent, textColor: t.onAccent),
        ]),
      );
}

class _Plans extends StatelessWidget {
  const _Plans({required this.c, required this.t, required this.p, required this.busy, required this.cta, required this.fine});
  final PaywallController c;
  final KidTheme t;
  final Plan? p;
  final bool busy;
  final String cta;
  final String fine;

  @override
  Widget build(BuildContext context) {
    final iap = c.iap;
    Widget benefit(String s) => Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.auto_awesome_rounded, size: 15.r, color: t.accent),
          SizedBox(width: 5.r),
          Flexible(child: Text(s, style: t.body(12.5.r, weight: FontWeight.w800))),
        ]);
    Widget planCard(Plan plan) {
      final sel = c.selected.value == plan.kind;
      final title = switch (plan.kind) { PlanKind.monthly => 'Monthly', PlanKind.yearly => 'Yearly', PlanKind.lifetime => 'Lifetime' };
      final sub = switch (plan.kind) {
        PlanKind.monthly => 'per month',
        PlanKind.yearly => plan.hasTrial ? '${AppConfig.trialDays} days free, then /yr' : 'per year',
        PlanKind.lifetime => 'one-time',
      };
      final price = plan.kind == PlanKind.yearly ? plan.recurringPrice : plan.price;
      return Expanded(
        child: Bouncy(
          onTap: () => c.selected.value = plan.kind,
          semanticLabel: '$title plan, $price $sub',
          child: AnimatedContainer(
            duration: 200.ms,
            margin: EdgeInsets.only(top: 10.r),
            padding: EdgeInsets.fromLTRB(10.r, 12.r, 10.r, 8.r),
            decoration: BoxDecoration(
              color: sel ? t.accent.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: sel ? t.accent : Colors.white24, width: 2),
              boxShadow: sel ? [BoxShadow(color: t.accent.withValues(alpha: 0.3), blurRadius: 18.r)] : null,
            ),
            child: Stack(clipBehavior: Clip.none, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: t.body(12.r, color: t.onBgMuted, weight: FontWeight.w800)),
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(price, style: t.display(22.r))),
                Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.body(11.r, color: t.onBgMuted)),
              ]),
              if (plan.kind == PlanKind.yearly)
                Positioned(
                  top: -22.r,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 2.r),
                    decoration: BoxDecoration(color: const Color(0xFFFF8FB8), borderRadius: BorderRadius.circular(99)),
                    child: Text(c.yearlySaving ?? 'BEST VALUE', style: t.body(9.5.r, color: t.ink, weight: FontWeight.w800)),
                  ),
                ),
            ]),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Unlock every world', style: t.display(25.r)),
        SizedBox(height: 6.r),
        Wrap(spacing: 14.r, runSpacing: 4.r, children: [
          benefit('All 8 worlds · 80+ levels'),
          benefit('Dream Worlds look'),
          benefit('Up to ${AppConfig.maxProfiles} kids'),
          benefit('New content regularly'),
          benefit('No ads, ever'),
        ]),
        SizedBox(height: 6.r),
        Obx(() => Row(children: [
              for (final (i, plan) in iap.plans.indexed) ...[
                if (i > 0) SizedBox(width: 8.r),
                planCard(plan),
              ],
            ])),
        SizedBox(height: 10.r),
        SizedBox(
          width: double.infinity,
          child: busy
              ? Center(child: SizedBox(height: 48.r, child: const Center(child: CircularProgressIndicator(color: Colors.white))))
              : KidButton(label: cta, onTap: c.purchase, expand: true, height: 50, fontSize: 20, pulse: true, color: t.accent, textColor: t.onAccent),
        ),
        Obx(() => iap.message.value.isEmpty
            ? const SizedBox.shrink()
            : Padding(
                padding: EdgeInsets.only(top: 6.r),
                child: Text(iap.message.value, style: t.body(12.r, color: iap.state.value == PurchaseUiState.error ? const Color(0xFFFFB3A6) : t.accent)),
              )),
        SizedBox(height: 6.r),
        Expanded(child: SingleChildScrollView(child: Text(fine, style: t.body(10.5.r, color: t.onBgMuted, weight: FontWeight.w600)))),
        Wrap(spacing: 4.r, children: [
          TextButton(onPressed: c.restore, child: Text('Restore purchases', style: t.body(12.r, color: t.accent, weight: FontWeight.w800))),
          TextButton(onPressed: () => c.openLink(AppConfig.termsUrl), child: Text('Terms', style: t.body(12.r, color: t.accent, weight: FontWeight.w800))),
          TextButton(onPressed: () => c.openLink(AppConfig.privacyPolicyUrl), child: Text('Privacy', style: t.body(12.r, color: t.accent, weight: FontWeight.w800))),
        ]),
      ],
    );
  }
}
