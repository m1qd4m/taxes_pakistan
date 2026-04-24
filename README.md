# TaxEase Pakistan

A comprehensive Flutter application for Pakistani tax calculation and filing assistance, targeting freelancers, salaried individuals, and small business owners.

## Features

- **User Authentication**: Firebase-based email/password authentication
- **Tax Calculator**: FBR income tax slabs for all user types (salaried, freelancer, business)
- **Income & Expense Tracker**: Real-time transaction management with Firestore
- **Tax Guide**: Comprehensive tax terms and concepts in English and Urdu
- **Deadline Reminders**: FBR deadline tracking with notifications
- **User Profile**: Profile management and app settings

## Tech Stack

- **Flutter**: Latest stable version
- **Firebase**: Auth, Firestore, Cloud Messaging
- **State Management**: Provider pattern
- **UI Components**: Material Design with custom themes
- **Charts**: fl_chart for monthly summaries
- **Notifications**: Flutter local notifications

## Installation & Setup

### Prerequisites

1. Flutter SDK (latest stable)
2. Android SDK (for Android deployment)
3. Firebase project setup

### Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication (Email/Password)
3. Enable Firestore Database
4. Enable Cloud Messaging
5. Download `google-services.json` and place it in `android/app/`
6. Update the placeholder values in the JSON file with your actual Firebase configuration

### Running the App

1. Clone this repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Android Deployment (Without Android Studio)

### Method 1: Using Flutter CLI

1. **Install Flutter SDK**:
   - Download Flutter SDK from [flutter.dev](https://flutter.dev/docs/get-started/install)
   - Add Flutter to your PATH
   - Run `flutter doctor` to check dependencies

2. **Install Android SDK**:
   ```bash
   # Download Android SDK command line tools
   wget https://dl.google.com/android/repository/commandlinetools-win-9477386_latest.zip
   unzip commandlinetools-win-9477386_latest.zip
   # Set up environment variables
   export ANDROID_HOME=/path/to/android-sdk
   export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools
   ```

3. **Accept Android SDK licenses**:
   ```bash
   flutter doctor --android-licenses
   ```

4. **Create Android Virtual Device (AVD)**:
   ```bash
   # List available system images
   flutter emulators
   # Create an emulator
   flutter emulators --create --name pixel_4 --system android-30-google-apis-playstore
   # Launch emulator
   flutter emulators --launch pixel_4
   ```

5. **Build and Run**:
   ```bash
   # Run in debug mode
   flutter run
   
   # Build APK for release
   flutter build apk --release
   
   # Build App Bundle for Play Store
   flutter build appbundle --release
   ```

### Method 2: Using Command Line Only

1. **Setup Environment**:
   ```bash
   # Set Java home (required for Android build)
   export JAVA_HOME=/path/to/java-17
   
   # Verify setup
   flutter doctor -v
   ```

2. **Build APK**:
   ```bash
   # Debug APK
   flutter build apk --debug
   
   # Release APK (requires signing)
   flutter build apk --release
   ```

3. **Install on Device**:
   ```bash
   # Install via ADB (requires USB debugging enabled)
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```

### Method 3: Using GitHub Actions (Automated)

1. Create `.github/workflows/build.yml`:
   ```yaml
   name: Build and Release
   on:
     push:
       tags:
         - 'v*'
   jobs:
     build:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v3
         - uses: subosito/flutter-action@v2
           with:
             flutter-version: '3.16.0'
         - run: flutter pub get
         - run: flutter build apk --release
         - uses: actions/upload-artifact@v3
           with:
             name: release-apk
             path: build/app/outputs/flutter-apk/app-release.apk
   ```

## App Structure

```
lib/
├── main.dart                 # App entry point
├── constants/
│   └── app_theme.dart       # App theme and colors
├── models/
│   ├── user_model.dart      # User data model
│   └── transaction_model.dart # Transaction data model
├── services/
│   ├── auth_service.dart    # Firebase authentication
│   └── transaction_service.dart # Firestore operations
├── providers/
│   ├── user_provider.dart   # User state management
│   └── transaction_provider.dart # Transaction state management
├── screens/
│   ├── splash_screen.dart   # Splash screen
│   ├── auth_wrapper.dart    # Authentication wrapper
│   ├── login_screen.dart    # Login screen
│   ├── signup_screen.dart   # Signup screen
│   ├── home_screen.dart     # Main dashboard
│   ├── calculator_screen.dart # Tax calculator
│   ├── tracker_screen.dart  # Income/expense tracker
│   ├── guide_screen.dart    # Tax guide
│   ├── deadlines_screen.dart # Deadline reminders
│   └── profile_screen.dart  # User profile
└── widgets/
    ├── custom_text_field.dart # Reusable text field
    ├── summary_card.dart    # Dashboard summary cards
    ├── add_transaction_dialog.dart # Add transaction dialog
    └── edit_profile_dialog.dart # Edit profile dialog
```

## Firebase Data Structure

### Users Collection
```
users/{uid}/
├── name: string
├── email: string
├── userType: "salaried" | "freelancer" | "business"
└── createdAt: timestamp
```

### Transactions Collection
```
users/{uid}/transactions/{txnId}/
├── type: "income" | "expense"
├── amount: number
├── category: string
├── description: string
├── date: timestamp
└── userId: string
```

## Tax Slabs (FY 2024-25)

### Salaried Individuals
- Up to Rs. 600,000 → 0%
- Rs. 600,001 – 1,200,000 → 5% on amount exceeding 600,000
- Rs. 1,200,001 – 2,200,000 → Rs. 30,000 + 15% on amount exceeding 1,200,000
- Rs. 2,200,001 – 3,200,000 → Rs. 180,000 + 25% on amount exceeding 2,200,000
- Rs. 3,200,001 – 4,100,000 → Rs. 430,000 + 30% on amount exceeding 3,200,000
- Above Rs. 4,100,000 → Rs. 700,000 + 35% on amount exceeding 4,100,000

### Freelancers
- IT/freelance export income → Fixed 1% presumptive tax on gross receipts (if registered)
- Otherwise use salaried slabs

## Key Deadlines

- **September 30**: Annual Income Tax Return filing deadline
- **Quarterly Advance Tax**: April 15, August 15, October 15, January 15

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For support and queries:
- Email: support@taxease.pk
- Phone: 0800-TAXEASE
- Hours: 9 AM - 6 PM (Mon-Fri)

---

**Note**: This app is for educational and informational purposes only. For official tax matters, please consult with qualified tax professionals or the FBR.
"# taxes_pakistan" 
