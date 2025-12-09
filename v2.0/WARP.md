# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

**InfixEdu (Eduwhiz)** - A Flutter-based School ERP mobile application supporting multiple user roles: Students, Teachers, Parents, Admins, Principals, and Receptionists.

- **Package Name**: infixedu
- **Version**: 2.6.3+48
- **SDK**: Dart >=3.0.0 <4.0.0
- **Domain**: https://eduwhiz.in

## Common Commands

### Development

```powershell
# Navigate to project directory
cd v2.0

# Get dependencies
flutter pub get

# Run the app
flutter run

# Run on specific device
flutter run -d <device_id>

# Build APK
flutter build apk --release

# Build app bundle
flutter build appbundle --release
```

### Assets & Icons

```powershell
# Generate app icons
flutter pub run flutter_launcher_icons:main

# Generate splash screen
flutter pub run flutter_native_splash:create
```

### Code Quality

```powershell
# Analyze code
flutter analyze

# Format code
flutter format lib/

# Clean build artifacts
flutter clean
```

### Testing

```powershell
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart
```

## Architecture

### Layered Architecture Pattern

The app follows a **BLoC (Business Logic Component) + Repository + API Provider** pattern for state management:

```
Screens/UI
    ↓
  BLoC (Business Logic)
    ↓
Repository (Data Abstraction)
    ↓
API Provider (Network Calls)
    ↓
API Endpoints
```

**Example flow** (Admin Staff feature):
- `StaffListScreen.dart` → UI Layer
- `StaffBloc.dart` → Business Logic (RxDart BehaviorSubject)
- `StaffRepository.dart` → Data abstraction
- `StaffApiProvider.dart` → HTTP requests

### Directory Structure

```
lib/
├── config/                 # App configuration (domain, assets paths)
├── firebase_options.dart   # Firebase configuration
├── generated/              # Generated code
├── localization/           # Multi-language support
├── main.dart               # App entry point
├── paymentGateway/         # Payment integrations (PayPal, Paytm, RazorPay, SubPaisa)
├── provider/               # Global providers (login_provider, notification_provider)
├── screens/                # UI screens by role
│   ├── admin/              # Admin features (fees, library, staff, transport, dormitory)
│   │   ├── ApiProvider/    # API providers
│   │   ├── Bloc/           # BLoC state management
│   │   └── Repository/     # Data repositories
│   ├── parent/             # Parent features (child list, fees)
│   ├── principal/          # Principal features (notice board, attendance reports)
│   ├── receptionist/       # Receptionist features (visitors, gate pass, admission enquiry)
│   ├── student/            # Student features (homework, exams, library, attendance)
│   ├── teacher/            # Teacher features (attendance, homework, content, exams)
│   └── zoom/               # Zoom virtual classes/meetings
├── utils/                  # Utilities
│   ├── apis/               # API endpoints (Apis.dart)
│   ├── custom_widgets/     # Reusable widgets
│   ├── exception/          # Exception handling
│   ├── model/              # Data models (Student, Teacher, Attendance, etc.)
│   ├── server/             # Server utilities
│   ├── widget/             # Common widgets
│   ├── Utils.dart          # Helper functions
│   ├── error.dart          # Error handling
│   └── theme.dart          # App theme
└── webview/                # Webview screens
```

### Key Configuration Files

- **lib/config/app_config.dart**: Domain name, asset paths
- **lib/utils/apis/Apis.dart**: All API endpoints (centralized)
- **lib/utils/Utils.dart**: Shared utilities (SharedPreferences, file downloads, toasts)
- **lib/main.dart**: App initialization, Firebase setup, screen orientation

### Role-Based Screen Architecture

Each role has dedicated screens under `lib/screens/{role}/`:

- **admin**: Administrative functions (fees, staff, library, transport, dormitory)
- **teacher**: Academic management (attendance, homework, exams, content)
- **student**: Student portal (homework, exams, library, attendance, fees)
- **parent**: Parent access (child information, fees)
- **principal**: Oversight features (notice board, reports)
- **receptionist**: Front desk operations (visitors, gate pass, admissions)

### State Management

- **flutter_bloc**: BLoC pattern for complex state
- **scoped_model**: Legacy state management (some screens)
- **provider**: Global state (login, notifications)
- **RxDart**: Reactive programming with BehaviorSubject streams

## Key Conventions

### API Integration

All API endpoints are defined in `lib/utils/apis/Apis.dart` with:
- Base URL: `InfixApi.root` (https://eduwhiz.in/)
- API Base: `InfixApi.baseApi` (https://eduwhiz.in/api/)
- School-scoped endpoints include `schoolId` parameter
- Token authentication via headers: `Utils.setHeader(token)`

### Shared Preferences

Use `Utils` class for persistent storage:
```dart
await Utils.saveStringValue('key', value);
String? value = await Utils.getStringValue('key');
await Utils.saveIntValue('locale', 0);
await Utils.saveBooleanValue('isLoggedIn', true);
```

### Navigation

Use `ScaleRoute` for custom page transitions:
```dart
Navigator.push(context, ScaleRoute(page: TargetScreen()));
```

### File Downloads

Files are downloaded to:
- Android: `/storage/emulated/0/Download/Eduwhiz`
- iOS: App Documents `/Downloads/Eduwhiz`

Use `Utils.downloadFile(url, context, title)` for handling downloads.

### Multi-language Support

Language files: `assets/locale/localization_{code}.json`
```dart
String translated = await Utils.getTranslatedLanguage('en', 'key');
```

### Firebase Integration

- **Firebase Core**: Initialized in `main.dart`
- **Firebase Messaging**: Push notifications
- FCM token stored via `InfixApi.setToken(id, token)`

## Domain Configuration

**CRITICAL**: Update domain in TWO locations when deploying:
1. `lib/config/app_config.dart` → `AppConfig.domainName`
2. `lib/utils/apis/Apis.dart` → `InfixApi.root`

## Custom Branding

Update these assets in `assets/config/`:
- `app_icon.png` - App launcher icon
- `app_logo.png` - In-app logo
- `app_toolbar_bg.png` - Toolbar background
- `login_bg.png` - Login screen background
- `splash_bg.png` - Splash screen background
- `splash_logo.png` - Splash screen logo
- `splash_top_line.png` - Splash screen decoration

After updating icons/splash:
```powershell
flutter pub run flutter_launcher_icons:main
flutter pub run flutter_native_splash:create
```

## Payment Gateway Configuration

Payment gateways are in `lib/paymentGateway/`:
- PayPal
- Paytm
- RazorPay
- SubPaisa

Configure credentials in respective gateway files before enabling payments.

## Screen Util & Responsive Design

Uses `flutter_screenutil` with design size 360x690:
```dart
fontSize: ScreenUtil().setSp(16.0)
```

## Common Patterns

### Creating a new feature with BLoC

1. Create model in `lib/utils/model/`
2. Create API provider in appropriate `ApiProvider/` directory
3. Create repository in appropriate `Repository/` directory
4. Create BLoC in appropriate `Bloc/` directory
5. Create UI screen consuming the BLoC

### Adding new API endpoint

Add to `lib/utils/apis/Apis.dart`:
```dart
static String myNewEndpoint(dynamic schoolId, dynamic id) {
  return baseApi + "school/$schoolId/my-endpoint/$id";
}
```

### Error Handling

Use `Utils.showToast(message)` for user feedback and standard try-catch blocks for error handling.

## Windows Development Notes

This project is being developed on Windows. Use PowerShell for commands. Paths use Windows-style backslashes (`\`).

## Important Dependencies

- **dio**: HTTP client for API calls
- **flutter_bloc**: State management
- **shared_preferences**: Local storage
- **firebase_core** & **firebase_messaging**: Push notifications
- **permission_handler**: Runtime permissions
- **flutter_screenutil**: Responsive UI
- **cached_network_image**: Image caching
- **syncfusion_flutter_pdf**: PDF generation
- **flutter_quill** & **html_editor_enhanced**: Rich text editing
- **url_launcher**: External URLs and phone dialer
- **file_picker** & **image_picker**: File selection

## Firebase Configuration

Project: `eduwhiz-c1121`
- Android: `1:971863160853:android:1bc2d1d426e1df7099361c`
- iOS: `1:971863160853:ios:fcee80c51294ae1f99361c`

Configuration file: `lib/firebase_options.dart`
