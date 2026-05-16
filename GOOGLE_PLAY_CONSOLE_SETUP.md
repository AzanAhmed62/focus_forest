# Google Play Console Setup Guide — Focus Forest Pro

This guide walks you through setting up the 3 in-app products for the Pro subscription tier.

---

## Step 1: Create Google Play Developer Account

1. Go to [Google Play Console](https://play.google.com/console)
2. Sign in with your Google account
3. Accept terms and complete the developer registration ($25 one-time fee)
4. Add your app to the console

---

## Step 2: Create Your App in Google Play Console

1. Click **"Create App"**
2. Enter app name: `Focus Forest` (or your preferred name)
3. Select app type: **Game** or **Utilities**
4. Fill in required details (store listing, content rating, etc.)

---

## Step 3: Create In-App Products

Go to **Monetization Program** → **In-app products** → **Create product**

### Product 1: Monthly Subscription

- **Product ID**: `focus_forest_pro_monthly`
- **Product name**: Focus Forest Pro Monthly
- **Product type**: **Subscription**
- **Subscription period**: **One month**
- **Price**: $4.99 USD (adjust per your region/strategy)
- **Description**: Unlock all Pro features for one month

### Product 2: Yearly Subscription

- **Product ID**: `focus_forest_pro_yearly`
- **Product name**: Focus Forest Pro Yearly
- **Product type**: **Subscription**
- **Subscription period**: **One year**
- **Price**: $39.99 USD (adjust per your region/strategy)
- **Description**: Unlock all Pro features for a full year (20% discount!)

### Product 3: Lifetime Purchase

- **Product ID**: `focus_forest_pro_lifetime`
- **Product name**: Focus Forest Pro Lifetime
- **Product type**: **One-time purchase (Non-consumable)**
- **Price**: $99.99 USD (adjust per your region/strategy)
- **Description**: Unlock all Pro features forever, one-time payment

---

## Step 4: Update Your Flutter Code

### Option A: Using Real AdMob ID

1. Go to [AdMob Console](https://admob.google.com)
2. Sign up and create an app
3. Copy your **App ID** (format: `ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`)
4. Paste into `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY" />
```

### Option B: Testing (Development)

For dev testing, keep the Google Play Console test ID and use:

- **AndroidManifest.xml**: Can use test ID `ca-app-pub-3940256099942544~3347511713`
- **In-app purchase**: Testing mode is enabled automatically in dev builds

---

## Step 5: Link Google Play Store to Your App

1. In Google Play Console, go to **Setup** → **App signing**
2. Generate or upload your signing key
3. Get the **SHA1 certificate fingerprint**
4. Add it to Firebase (if using Cloud Firestore for user data later)

---

## Step 6: Configure Billing Permissions

Ensure your `android/app/src/main/AndroidManifest.xml` has:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />

<!-- In-app purchase billing permission -->
<uses-permission android:name="com.android.vending.BILLING" />
```

✅ **Already added in your project**

---

## Step 7: Testing In-App Purchases

### Test Accounts in Google Play Console

1. Go to **Setup** → **License testers**
2. Add your Google account as a **Tester**
3. Install app on your test device
4. In-app purchases will work in sandbox mode

### Test Card Numbers

Use Google Play Console's test payment methods, not real cards.

---

## Step 8: App Review & Release

1. Complete all required store listing details
2. Upload APK/AAB bundle
3. Add screenshots, description, content rating
4. Submit for review (~24 hours)
5. Once approved, go **live** on Google Play Store

---

## Subscription Refund Policy

Configure your refund policy in **Info & policies** → **Subscription policies**

- Google Play allows 14-day free trial refunds automatically
- Customize grace period and cancellation options

---

## Code Reference

Your `subscription_provider.dart` already has the SKU IDs configured:

```dart
const kProMonthlyId  = 'focus_forest_pro_monthly';
const kProYearlyId   = 'focus_forest_pro_yearly';
const kProLifetimeId = 'focus_forest_pro_lifetime';
```

No code changes needed—just create the products in Google Play Console with matching IDs.

---

## Troubleshooting

| Issue                           | Solution                                                      |
| ------------------------------- | ------------------------------------------------------------- |
| Products not showing in app     | Ensure product IDs match exactly in Google Play Console       |
| "Unknown error" during purchase | Check billing account is active and test device is registered |
| Subscription not activating     | Wait 1-2 minutes for Google Play to sync, then restart app    |
| AdMob banner not showing        | Use test device IDs, don't tap real ads during development    |

---

## Next Steps

1. ✅ Set up Google Play Console account
2. ✅ Create the 3 in-app products
3. ✅ Add your test account as a license tester
4. ✅ Build APK and test on device
5. ✅ Complete store listing and submit for review
6. ✅ Launch on Google Play Store!

---

**Questions?** Check the [Google Play Billing Library docs](https://developer.android.com/google/play/billing/integrate)
