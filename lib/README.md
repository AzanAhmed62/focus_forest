# 🌿 Focus Forest — Digital Wellness Challenger App (v1.2)

A fully gamified Android/iOS wellness app built with **Flutter + Riverpod**.
Turn screen-time reduction into a game with streaks, badges, points, ambient sounds,
social rooms, Pomodoro chains, weekly challenges, and a Pro subscription tier.

---

## Project at a Glance

| Layer | Files | Purpose |
|---|---|---|
| **Core** | 4 | Constants, theme system, router |
| **Models** | 9 | Serializable data objects |
| **Providers** | 12 | All business logic (Riverpod StateNotifier) |
| **Services** | 3 | Storage, notifications, CSV export |
| **Widgets** | 5 | Shared UI components |
| **Features** | 22 | Screen + widget files across 11 feature modules |
| **Total** | **55 Dart files** | |

---

## Feature Inventory

### v1.0 — MVP Core
- 3-step onboarding (name, goal, summary)
- Focus sessions: Pomodoro / Deep Work / Short Break / Custom
- Circular arc countdown timer with pause/resume/abort
- Points + XP + level-up system (level × 500 XP threshold)
- Streak counter with consecutive-day detection and loss-aversion messaging
- 4 auto-generated daily challenges (renewed each day)
- 10-badge achievement system with unlock snackbar celebration
- Stats screen: weekly bar chart, lifetime stats, session history
- Rewards screen: level card, badge grid, milestone progress bars
- Settings: goal picker, notification toggle, privacy policy, data reset
- Light & Dark Material 3 themes (Poppins font)
- GoRouter with onboarding guard
- AdMob scaffold: banner, interstitial (post-session), rewarded (opt-in)
- Full local persistence via SharedPreferences

### v1.1 — Engagement Layer
- **Virtual Shop**: 8 purchasable colour themes + 8 avatar emojis. Purchasing a theme instantly recolors the entire app via `activeThemeProvider`
- **Pomodoro Chain Mode**: 1–8 sessions back-to-back with auto short/long breaks, dot progress strip, chain bonus points
- **Leaderboard**: 3-sort tab (Points / Streak / Focus Time) with seeded friend data, rank banner
- **Streak Calendar**: monthly heatmap (table_calendar), day-tap detail, 30-day consistency summary
- **Weekly Challenge**: 5 rotating templates auto-selected by week number, progress updated after every session
- **Motivational Quote**: daily rotation of 12 focus quotes
- **Share Session**: share_plus integration on completion screen
- **Dynamic Theming**: MaterialApp reads activeThemeProvider — theme changes are instant

### v1.2 — Power Features
- **Ambient Sound Player** (just_audio): 9 tracks (6 free, 3 Pro-gated). Plays/stops automatically with sessions. Volume slider, lock badge on Pro sounds
- **Pro Subscription Screen**: Google Play Billing integration (in_app_purchase), 3 SKUs (monthly/yearly/lifetime), mock plans for dev testing, dev unlock/revoke toggle
- **Social Challenge Rooms**: create rooms with 6-char invite codes, join by code, 4 challenge types, live member leaderboard with bot opponents, room expiry countdown
- **Custom Challenge Builder**: build by time or sessions, icon picker, auto-calculated point reward, delete support
- **Advanced Analytics** (3 tabs):
  - *Trends*: 7-day / 30-day (Pro) line chart, trend direction card, day-of-week breakdown
  - *Patterns*: hourly heatmap, peak time card, session type breakdown (Pro-gated)
  - *Records*: personal bests — streak, best day, longest session, total stats
- **Smart Notifications Provider**: morning/evening/streak-protection/bedtime-mode schedule config
- **CSV Data Export**: sessions CSV and daily-stats CSV via share_plus
- **Pro Badge** widget shown on leaderboard + settings profile
- **Settings v1.2**: theme shortcut, sound shortcut, export buttons, Pro upgrade card

---

## Quick Start

### Prerequisites
- Flutter 3.19+ (`flutter --version`)
- Dart SDK 3.3+
- Android Studio / VS Code + Flutter plugin

### 1. Create a new Flutter project
```bash
flutter create digital_wellness_challenger --org com.yourcompany
cd digital_wellness_challenger
```

### 2. Replace the lib/ folder
Copy the `lib/` folder from this archive into your project, replacing the default one.
Also copy `pubspec.yaml`, `analysis_options.yaml`, and the `assets/` folder.

### 3. Install dependencies
```bash
flutter pub get
```

### 4. Android manifest additions
Add to `android/app/src/main/AndroidManifest.xml` inside `<manifest>`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
```

Inside `<application>`:
```xml
<!-- Replace with your real AdMob App ID from admob.google.com -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY" />
```

### 5. Add sound assets
Place your `.mp3` files in `assets/sounds/`:
- `white_noise.mp3`, `rain.mp3`, `forest.mp3`, `cafe.mp3`, `ocean.mp3`
- `lofi.mp3`, `thunderstorm.mp3`, `fireplace.mp3` (Pro sounds)

Free sources: freesound.org, pixabay.com/music

### 6. Configure In-App Purchase (Pro)
In Google Play Console, create 3 products:
- `focus_forest_pro_monthly` — Subscription
- `focus_forest_pro_yearly`  — Subscription
- `focus_forest_pro_lifetime` — One-time

Update the SKU constants in `subscription_provider.dart` if needed.
For dev testing, tap the dev unlock button on the Pro screen.

### 7. Run
```bash
flutter run
```

---

## Architecture

```
lib/
├── main.dart                           # ProviderScope + service init
├── app.dart                            # MaterialApp.router + dynamic theme + badge listener
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart          # Colors, spacing, radii, points, badges, storage keys
│   │   └── avatar_constants.dart       # 8 avatar definitions
│   ├── theme/
│   │   └── app_themes.dart             # 8 AppThemeConfig palettes (light + dark ThemeData builders)
│   └── router/
│       └── app_router.dart             # GoRouter: onboarding guard + shell nav + 8 full-screen routes
│
├── shared/
│   ├── models/                         # 9 serializable models with toJson/fromJson/copyWith
│   │   ├── user_model.dart
│   │   ├── focus_session_model.dart
│   │   ├── challenge_model.dart
│   │   ├── daily_stats_model.dart
│   │   ├── shop_model.dart
│   │   ├── weekly_challenge_model.dart
│   │   ├── leaderboard_model.dart
│   │   ├── ambient_sound_model.dart
│   │   └── social_room_model.dart
│   │
│   ├── providers/                      # 12 StateNotifier providers
│   │   ├── user_provider.dart          # XP/level/streak/badge engine
│   │   ├── focus_session_provider.dart # 1-sec timer + ambient integration
│   │   ├── challenge_provider.dart     # Daily challenge generation + progress
│   │   ├── stats_provider.dart         # Weekly + all-time stats aggregator
│   │   ├── shop_provider.dart          # Theme/avatar purchase + equip
│   │   ├── subscription_provider.dart  # Google Play Billing IAP
│   │   ├── ambient_sound_provider.dart # just_audio playback + volume
│   │   ├── weekly_challenge_provider.dart
│   │   ├── chain_mode_provider.dart    # Pomodoro chain state machine
│   │   ├── leaderboard_provider.dart   # Seeded + live user entry
│   │   ├── social_room_provider.dart   # Room CRUD + member progress
│   │   └── custom_challenge_provider.dart
│   │
│   ├── services/
│   │   ├── storage_service.dart        # SharedPreferences CRUD for all models
│   │   ├── notification_service.dart   # flutter_local_notifications wrapper
│   │   └── export_service.dart         # CSV export via share_plus
│   │
│   └── widgets/
│       ├── scaffold_with_nav.dart      # 5-tab animated bottom nav shell
│       ├── badge_unlock_overlay.dart   # Riverpod listener → SnackBar celebration
│       ├── motivational_quote.dart     # Daily quote rotation
│       ├── share_session_card.dart     # share_plus integration
│       └── pro_badge.dart              # Gold gradient ✨ PRO pill
│
└── features/                           # 11 feature modules
    ├── onboarding/    → 3-page PageView (name → goal → summary)
    ├── home/          → Greeting, streak card, weekly challenge, focus CTAs, daily challenges, quote
    ├── focus_session/ → Circular arc timer, session type chips, ambient bar, completion view
    ├── stats/         → Overview tab (bar chart) + Calendar tab (heatmap)
    ├── rewards/       → Level card, points, badge grid, milestone bars
    ├── settings/      → Goal, theme, sound, notifications, export, Pro upgrade, reset
    ├── shop/          → Themes grid + Avatars grid (buy/equip with points)
    ├── leaderboard/   → 3-sort leaderboard with rank banner
    ├── chain_mode/    → Setup → Active (dot strip + circular timer) → Complete
    ├── ambient_sound/ → Sound grid with volume slider + in-session player bar
    ├── social/        → Room list, join by code, create room sheet, member leaderboard
    ├── custom_challenge/ → Challenge builder (time/sessions toggle, icon picker)
    ├── analytics/     → Trends (line chart + DoW) / Patterns (hourly heatmap, Pro) / Records
    └── pro/           → Pro paywall with IAP product cards + mock dev unlock
```

---

## Key Dependencies

| Package | Version | Purpose |
|---|---|---|
| flutter_riverpod | ^2.5.1 | State management |
| go_router | ^13.2.0 | Navigation + deep links |
| shared_preferences | ^2.2.3 | Local persistence |
| fl_chart | ^0.68.0 | Bar chart + line chart |
| percent_indicator | ^4.2.3 | Progress bars |
| flutter_local_notifications | ^17.2.0 | Reminders |
| google_fonts | ^6.2.1 | Poppins typeface |
| google_mobile_ads | ^5.1.0 | AdMob monetization |
| just_audio | ^0.9.40 | Ambient sound playback |
| in_app_purchase | ^3.1.13 | Pro subscription billing |
| share_plus | ^9.0.0 | Share session results |
| table_calendar | ^3.1.2 | Streak heatmap calendar |
| path_provider | ^2.1.3 | CSV export temp dir |
| csv | ^6.0.0 | CSV generation |
| package_info_plus | ^8.0.2 | App version display |

---

## Ad Revenue Estimates

| Scenario | DAU | Est. Monthly |
|---|---|---|
| Conservative | 2,000 | ~$150 |
| Realistic | 10,000 | ~$3,200 |
| Optimistic | 50,000 | ~$47,000 |

---

## Roadmap

| Version | Highlights |
|---|---|
| **v1.0** | Core focus timer, streaks, badges, daily challenges |
| **v1.1** | Shop, chain mode, leaderboard, streak calendar, weekly challenges |
| **v1.2** | Ambient sounds, Pro subscription, social rooms, custom challenges, advanced analytics |
| **v2.0** | Cloud sync, real-time social (Firebase), iOS release, widget support |
