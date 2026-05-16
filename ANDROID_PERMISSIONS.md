# Android Manifest Permissions Required

Add the following to `android/app/src/main/AndroidManifest.xml`
inside the `<manifest>` tag (before `<application>`):

```xml
<!-- Internet access for AdMob -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

<!-- Local notifications (POST_NOTIFICATIONS required for Android 13+) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />

<!-- Screen time / usage stats tracking (user must grant in Settings) -->
<uses-permission
    android:name="android.permission.PACKAGE_USAGE_STATS"
    tools:ignore="ProtectedPermissions" />

<!-- Vibration for session complete feedback -->
<uses-permission android:name="android.permission.VIBRATE" />
```

Inside `<application>`:
```xml
<!-- AdMob App ID — replace with your real ID from AdMob console -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY" />
```
