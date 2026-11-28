/// Central app configuration. Everything that differs between the store
/// listings, legal pages and purchase setup lives here so it can be changed
/// in one place.
class AppConfig {
  AppConfig._();

  static const String appName = 'Tiny Planet Kids';
  static const String storeTitle = 'Tiny Planet Kids: ABC & Math';
  static const String bundleId = 'app.tinyplanetkids';

  /// Numeric Apple ID of the app (App Store Connect > App Information).
  /// Needed for "Rate us" to open the App Store page. Fill in after the app
  /// record is created in App Store Connect.
  static const String appStoreId = '';

  /// Public pages. Host the files in `/legal` (for example on GitHub Pages)
  /// and update these links. Both stores require a working privacy link.
  static const String privacyPolicyUrl = 'https://tinyplanetkids.app/privacy';
  static const String termsUrl = 'https://tinyplanetkids.app/terms';
  static const String supportEmail = 'support@tinyplanetkids.app';

  // ---- In-app purchase products (create the same IDs in both stores) ----
  /// Auto-renewing subscription, 1 month.
  static const String monthlyId = 'tpk_premium_monthly';

  /// Auto-renewing subscription, 1 year, with a 7-day free trial offer.
  static const String yearlyId = 'tpk_premium_yearly';

  /// One-time purchase (non-consumable) that unlocks everything forever.
  static const String lifetimeId = 'tpk_premium_lifetime';

  static const Set<String> productIds = {monthlyId, yearlyId, lifetimeId};

  /// Shown only if the store cannot be reached. The real, localized prices
  /// always come from Google Play / the App Store.
  static const Map<String, String> fallbackPrices = {
    monthlyId: r'$7.99',
    yearlyId: r'$49.99',
    lifetimeId: r'$99.99',
  };

  static const int trialDays = 7;

  // ---- Free vs premium ----
  static const int freeLevelsPerWorld = 3;
  static const int maxFreeProfiles = 1;
  static const int maxProfiles = 4;

  // ---- Kids' wellbeing defaults ----
  static const int defaultDailyLimitMinutes = 45;
  static const int breakReminderMinutes = 20;
}
