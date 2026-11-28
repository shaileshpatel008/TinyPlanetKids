# Tiny Planet Kids: ABC & Math

Learning games for kids aged 2–8 (US & Europe), built with **Flutter** and **GetX**.

- **Android package / iOS bundle ID:** `app.tinyplanetkids`
- **Flutter project:** `tiny_planet_kids` · **Display name:** Tiny Planet Kids
- Landscape only, phones and tablets (iPad: full screen).

## What's inside
- **2 themes** on one engine: *Tiny Planet* (free, Pip) and *Dream Worlds* (members, Luma + friends). Future premium themes (Ocean Kingdom, Dino Valley, Candy Land) appear as "coming soon" – add one in `KidThemes`.
- **8 worlds, 84 levels, 17 game templates:** letter & number tracing, phonics sound match, letter bubbles, build-a-word, read-along stories (word highlighting), counting, addition, shape sorter (drag & drop), color mixing, memory, patterns, mazes, jigsaw, coloring book, xylophone / jelly bells with songs, sorting, daily-routine sequencing.
- **Level trail + free play** per world, difficulty adapts to age group (2–3 / 4–5 / 6–8).
- **Rewards:** stars, streaks, daily quest, stickers / holographic Dream Cards, dress-up hats, celebration screen with confetti.
- **Kid-friendly UX:** spoken instructions (device TTS), big touch targets, bouncy feedback, never "wrong" (gentle shake + "try again").
- **Parental gate** (math question in words) before purchases, links, ratings, settings and the Parent Zone.
- **Parent Zone:** progress dashboard with weekly chart and per-skill progress, child profiles (up to 4), screen time (daily limit, bedtime lock, break reminders, 5-minute warning), membership (status, restore, manage), settings (sound, music, voice accent, privacy policy, terms, rate app, contact support, delete data).
- **In-app purchases** (Google Play Billing / StoreKit 2): monthly, yearly with 7-day free trial, lifetime. See `docs/IN_APP_PURCHASES.md`.
- **Privacy:** no ads, no analytics/tracking SDKs, no account; data stays on the device. Fonts and sounds are bundled (works offline).

## Project structure (GetX)
```
lib/
  main.dart                       app entry, service init, responsive builder
  app/
    core/
      config/app_config.dart      product IDs, URLs, free/premium limits
      theme/kid_theme.dart        theme engine (+ buddies & avatars)
      utils/                      responsive scaling (R / .r), day keys
      widgets/                    animated background, buttons, panels,
                                  characters, parental gate, child face
    data/
      content/                    worlds & levels, words, letter strokes,
                                  stories, songs, sorting sets, routines
      models/                     ChildProfile, Activity, World
      services/                   storage, settings, audio, TTS, profiles,
                                  purchases, theme, screen time, review, access
    modules/                      feature screens (controller + view)
      splash/ onboarding/ profiles/ home/ world/ rewards/ themes/
      paywall/ time_up/ parent/ games/
    routes/                       app_routes.dart, app_pages.dart
assets/  svg (characters & worlds) · audio (sfx, notes, music) · fonts · legal · icon
docs/    IN_APP_PURCHASES.md · STORE_LISTING.md
legal/   (hosted copies of privacy policy & terms – see below)
test/    content tests + render tests of every screen on phone & tablet sizes
```

## Run
```bash
flutter pub get
flutter run            # device or emulator, landscape
flutter test           # unit + screen render tests
flutter analyze
```

## Release builds
- **Android:** create an upload keystore and a `android/key.properties`, then switch `signingConfig` in `android/app/build.gradle.kts` from the debug key to your release key. `flutter build appbundle --release`.
- **iOS:** open `ios/Runner.xcworkspace` on a Mac, set your Team and signing, enable the *In-App Purchase* capability, then `flutter build ipa`.

## Before publishing – fill in
- `lib/app/core/config/app_config.dart`: `appStoreId`, `privacyPolicyUrl`, `termsUrl`, `supportEmail`.
- `assets/legal/*.md`: your legal name, address, email, governing law, effective date. Host the same text (e.g. GitHub Pages / Google Sites) at the URLs above.
- Create the products in both stores exactly as in `docs/IN_APP_PURCHASES.md`.

## Art, voice & content notes
- Characters and worlds are vector SVGs in `assets/svg`. For the store release you can swap them for illustrator art (same file names) and optionally use Rive for richer character animation.
- Picture words, collectibles and props use emoji as placeholders; map them to illustrations in `data/content` when art is ready.
- Instructions use the device's text-to-speech. Recorded voice-over (especially phonics sounds) will sound better – `TtsService.say` is the single place to swap in audio clips.
- Sound effects, notes and the two music loops are original, generated audio (`assets/audio`).
