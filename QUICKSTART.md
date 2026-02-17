# Quick Start Guide

## Get Your App Running in 3 Steps!

### Step 1: Install Flutter (30-60 minutes)

See [FLUTTER_SETUP.md](FLUTTER_SETUP.md) for detailed instructions, or:

1. Download Flutter: https://docs.flutter.dev/get-started/install/windows
2. Extract to `C:\src\flutter`
3. Add `C:\src\flutter\bin` to PATH
4. Install Android Studio: https://developer.android.com/studio
5. Run in terminal:
   ```bash
   flutter doctor
   flutter doctor --android-licenses
   ```

### Step 2: Run the App (5 minutes)

```bash
cd c:\personal-plan\expense_tracker
flutter pub get
flutter run
```

**Note**: Make sure you have an Android emulator running or a device connected!

### Step 3: Test It Out!

Try these features:
1. ✅ Tap the **+ Add** button to create a transaction
2. ✅ Switch between **Income** and **Expense**
3. ✅ Select a category (Food, Transport, etc.)
4. ✅ View your balance on the **Dashboard**
5. ✅ Check **Analytics** for charts
6. ✅ **Swipe left** on a transaction to delete it
7. ✅ Use the **search bar** to find transactions

## What's Next?

### Option A: Just Use It Locally
- The app works perfectly on your device/emulator
- All data is saved locally
- No internet required

### Option B: Deploy to Google Play Store
- Follow [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
- Cost: $25 (one-time Google Play Developer fee)
- Timeline: 1-2 weeks including review

## Common Commands

```bash
# Run app in debug mode
flutter run

# Build release APK (for sharing)
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release

# Clean build (if you have issues)
flutter clean
flutter pub get
flutter run
```

## Troubleshooting

**"No devices found"**
- Start Android emulator from Android Studio
- Or connect phone with USB debugging enabled

**"Gradle build failed"**
```bash
flutter clean
flutter pub get
flutter run
```

**"Package not found"**
```bash
flutter pub get
```

## File Locations

After building:
- **APK**: `build/app/outputs/flutter-apk/app-release.apk`
- **AAB**: `build/app/outputs/bundle/release/app-release.aab`

## Need Help?

1. Check [README.md](README.md) for full documentation
2. Check [FLUTTER_SETUP.md](FLUTTER_SETUP.md) for installation help
3. Check [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) for Play Store help

---

**That's it! You're ready to track your spending! 💰📊**
