import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import '../../core/config/app_config.dart';
import 'storage_service.dart';

enum PlanKind { monthly, yearly, lifetime }

/// One plan as shown on the paywall, with store-localized prices.
class Plan {
  Plan({required this.kind, required this.product, required this.price, required this.recurringPrice, required this.hasTrial, this.rawPrice});
  final PlanKind kind;
  final ProductDetails? product;

  /// Price shown on the button (first phase on Android, e.g. "Free").
  final String price;

  /// Price after any trial, e.g. "$49.99".
  final String recurringPrice;
  final bool hasTrial;
  final double? rawPrice;

  String get id => switch (kind) {
        PlanKind.monthly => AppConfig.monthlyId,
        PlanKind.yearly => AppConfig.yearlyId,
        PlanKind.lifetime => AppConfig.lifetimeId,
      };
}

enum PurchaseUiState { idle, loading, purchasing, pending, success, error }

/// Handles Google Play Billing / StoreKit 2 through `in_app_purchase`.
///
/// * Products: monthly + yearly (with 7-day trial) subscriptions and a
///   lifetime one-time purchase. See `docs/IN_APP_PURCHASES.md`.
/// * Entitlement is cached locally and re-checked on every launch by asking
///   the store for the user's *active* purchases (no login prompt on either
///   store). Expired or refunded subscriptions are removed automatically.
/// * For production at scale, add server-side receipt validation
///   (Google Play Developer API / App Store Server API) – hooks are marked.
class PurchaseService extends GetxService {
  static PurchaseService get to => Get.find();

  /// Set to false in widget tests (no store on the test host).
  static bool storeEnabled = true;

  InAppPurchase get _iap => InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  final storeAvailable = false.obs;
  final plans = <Plan>[].obs;
  final isPremium = false.obs;
  final activeProductId = RxnString();
  final state = PurchaseUiState.idle.obs;
  final message = ''.obs;

  bool _refreshing = false;
  final Set<String> _seenActive = {};

  Future<PurchaseService> init() async {
    final cached = StorageService.to.read<Map>(Keys.entitlement);
    if (cached != null) {
      isPremium.value = cached['premium'] as bool? ?? false;
      activeProductId.value = cached['product'] as String?;
    }
    if (!storeEnabled) {
      _buildFallbackPlans();
      return this;
    }
    _sub = _iap.purchaseStream.listen(_onPurchases, onError: (Object e) {
      state.value = PurchaseUiState.error;
      message.value = 'Something went wrong. Please try again.';
    });
    // Don't block app start on the store.
    unawaited(_bootstrap());
    return this;
  }

  Future<void> _bootstrap() async {
    try {
      storeAvailable.value = await _iap.isAvailable();
    } catch (_) {
      storeAvailable.value = false;
    }
    if (!storeAvailable.value) {
      _buildFallbackPlans();
      return;
    }
    await loadProducts();
    await refreshEntitlement();
  }

  Future<void> loadProducts() async {
    if (!storeEnabled) return;
    state.value = PurchaseUiState.loading;
    try {
      final res = await _iap.queryProductDetails(AppConfig.productIds);
      if (res.productDetails.isEmpty) {
        _buildFallbackPlans();
      } else {
        plans.assignAll(_toPlans(res.productDetails));
      }
      if (res.notFoundIDs.isNotEmpty) debugPrint('IAP not found: ${res.notFoundIDs}');
    } catch (e) {
      debugPrint('IAP query failed: $e');
      _buildFallbackPlans();
    }
    state.value = PurchaseUiState.idle;
  }

  void _buildFallbackPlans() {
    plans.assignAll([
      for (final k in PlanKind.values)
        Plan(
          kind: k,
          product: null,
          price: AppConfig.fallbackPrices[_idFor(k)]!,
          recurringPrice: AppConfig.fallbackPrices[_idFor(k)]!,
          hasTrial: k == PlanKind.yearly,
        ),
    ]);
  }

  static String _idFor(PlanKind k) => switch (k) {
        PlanKind.monthly => AppConfig.monthlyId,
        PlanKind.yearly => AppConfig.yearlyId,
        PlanKind.lifetime => AppConfig.lifetimeId,
      };

  List<Plan> _toPlans(List<ProductDetails> list) {
    final out = <Plan>[];
    for (final k in PlanKind.values) {
      final id = _idFor(k);
      final candidates = list.where((p) => p.id == id).toList();
      if (candidates.isEmpty) continue;
      ProductDetails chosen = candidates.first;
      var hasTrial = false;
      var recurring = chosen.price;

      if (chosen is GooglePlayProductDetails) {
        // Google returns one entry per eligible offer. Prefer the free-trial
        // offer (first phase costs 0) – Play only lists it if the user is eligible.
        for (final c in candidates.cast<GooglePlayProductDetails>()) {
          final offers = c.productDetails.subscriptionOfferDetails;
          final idx = c.subscriptionIndex;
          if (offers == null || idx == null) continue;
          final phases = offers[idx].pricingPhases;
          if (phases.isNotEmpty && phases.first.priceAmountMicros == 0) {
            chosen = c;
            hasTrial = true;
          }
        }
        final g = chosen as GooglePlayProductDetails;
        final offers = g.productDetails.subscriptionOfferDetails;
        if (offers != null && g.subscriptionIndex != null) {
          recurring = offers[g.subscriptionIndex!].pricingPhases.last.formattedPrice;
        }
      } else if (k == PlanKind.yearly) {
        // App Store applies the introductory offer automatically for eligible
        // users; we describe it as "for new subscribers".
        hasTrial = true;
      }
      out.add(Plan(kind: k, product: chosen, price: chosen.price, recurringPrice: recurring, hasTrial: hasTrial, rawPrice: chosen.rawPrice));
    }
    return out;
  }

  Future<void> buy(Plan plan) async {
    if (plan.product == null) {
      state.value = PurchaseUiState.error;
      message.value = 'The store isn\'t available right now. Please check your connection and try again.';
      return;
    }
    state.value = PurchaseUiState.purchasing;
    message.value = '';
    try {
      final param = PurchaseParam(productDetails: plan.product!);
      // Subscriptions and the lifetime unlock are both non-consumable.
      final ok = await _iap.buyNonConsumable(purchaseParam: param);
      if (!ok) state.value = PurchaseUiState.idle;
    } catch (e) {
      state.value = PurchaseUiState.error;
      message.value = 'The purchase could not be started. Please try again.';
    }
  }

  /// Restore button + silent check at launch. Both stores return only
  /// active entitlements here, without asking the user to sign in.
  Future<void> restore({bool silent = false}) async {
    if (!storeEnabled || !storeAvailable.value) {
      if (!silent) {
        state.value = PurchaseUiState.error;
        message.value = 'The store isn\'t available right now.';
      }
      return;
    }
    if (!silent) state.value = PurchaseUiState.loading;
    await refreshEntitlement();
    if (!silent) {
      state.value = isPremium.value ? PurchaseUiState.success : PurchaseUiState.idle;
      message.value = isPremium.value ? 'Welcome back! Everything is unlocked.' : 'No active membership found on this account.';
    }
  }

  Future<void> refreshEntitlement() async {
    if (_refreshing || !storeEnabled) return;
    _refreshing = true;
    _seenActive.clear();
    try {
      await _iap.restorePurchases();
      // Restored purchases arrive on the purchase stream; give them a moment.
      await Future<void>.delayed(const Duration(seconds: 4));
      if (_seenActive.isEmpty) {
        await _setPremium(false, null);
      }
    } catch (e) {
      debugPrint('Restore failed: $e');
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          // e.g. "Ask to Buy" – a parent must approve on their device.
          state.value = PurchaseUiState.pending;
          message.value = 'Waiting for approval. We\'ll unlock everything as soon as it\'s approved.';
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (AppConfig.productIds.contains(p.productID) && await _verify(p)) {
            _seenActive.add(p.productID);
            await _setPremium(true, p.productID);
            if (p.status == PurchaseStatus.purchased) {
              state.value = PurchaseUiState.success;
              message.value = 'Thank you! All worlds are unlocked.';
            }
          }
        case PurchaseStatus.error:
          state.value = PurchaseUiState.error;
          message.value = 'The purchase didn\'t go through. You have not been charged.';
        case PurchaseStatus.canceled:
          state.value = PurchaseUiState.idle;
      }
      if (p.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(p);
        } catch (_) {}
      }
    }
  }

  /// Hook for server-side validation. The stores already verify the
  /// signature on-device (StoreKit 2 JWS / Play Billing), so for launch we
  /// accept verified purchases; plug your backend in here later.
  Future<bool> _verify(PurchaseDetails p) async {
    if (p is SK2PurchaseDetails) return true;
    if (p is GooglePlayPurchaseDetails) {
      return p.billingClientPurchase.purchaseState == PurchaseStateWrapper.purchased;
    }
    return true;
  }

  Future<void> _setPremium(bool on, String? product) async {
    isPremium.value = on;
    activeProductId.value = on ? product : null;
    await StorageService.to.write(Keys.entitlement, {'premium': on, 'product': on ? product : null});
  }

  String get activePlanLabel => switch (activeProductId.value) {
        AppConfig.monthlyId => 'Monthly membership',
        AppConfig.yearlyId => 'Yearly membership',
        AppConfig.lifetimeId => 'Lifetime membership',
        _ => isPremium.value ? 'Membership' : 'Free plan',
      };

  /// Opens the store's own subscription management page.
  String get manageSubscriptionsUrl => defaultTargetPlatform == TargetPlatform.iOS
      ? 'https://apps.apple.com/account/subscriptions'
      : 'https://play.google.com/store/account/subscriptions?package=${AppConfig.bundleId}';

  void resetUiState() {
    state.value = PurchaseUiState.idle;
    message.value = '';
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
