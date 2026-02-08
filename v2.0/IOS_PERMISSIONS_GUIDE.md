# iOS Permissions Guide

This document outlines all iOS permissions configured in `ios/Runner/Info.plist` for the Eduwhiz app.

## Overview

iOS requires explicit permission declarations in `Info.plist` before accessing sensitive user data or device features. Each permission includes a user-facing description that explains why the app needs access.

## Configured Permissions

### ✅ Media & Files

#### 1. **Camera Access** (`NSCameraUsageDescription`)
```xml
<key>NSCameraUsageDescription</key>
<string>This app requires access to camera to take photos.</string>
```
- **Required for**: Profile pictures, document scanning, ID verification
- **When triggered**: User uploads photo/document via camera
- **iOS Behavior**: Shows system alert on first access attempt

#### 2. **Photo Library Read** (`NSPhotoLibraryUsageDescription`)
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>This app requires access to photo library to select images.</string>
```
- **Required for**: Selecting profile pictures, uploading documents from gallery
- **When triggered**: User selects "Choose from Gallery"
- **iOS Behavior**: Shows system alert on first access attempt

#### 3. **Photo Library Write** (`NSPhotoLibraryAddUsageDescription`)
```xml
<key>NSPhotoLibraryAddUsageDescription</key>
<string>This app requires access to save photos to your library.</string>
```
- **Required for**: Saving downloaded certificates, reports, etc.
- **When triggered**: User downloads and saves files
- **iOS Behavior**: Shows system alert on first save attempt

#### 4. **Microphone Access** (`NSMicrophoneUsageDescription`)
```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app requires access to microphone for voice recording.</string>
```
- **Required for**: Audio notes, voice recordings for assignments
- **When triggered**: User records audio
- **iOS Behavior**: Shows system alert on first access attempt

---

### ✅ File System Access

#### 5. **Documents Folder** (`NSDocumentsFolderUsageDescription`)
```xml
<key>NSDocumentsFolderUsageDescription</key>
<string>This app requires access to documents folder for file management.</string>
```
- **Required for**: Reading/writing app documents
- **When triggered**: File operations within app sandbox
- **iOS Behavior**: Usually automatic within app sandbox

#### 6. **Downloads Folder** (`NSDownloadsFolderUsageDescription`)
```xml
<key>NSDownloadsFolderUsageDescription</key>
<string>This app requires access to downloads folder to save downloaded files.</string>
```
- **Required for**: Saving downloaded study materials, reports, certificates
- **When triggered**: File download operations
- **iOS Behavior**: Shows alert if accessing system Downloads folder

#### 7. **File Sharing** (`UIFileSharingEnabled`)
```xml
<key>UIFileSharingEnabled</key>
<true/>
```
- **Required for**: Allowing users to access app files via iTunes/Finder
- **When triggered**: User connects device to Mac/PC
- **iOS Behavior**: App's Documents folder appears in Finder

#### 8. **Document Picker** (`LSSupportsOpeningDocumentsInPlace`)
```xml
<key>LSSupportsOpeningDocumentsInPlace</key>
<true/>
```
- **Required for**: Opening files directly from Files app
- **When triggered**: User opens app files from iOS Files app
- **iOS Behavior**: Files open in-place without copying

---

### ✅ Additional Features (Optional)

#### 9. **Location (When In Use)** (`NSLocationWhenInUseUsageDescription`)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app may use your location for attendance tracking and location-based features.</string>
```
- **Required for**: Geo-fenced attendance, location-based check-ins
- **When triggered**: If location-based attendance is enabled
- **iOS Behavior**: Shows system alert with "Allow Once/While Using/Don't Allow"
- **Note**: Currently optional - only needed if implementing location features

#### 10. **Contacts** (`NSContactsUsageDescription`)
```xml
<key>NSContactsUsageDescription</key>
<string>This app may access your contacts to help you communicate with teachers and students.</string>
```
- **Required for**: Quick contact selection for messaging
- **When triggered**: If contact picker is implemented
- **iOS Behavior**: Shows system alert on first access attempt
- **Note**: Currently optional - only if implementing contact features

#### 11. **Calendar** (`NSCalendarsUsageDescription`)
```xml
<key>NSCalendarsUsageDescription</key>
<string>This app may access your calendar to add events and reminders for classes and assignments.</string>
```
- **Required for**: Adding events to iOS Calendar app
- **When triggered**: If calendar integration is implemented
- **iOS Behavior**: Shows system alert on first access attempt
- **Note**: Currently optional - only if implementing calendar features

---

### ✅ Network & Background

#### 12. **URL Schemes** (`LSApplicationQueriesSchemes`)
```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>https</string>
    <string>http</string>
</array>
```
- **Required for**: Opening web links, external URLs
- **When triggered**: `url_launcher` or `canLaunchUrl()` calls
- **iOS Behavior**: Allows checking if URLs can be opened

#### 13. **App Transport Security** (`NSAppTransportSecurity`)
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```
- **Required for**: HTTP (non-HTTPS) connections
- **When triggered**: API calls to non-HTTPS endpoints
- **iOS Behavior**: Bypasses ATS restrictions
- **⚠️ Security Note**: Consider using HTTPS only in production

#### 14. **Background Modes** (`UIBackgroundModes`)
```xml
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```
- **Required for**: Push notifications, background data sync
- **When triggered**: Firebase Cloud Messaging notifications
- **iOS Behavior**: Allows app to wake up for notifications

---

## Testing Permissions

### Reset Permissions for Testing:
1. **Settings** → **General** → **Transfer or Reset iPhone** → **Reset** → **Reset Location & Privacy**
2. Or delete and reinstall the app

### Verify Permissions:
1. **Settings** → **Privacy & Security** → Select permission type
2. Check if "Eduwhiz" appears in the list
3. Toggle to grant/revoke access

### Test Each Permission:
- ✅ Camera: Take profile photo
- ✅ Photo Library: Upload from gallery
- ✅ Microphone: Record audio (if implemented)
- ✅ Files: Download study materials
- ✅ Notifications: Receive push notifications

---

## App Store Review Guidelines

When submitting to App Store, Apple reviews:

1. **Purpose Strings Must Be Clear**: Each description must accurately explain why access is needed
2. **No Unused Permissions**: Don't request permissions for unimplemented features
3. **User Control**: Users must be able to deny permissions without app crashing
4. **Graceful Degradation**: App should work (with reduced functionality) if permissions denied

### Current Status:
✅ **Core Permissions** (Camera, Photos, Files): Required and implemented
⚠️ **Optional Permissions** (Location, Contacts, Calendar): Configured but not required unless features are implemented

---

## Troubleshooting

### Permission Not Showing:
1. Check `Info.plist` has correct key name
2. Verify XML formatting is valid
3. Clean and rebuild: `flutter clean && flutter build ios`
4. Delete app and reinstall

### Permission Denied Error:
1. App should handle `PermissionStatus.denied` gracefully
2. Show dialog directing user to Settings
3. Use `openAppSettings()` to help user enable permission

### App Store Rejection:
1. Ensure all permission strings are descriptive
2. Remove unused permissions from `Info.plist`
3. Test that app doesn't crash when permissions denied

---

## Code Usage Examples

### Check Permission Status:
```dart
import 'package:permission_handler/permission_handler.dart';

// Check camera permission
final status = await Permission.camera.status;
if (status.isGranted) {
  // Access camera
} else if (status.isDenied) {
  // Request permission
  final result = await Permission.camera.request();
}
```

### Request Permission:
```dart
// Request photo library access
final status = await Permission.photos.request();
if (status.isGranted) {
  // Pick image
} else if (status.isPermanentlyDenied) {
  // Open app settings
  openAppSettings();
}
```

### Handle Denied Permissions:
```dart
void showPermissionDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Permission Required'),
      content: Text('Please enable camera access in Settings to take photos.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            openAppSettings();
          },
          child: Text('Open Settings'),
        ),
      ],
    ),
  );
}
```

---

## Best Practices

1. **Request Just-In-Time**: Ask for permission only when needed, not at app launch
2. **Explain First**: Show custom dialog explaining why before triggering system alert
3. **Handle Denial**: App should work (with reduced features) if permission denied
4. **Don't Spam**: Only ask once per session if denied
5. **Provide Value**: Users more likely to grant if they understand the benefit

---

## Update Checklist

When adding new features that require permissions:

- [ ] Add permission key to `Info.plist`
- [ ] Write clear, user-friendly description
- [ ] Implement permission request in code
- [ ] Handle denied state gracefully
- [ ] Test on physical device (simulator always grants)
- [ ] Update this documentation
- [ ] Test App Store submission

---

## Related Files

- **Permissions Config**: `ios/Runner/Info.plist`
- **Download Service**: `lib/utils/DownloadService.dart`
- **File Operations**: Multiple files use `permission_handler` package
- **Image Picker**: Uses camera and photo library permissions

---

## Resources

- [Apple: Requesting Permission](https://developer.apple.com/documentation/uikit/protecting_the_user_s_privacy/requesting_access_to_protected_resources)
- [Apple: Info.plist Keys](https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CocoaKeys.html)
- [permission_handler Package](https://pub.dev/packages/permission_handler)
- [Flutter iOS Deployment Guide](https://docs.flutter.dev/deployment/ios)

---

**Last Updated**: February 8, 2026
**App Version**: 2.6.5+50
