# In-app purchases – setup guide

The app sells one membership in three plans. Create **exactly these product IDs** in both stores (they are in `lib/app/core/config/app_config.dart`).

| Plan | Product ID | Type | US price | EU price | UK price |
|---|---|---|---|---|---|
| Monthly | `tpk_premium_monthly` | Auto-renewing subscription, 1 month | $7.99 | €7.99 | £6.99 |
| Yearly (best value, 7-day free trial) | `tpk_premium_yearly` | Auto-renewing subscription, 1 year | $49.99 | €49.99 | £44.99 |
| Lifetime | `tpk_premium_lifetime` | One-time (non-consumable) | $99.99 | €99.99 | £89.99 |

### Why these prices
Comparable kids learning apps in the US/EU charge about $7.99–$14.99 a month and $45–$80 a year (Kiddopia ~$7.99–9.99/mo and $69.99–79.99/yr; ABCmouse $14.99/mo or $45/yr). Version 1 has less content than those catalogues, so the app launches slightly below them:
- **$7.99/month** – easy to try.
- **$49.99/year (~$4.17/month, "Save 48%")** – the default, highlighted plan, with a **7-day free trial** for new subscribers. Most families pick yearly; trials convert best on yearly plans.
- **$99.99 lifetime** – parents who dislike subscriptions; also anchors the yearly price as good value.
Raise prices later as content grows (existing subscribers can be kept at their price).

The app always shows the **store's localized price**; the fallback prices in `AppConfig` are only displayed if the store can't be reached.

### What a membership unlocks
All levels beyond the first 3 in each world, the Dream Worlds theme (and future themes), and up to 4 child profiles (free: 1).

---

## Google Play Console

1. **Create the app** with package name `app.tinyplanetkids`. Upload a first build (internal testing) – products can only be created after an APK/AAB with the BILLING permission has been uploaded (already in `AndroidManifest.xml`).
2. **Monetize › Products › Subscriptions**
   - Create subscription `tpk_premium_monthly` → add a **base plan** (auto-renewing, 1 month, $7.99 + "Update prices" for all countries).
   - Create subscription `tpk_premium_yearly` → base plan (auto-renewing, 1 year, $49.99) → **Add offer**: eligibility *New customer acquisition*, phase *Free trial, 7 days*. Activate base plan and offer.
3. **Monetize › Products › In-app products** → create `tpk_premium_lifetime` (managed product, $99.99) and activate it.
4. **Licence testing** (Settings › License testing): add your tester Gmail accounts so test purchases are free and subscriptions renew every few minutes.
5. **Policy › App content**: Target audience **ages 5 and under + 6–8**, join the **Designed for Families** programme, Data safety = *no data collected / shared* (see `STORE_LISTING.md`).
6. Personal developer accounts created recently must run a **closed test with at least 12 testers for 14 days** before production access.

Notes
- The app picks the free-trial offer automatically when Google lists it (Google only returns offers the user is eligible for).
- The purchase is acknowledged by the app (`completePurchase`), otherwise Google refunds it after 3 days – this is handled.

## App Store Connect

1. Register the bundle ID `app.tinyplanetkids` (Certificates, IDs & Profiles) and enable **In-App Purchase**.
2. Create the app record; category **Education**, and choose the **Kids** category with age band **5 and Under** and **6–8** (or 6–8 only).
3. **Subscriptions** → create a subscription group "Tiny Planet Membership" →
   - `tpk_premium_monthly` – 1 month – $7.99
   - `tpk_premium_yearly` – 1 year – $49.99 → **Introductory offer: Free trial, 1 week**, all territories.
   - Set the group's level order: Yearly = level 1, Monthly = level 2.
4. **In-App Purchases** → `tpk_premium_lifetime`, *Non-Consumable*, $99.99.
5. Add a review screenshot of the paywall and review notes for each product. Mention the **parental gate** (answer is a written math question) so the reviewer can pass it.
6. Paste the numeric Apple ID of the app into `AppConfig.appStoreId` (used by "Rate us").
7. Test with **Sandbox** testers (Settings › App Store › Sandbox Account on the device) or a StoreKit configuration file in Xcode.

## Restore & entitlement logic
- On every launch the app silently asks the store for **active** purchases (Google Play Billing / StoreKit 2 `Transaction.currentEntitlements`) – no login prompt. If nothing active is returned, premium is switched off; the cached state keeps working offline.
- "Restore purchases" is on the paywall and in **Parent Zone › Membership**.
- "Ask to Buy" (family sharing) shows a *waiting for approval* message and unlocks automatically when approved.
- **Recommended before scaling:** server-side validation (Google Play Developer API `purchases.subscriptionsv2`, App Store Server API + notifications). Plug it into `PurchaseService._verify()`.

## Kids-category rules this app follows
- Every purchase, link out, rating and settings screen is behind the **parental gate** (`ParentalGate.ask`).
- Kids never see "Buy" – locked content says "Ask a grown-up".
- No ads, no analytics/advertising SDKs, no third-party tracking.
- Clear price, period, trial and auto-renew terms plus Terms/Privacy links on the paywall.
