# 🌿 Focus Forest — Digital Wellness Challenger App

A gamified Android/iOS app that helps users reduce screen time and build
focus habits through timed challenges, streaks, and rewards.

Built with **Flutter + Riverpod**. Based on the Digital Wellness Challenger
Research Report.

---

## Project Structure

```
lib/
├── main.dart                         # Entry point: init prefs, notifications, ProviderScope
├── app.dart                          # MaterialApp.router + BadgeUnlockListener
│
├── core/
│   ├── constants/app_constants.dart  # Colors, spacing, session durations, badge defs, templates
│   ├── theme/app_theme.dart          # Light + dark ThemeData (Poppins font)
│   └── router/app_router.dart        # GoRouter: onboarding guard + shell nav
│
├── shared/
│   ├── models/
│   │   ├── user_model.dart           # Level, XP, streak, badges, lifetime stats
│   │   ├── focus_session_model.dart  # Session type, status, duration, points
│   │   ├── challenge_model.dart      # Daily challenge progress & completion
│   │   └── daily_stats_model.dart    # Per-day focus minutes, sessions, points
│   │
│   ├── providers/
│   │   ├── user_provider.dart        # UserNotifier: onboarding, XP, streaks, badge checks
│   │   ├── focus_session_provider.dart # Timer logic (1-sec tick), abort, complete
│   │   ├── challenge_provider.dart   # Daily challenge generation & progress
│   │   └── stats_provider.dart       # Weekly stats + recent sessions
│   │
│   ├── services/
│   │   ├── storage_service.dart      # SharedPreferences CRUD for all models
│   │   ├── notification_service.dart # flutter_local_notifications wrapper
│   │   └── ad_service.dart           # AdMob banner, interstitial, rewarded ads
│   │
│   └── widgets/
│       ├── scaffold_with_nav.dart    # Bottom nav shell (Home/Stats/Rewards/Settings)
│       ├── badge_unlock_overlay.dart # Listens for new badges → SnackBar celebration
│       ├── level_up_dialog.dart      # Animated level-up modal
│       └── app_loading_screen.dart   # Splash screen
│
└── features/
    ├── onboarding/screens/
    │   └── onboarding_screen.dart    # 3-page: name, goal, summary
    │
    ├── home/
    │   ├── screens/home_screen.dart  # Greeting, streak, progress, CTA, challenges
    │   └── widgets/
    │       ├── streak_card.dart      # Gradient streak display with week dots
    │       ├── challenge_card.dart   # Challenge with progress bar + points
    │       └── daily_progress_card.dart # Goal progress + today's stat chips
    │
    ├── focus_session/
    │   ├── screens/focus_session_screen.dart # Pre-start config + live timer + completion
    │   └── widgets/circular_timer.dart       # Custom arc canvas timer
    │
    ├── stats/screens/stats_screen.dart       # Bar chart, lifetime stats, session list
    │
    ├── rewards/screens/rewards_screen.dart   # Level card, points, badge grid, milestones
    │
    └── settings/screens/settings_screen.dart # Goal, notifications, privacy, reset
```

---

## Getting Started

### Prerequisites
- Flutter 3.19+ (`flutter --version`)
- Dart SDK 3.3+
- Android Studio / VS Code with Flutter plugin

### 1. Create base Flutter project

```bash
flutter create digital_wellness_challenger --org com.yourcompany
cd digital_wellness_challenger
```

### 2. Copy source files

Copy the `lib/` folder from this project into your newly created project,
replacing the default `lib/` directory.

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Android setup

Add permissions to `android/app/src/main/AndroidManifest.xml`
(see `ANDROID_PERMISSIONS.md`).

For AdMob, add your App ID to the manifest's `<application>` block
(see `ADMOB_SETUP.md`).

### 5. Run the app

```bash
flutter run
```

---

## Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management (providers, notifiers) |
| `go_router` | Navigation + deep linking |
| `shared_preferences` | Local persistence (all data stored on device) |
| `fl_chart` | Weekly bar chart on Stats screen |
| `percent_indicator` | Linear/circular progress bars |
| `flutter_local_notifications` | Daily reminders & session complete alerts |
| `google_fonts` | Poppins font |
| `google_mobile_ads` | AdMob (banner, interstitial, rewarded) |
| `intl` | Date/time formatting |
| `uuid` | Unique IDs |

---

## MVP Feature Checklist

- [x] Onboarding: name, daily goal, summary (3-screen PageView)
- [x] Focus Sessions: Pomodoro / Deep Work / custom timer with circular arc
- [x] Pause / Resume / Abort session flow
- [x] Points & XP awarded on session completion
- [x] Level-up system (level * 500 XP threshold)
- [x] Streak counter: consecutive-day tracking with loss aversion messaging
- [x] Weekly dot strip on streak card
- [x] Daily challenges: 4 templates auto-generated each day
- [x] Challenge progress updated automatically after each session
- [x] Badge system: 10 badges with unlock detection + snackbar celebration
- [x] Stats screen: weekly bar chart (fl_chart) + lifetime stats + session list
- [x] Rewards screen: level card, badge grid, next milestone bars
- [x] Settings: goal picker, notification toggle, privacy policy, data reset
- [x] Light & Dark themes (Poppins, Material 3)
- [x] GoRouter with onboarding guard
- [x] AdMob service: banner, interstitial (post-session), rewarded (opt-in)
- [x] Full local persistence via SharedPreferences

---

## Version Roadmap

| Version | Features |
|---|---|
| **v1.0 (MVP)** | Everything in this repo |
| **v1.1** | Social challenges (friend invites, leaderboard) |
| **v1.2** | Virtual shop (unlock themes/avatars with points) |
| **v1.3** | Smart notifications (adaptive nudge times) |
| **v2.0** | iOS release + cloud sync + subscription tier |

---

## Ad Revenue Estimates

| Scenario | DAU | Est. Monthly Revenue |
|---|---|---|
| Conservative | 2,000 | ~$150 |
| Realistic | 10,000 | ~$3,200 |
| Optimistic | 50,000 | ~$47,000 |

Banner eCPM: $0.30–$1.20 | Interstitial: $2.50–$8 | Rewarded: $8–$20

---

## Privacy & Compliance

- All user data stored **locally** on device (no server required for MVP)
- Only collects: session stats, challenge progress, username, daily goal
- No personal data sold or shared
- AdMob integrated; users can opt out of personalized ads in device settings
- GDPR: Add UMP consent flow before EU launch
  (see https://developers.google.com/admob/flutter/eu-consent)
- Google Play Data Safety form: declare usage stats, device info, ad IDs

---

## Psychology Foundations (from Research Report)

| Mechanic | Implementation |
|---|---|
| Habit loop (cue→routine→reward) | Notifications → Focus session → Points/badge |
| Loss aversion | Streak counter + "Don't break the chain!" messaging |
| Variable rewards | Occasional bonus challenges, badge unlocks |
| Implementation intentions | User sets specific daily goal time in onboarding |
| Progress visualization | Circular timer, level XP bar, weekly chart |
| Social proof | (v1.1) Friend challenges, leaderboards |
