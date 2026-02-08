# App Update Service Setup Guide

This document explains how to configure the cross-platform app update functionality for both Android and iOS.

## Overview

The `AppUpdateService` provides automatic update checking for both platforms:
- **Android**: Uses Google Play In-App Updates API (seamless, native updates)
- **iOS**: Checks App Store version and redirects users to update

## Setup Instructions

### 1. Install Dependencies

The required dependencies are already in `pubspec.yaml`:
```yaml
dependencies:
  in_app_update: ^4.1.4        # Android in-app updates
  package_info_plus: ^8.0.0    # Get current app version
  http: ^0.13.5                # Fetch App Store version
  url_launcher: ^6.1.11        # Open App Store
```

Run:
```bash
flutter pub get
```

### 2. Android Setup (Already Working)

Android setup is complete! The Google Play In-App Updates API works automatically when:
- App is distributed via Google Play Store
- New version is uploaded to Play Console
- Users have the app installed

**No additional configuration needed for Android.**

### 3. iOS Setup (Action Required)

#### Step 1: Get Your App Store ID

Once your app is published to the App Store:

1. Go to [App Store Connect](https://appstoreconnect.apple.com/)
2. Navigate to your app
3. Find the App Store ID (numeric ID in the URL or app details)
   - Example URL: `https://apps.apple.com/app/idXXXXXXXXX`
   - The `XXXXXXXXX` is your App Store ID

#### Step 2: Update AppUpdateService.dart

Replace the placeholder in `lib/utils/AppUpdateService.dart`:

```dart
// Line 80 - Replace this:
const appStoreId = 'YOUR_APP_STORE_ID';

// With your actual App Store ID:
const appStoreId = '123456789';  // Your actual ID
```

#### Step 3: Verify Info.plist (Optional)

Ensure `ios/Runner/Info.plist` allows external URLs (usually already configured):

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>https</string>
    <string>http</string>
</array>
```

### 4. Testing

#### Test Android Updates:
1. Build and upload to Google Play Console (Internal Testing track)
2. Install that version on device
3. Upload a newer version to Play Console
4. Open the app - update prompt should appear

#### Test iOS Updates:
1. Ensure App Store ID is configured (Step 3.2 above)
2. Build and test on simulator or device
3. If current version < App Store version, update dialog appears
4. Tapping "Update Now" opens App Store

#### Test Without App Store (Development):
For iOS development before App Store submission, the update check will be skipped (returns null) but won't crash the app.

## Usage

### Automatic Check (Splash Screen)
Already implemented in `SplashScreen.dart`:
```dart
AppUpdateService.checkAndUpdate(context);
```

### Manual Check (Settings/About Page)
Add a "Check for Updates" button:
```dart
ElevatedButton(
  onPressed: () {
    AppUpdateService.checkForUpdatesManually(context);
  },
  child: Text('Check for Updates'),
)
```

## How It Works

### Android Flow:
1. Query Google Play for update availability
2. If available, trigger immediate or flexible update
3. Update downloads and installs through Play Store
4. Show success toast

### iOS Flow:
1. Get current app version from `package_info_plus`
2. Query iTunes Lookup API: `https://itunes.apple.com/lookup?id=APP_STORE_ID`
3. Compare versions (semantic versioning)
4. Show custom dialog if update available
5. Open App Store on "Update Now"

## Version Comparison

The service uses semantic versioning comparison:
- `2.6.5` vs `2.7.0` → Update available ✅
- `2.6.5` vs `2.6.5` → No update ❌
- `2.6.5` vs `2.6.4` → No update ❌

Format: `major.minor.patch`

## Troubleshooting

### iOS update not showing:
- ✅ Verify App Store ID is correct (not 'YOUR_APP_STORE_ID')
- ✅ Check app is published on App Store
- ✅ Ensure newer version exists on App Store
- ✅ Check internet connection
- ✅ View debug logs for API errors

### Android update not showing:
- ✅ App must be installed from Play Store (not sideloaded)
- ✅ Newer version must be published in Play Console
- ✅ Update may not show if device/OS version not supported by new version

### Version not detected:
- ✅ Check `pubspec.yaml` version matches build version
- ✅ Verify version format: `X.Y.Z+buildNumber`

## Configuration Options

### Update Frequency
Currently checks on every app launch (Splash Screen). To change:

```dart
// Check only once per day
final lastCheck = await Utils.getStringValue('lastUpdateCheck');
final now = DateTime.now();
if (lastCheck == null || 
    now.difference(DateTime.parse(lastCheck)).inDays >= 1) {
  await AppUpdateService.checkAndUpdate(context);
  await Utils.saveStringValue('lastUpdateCheck', now.toIso8601String());
}
```

### Force Update
To make updates mandatory:

```dart
// In AppUpdateService._showIOSUpdateDialog(), set:
barrierDismissible: false  // Already set

// Remove "Later" button from actions array
```

## API Reference

### `AppUpdateService.checkAndUpdate()`
```dart
static Future<void> checkAndUpdate(
  BuildContext? context, {
  bool showNoUpdateDialog = false,
})
```
- **context**: BuildContext for dialogs (optional for Android)
- **showNoUpdateDialog**: Show toast if no update available

### `AppUpdateService.checkForUpdatesManually()`
```dart
static Future<void> checkForUpdatesManually(BuildContext context)
```
Shows "Checking..." toast and "No update" message if current.

## Resources

- [Google Play In-App Updates](https://developer.android.com/guide/playcore/in-app-updates)
- [iTunes Lookup API](https://developer.apple.com/library/archive/documentation/AudioVideo/Conceptual/iTuneSearchAPI/)
- [package_info_plus](https://pub.dev/packages/package_info_plus)
- [in_app_update](https://pub.dev/packages/in_app_update)

## License

Part of the InfixEdu (Eduwhiz) project.
