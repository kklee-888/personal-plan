# Flutter Installation Guide for Windows

## Step-by-Step Installation

### 1. Download Flutter SDK

1. Go to: https://docs.flutter.dev/get-started/install/windows
2. Download the latest stable release (ZIP file)
3. Extract to: `C:\src\flutter`
   - **Important**: Do NOT extract to a directory like `C:\Program Files\` that requires elevated privileges

### 2. Update PATH Environment Variable

1. Search for "Environment Variables" in Windows Start menu
2. Click "Edit the system environment variables"
3. Click "Environment Variables" button
4. Under "User variables", find "Path" and click "Edit"
5. Click "New" and add: `C:\src\flutter\bin`
6. Click "OK" on all dialogs

### 3. Verify Installation

Open a **new** Command Prompt or PowerShell window:

```bash
flutter --version
```

You should see Flutter version information.

### 4. Run Flutter Doctor

```bash
flutter doctor
```

This will check your environment and display a report. You'll likely see some items marked with [!] or [✗].

### 5. Install Android Studio

1. Download from: https://developer.android.com/studio
2. Run the installer
3. During installation, make sure to install:
   - Android SDK
   - Android SDK Platform
   - Android Virtual Device

### 6. Configure Android Studio

1. Open Android Studio
2. Go to: **File → Settings → Appearance & Behavior → System Settings → Android SDK**
3. Click "SDK Platforms" tab
4. Check "Android 14.0 (UpsideDownCake)" (API Level 34)
5. Click "SDK Tools" tab
6. Check:
   - Android SDK Build-Tools
   - Android SDK Command-line Tools
   - Android Emulator
   - Android SDK Platform-Tools
7. Click "Apply" and wait for downloads

### 7. Accept Android Licenses

```bash
flutter doctor --android-licenses
```

Type `y` to accept all licenses.

### 8. Verify Complete Setup

```bash
flutter doctor -v
```

You should see:
- [✓] Flutter
- [✓] Android toolchain
- [✓] Android Studio

### 9. Create Android Emulator (Optional but Recommended)

1. Open Android Studio
2. Click "More Actions" → "Virtual Device Manager"
3. Click "Create Device"
4. Select "Pixel 6" (or any phone)
5. Select "UpsideDownCake" (API 34)
6. Click "Finish"

### 10. Test Flutter

Navigate to the expense tracker project:

```bash
cd c:\personal-plan\expense_tracker
flutter pub get
flutter run
```

If you have an emulator running or device connected, the app will launch!

## Troubleshooting

### "flutter is not recognized"
- Make sure you added `C:\src\flutter\bin` to PATH
- Restart your terminal/command prompt
- Restart your computer if needed

### "Android licenses not accepted"
```bash
flutter doctor --android-licenses
```

### "No devices found"
- Start an Android emulator from Android Studio
- Or connect a physical Android device with USB debugging enabled

### "Gradle build failed"
- Make sure you have Java installed
- Android Studio includes JDK, so this should work automatically

### "SDK location not found"
Create `android/local.properties`:
```properties
sdk.dir=C:\\Users\\YOUR_USERNAME\\AppData\\Local\\Android\\Sdk
```
Replace YOUR_USERNAME with your Windows username.

## Quick Reference

```bash
# Check Flutter version
flutter --version

# Check environment
flutter doctor

# Get dependencies
flutter pub get

# Run app
flutter run

# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release

# Clean build
flutter clean
```

## Next Steps

After installation:
1. Navigate to `c:\personal-plan\expense_tracker`
2. Run `flutter pub get`
3. Run `flutter run` to test the app
4. Follow the DEPLOYMENT_GUIDE.md to publish to Play Store

---

**Need Help?**
- Official docs: https://docs.flutter.dev
- Flutter community: https://flutter.dev/community
