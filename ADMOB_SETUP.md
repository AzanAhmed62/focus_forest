# AdMob Setup Guide

## 1. Register your app at https://admob.google.com

## 2. Create Ad Units
- Banner Ad    → for Stats / Rewards bottom banner
- Interstitial → shown after session completion
- Rewarded     → "Watch to earn double points!" opt-in

## 3. Add your IDs to the app

Create `lib/core/constants/ad_constants.dart`:

```dart
class AdConstants {
  AdConstants._();

  // ── Replace these test IDs with your real AdMob IDs before release ──────
  static const String bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111'; // test
  static const String interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712'; // test
  static const String rewardedAdUnitId =
      'ca-app-pub-3940256099942544/5224354917'; // test
}
```

## 4. Implement AdMob in ad_service.dart (see lib/shared/services/ad_service.dart)

## 5. Privacy compliance
- Implement UMP (User Messaging Platform) consent for EU/GDPR users
- See: https://developers.google.com/admob/flutter/eu-consent
