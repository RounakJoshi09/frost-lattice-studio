# Testing 16 KB Page Size Compatibility

## Before Building

1. **Clean the project:**
   ```bash
   cd v2.0
   flutter clean
   flutter pub get
   ```

2. **Build the release APK/AAB:**
   ```bash
   flutter build appbundle --release
   ```

## Testing Methods

### Method 1: Using Android Emulator (Recommended)
Google provides emulators with 16 KB page size support for testing:

1. Download Android SDK Platform Tools 35 or higher
2. Create an emulator with 16 KB page size:
   ```bash
   # List available system images
   sdkmanager --list | findstr "system-images"
   
   # Download a 16KB compatible system image
   sdkmanager "system-images;android-35;google_apis;x86_64"
   
   # Create AVD with 16KB page size
   avdmanager create avd -n test_16kb -k "system-images;android-35;google_apis;x86_64"
   ```

3. Start emulator and test your app

### Method 2: Using Gradle Task
Run this command to check for 16 KB compatibility issues:
```bash
cd v2.0/android
./gradlew checkRelease16KbPageSize
```

### Method 3: Manual APK Analysis
Use Google's testing tools:
```bash
bundletool build-apks --bundle=app-release.aab --output=app.apks
bundletool get-device-spec --output=device-spec.json
bundletool extract-apks --apks=app.apks --output-dir=apk-output --device-spec=device-spec.json
```

## Common Issues and Fixes

### Issue 1: Native Libraries Not Compatible
If you see "ELF load command address/offset not properly aligned" errors:

**Solution:** Update all packages with native code:
- Update `ffi` package
- Update `path_provider` 
- Update `shared_preferences`
- Update Firebase packages

### Issue 2: Third-party SDKs
Some third-party native libraries may not support 16 KB:

**Solution:** 
- Check if newer versions are available
- Contact library maintainers
- Consider alternative packages

### Issue 3: Custom Native Code
If you have custom native modules:

**Solution:** Recompile with proper alignment flags:
```
-Wl,-z,max-page-size=16384
```

## Verification Checklist

- [ ] App builds successfully without errors
- [ ] App installs on 16 KB emulator
- [ ] App launches without crashes
- [ ] All features work correctly
- [ ] No alignment-related crashes in logs

## References
- [Android 16 KB page sizes guide](https://developer.android.com/guide/practices/page-sizes)
- [Test 16 KB page sizes](https://developer.android.com/guide/practices/page-sizes#test-16kb)
