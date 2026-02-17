# Expense Tracker - Flutter App

A beautiful, feature-rich personal spending tracker app built with Flutter and Dart, ready for Google Play Store deployment.

## Features

### 💰 Core Functionality
- **Transaction Management**: Add, edit, and delete income/expense transactions
- **Category System**: 10 predefined categories with custom category support
- **Smart Filtering**: Search and filter transactions by category, date, and keywords
- **Offline-First**: Local SQLite database for fast, reliable data storage

### 📊 Analytics & Insights
- **Dashboard**: Real-time balance, monthly income/expense summary
- **Visual Charts**: Pie charts for category breakdown, bar charts for trends
- **Export**: CSV export with share functionality

### 🎨 Premium UI/UX
- **Material Design 3**: Modern, beautiful interface
- **Dark Mode**: Automatic dark/light theme support
- **Smooth Animations**: Polished transitions and interactions
- **Responsive Design**: Works on all Android screen sizes

## Screenshots

*Add screenshots here after running the app*

## Installation & Setup

### Prerequisites

1. **Install Flutter SDK**
   - Download from: https://docs.flutter.dev/get-started/install/windows
   - Extract to `C:\src\flutter`
   - Add to PATH: `C:\src\flutter\bin`

2. **Install Android Studio**
   - Download from: https://developer.android.com/studio
   - Install Android SDK (API 34)
   - Install Android SDK Command-line Tools

3. **Verify Installation**
   ```bash
   flutter doctor
   ```
   Ensure all checkmarks are green (except iOS if on Windows)

4. **Accept Android Licenses**
   ```bash
   flutter doctor --android-licenses
   ```

### Running the App

1. **Navigate to project directory**
   ```bash
   cd c:\personal-plan\expense_tracker
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Run on emulator or device**
   ```bash
   flutter run
   ```

4. **Build for release**
   ```bash
   flutter build apk --release
   ```
   The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

## Google Play Store Deployment

### Step 1: Create App Signing Key

```bash
keytool -genkey -v -keystore c:\personal-plan\expense_tracker\android\app\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Important**: Save the password securely!

### Step 2: Configure Signing

Create `android/key.properties`:
```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=upload
storeFile=upload-keystore.jks
```

Update `android/app/build.gradle` signing config to use the key.properties file.

### Step 3: Build Release Bundle

```bash
flutter build appbundle --release
```

The AAB will be at: `build/app/outputs/bundle/release/app-release.aab`

### Step 4: Google Play Console Setup

1. **Create Developer Account**
   - Go to: https://play.google.com/console
   - Pay one-time $25 registration fee

2. **Create New App**
   - App name: "Expense Tracker" (or your preferred name)
   - Default language: English
   - App/Game: App
   - Free/Paid: Free

3. **Upload AAB**
   - Go to Production → Create new release
   - Upload the `app-release.aab` file

4. **Store Listing**
   - App name: Expense Tracker
   - Short description: Track your spending with beautiful charts and insights
   - Full description: (See below)
   - Screenshots: Minimum 2 phone screenshots
   - Feature graphic: 1024 x 500 px
   - App icon: 512 x 512 px

5. **Content Rating**
   - Complete the questionnaire
   - App will likely be rated "Everyone"

6. **Pricing & Distribution**
   - Free
   - Select countries
   - Accept terms

### Suggested Store Description

```
Track Your Spending with Ease

Expense Tracker is a beautiful, easy-to-use personal finance app that helps you understand where your money goes.

✨ KEY FEATURES:
• Add income and expenses in seconds
• 10 pre-built categories (Food, Transport, Shopping, etc.)
• Beautiful charts and analytics
• Search and filter transactions
• Export to CSV
• Dark mode support
• Works offline - no internet required

📊 INSIGHTS:
• See your monthly balance at a glance
• Pie charts show spending by category
• Track trends over time
• Identify your top spending categories

🎨 BEAUTIFUL DESIGN:
• Modern Material Design 3 interface
• Smooth animations
• Intuitive navigation
• Premium look and feel

💾 YOUR DATA, YOUR DEVICE:
• All data stored locally on your device
• No account required
• Complete privacy
• Fast and reliable

Perfect for anyone who wants to take control of their finances without complicated budgeting apps!

Download now and start tracking your spending today!
```

## Project Structure

```
lib/
├── models/              # Data models
│   ├── transaction_model.dart
│   └── category_model.dart
├── services/            # Database and services
│   └── database_helper.dart
├── providers/           # State management
│   ├── transaction_provider.dart
│   └── category_provider.dart
├── screens/             # UI screens
│   ├── home_screen.dart
│   ├── dashboard_screen.dart
│   ├── transactions_screen.dart
│   ├── analytics_screen.dart
│   └── add_transaction_screen.dart
├── widgets/             # Reusable widgets
│   ├── transaction_card.dart
│   ├── stat_card.dart
│   └── category_icon.dart
├── theme/               # App theming
│   └── app_theme.dart
├── utils/               # Utilities
│   ├── currency_formatter.dart
│   ├── date_formatter.dart
│   └── export_helper.dart
└── main.dart            # App entry point
```

## Dependencies

- **sqflite**: Local database
- **provider**: State management
- **fl_chart**: Beautiful charts
- **intl**: Internationalization
- **share_plus**: Share functionality
- **csv**: CSV export
- **path_provider**: File system access

## Customization

### Change App Name
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<application android:label="Your App Name">
```

### Change Package Name
Edit `android/app/build.gradle`:
```gradle
defaultConfig {
    applicationId "com.yourcompany.yourapp"
}
```

### Add More Categories
Edit `lib/models/category_model.dart` → `getDefaultCategories()`

### Change Currency Symbol
Edit `lib/utils/currency_formatter.dart`:
```dart
symbol: '€',  // Change from '$'
```

## Troubleshooting

### Flutter not recognized
- Ensure Flutter bin directory is in PATH
- Restart terminal/command prompt

### Android licenses not accepted
```bash
flutter doctor --android-licenses
```

### Build fails
```bash
flutter clean
flutter pub get
flutter build apk
```

### Database errors
- Uninstall and reinstall the app
- Database will be recreated automatically

## Future Enhancements

- [ ] Cloud sync with Firebase
- [ ] Budget setting and alerts
- [ ] Recurring transactions
- [ ] Multi-currency support
- [ ] Receipt photo attachment
- [ ] Biometric authentication
- [ ] Widgets for home screen
- [ ] Backup/restore functionality

## License

MIT License - Feel free to use this project for learning or commercial purposes.

## Support

For issues or questions, please create an issue in the repository.

---

**Made with ❤️ using Flutter**
