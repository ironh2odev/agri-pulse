# AgriPulse 🌾🐛

**Offline-First Pest Early-Warning System for Zimbabwe**

AgriPulse is a Flutter mobile application designed to help farmers in Zimbabwe and similar regions report pest sightings, view pest outbreak maps, access pest library information, and receive early-warning alerts about pest outbreaks in their area.

## 📱 Features

### MVP Features Implemented:

1. **Report Pest Sighting** (Offline-First)
   - Select pest from Zimbabwe pest library
   - Set severity level (low/medium/high)
   - Capture photo (optional)
   - GPS location automatically captured
   - Save offline, auto-sync when online

2. **Map View**
   - Google Maps showing nearby pest reports
   - Filter by pest type
   - Filter by time range (7/30 days)
   - Color-coded severity markers

3. **Pest Library** (Offline)
   - Browse Zimbabwe pest database
   - Search functionality
   - Detailed pest information
   - Control guidance for each pest

4. **Alerts**
   - Automatic detection of outbreaks (3+ reports within 10km in 48h)
   - Visual alert cards with severity indicators
   - Real-time monitoring

## 🏗️ Architecture

The project follows **Clean Architecture** principles:

```
lib/
├── core/
│   └── providers/
│       ├── location_provider.dart
│       └── sync_provider.dart
├── features/
│   └── pest/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── firebase_service.dart
│       │   │   └── isar_service.dart
│       │   ├── models/
│       │   │   ├── pest_model.dart
│       │   │   └── pest_report_model.dart
│       │   └── repositories/
│       │       ├── pest_repository.dart
│       │       └── pest_report_repository.dart
│       ├── providers/
│       │   ├── pest_providers.dart
│       │   └── pest_report_providers.dart
│       └── presentation/
│           └── screens/
│               ├── home_screen.dart
│               ├── report_screen.dart
│               ├── map_screen.dart
│               ├── library_screen.dart
│               └── alerts_screen.dart
└── main.dart
```

## 🛠️ Tech Stack

- **Framework:** Flutter 3.16.0+
- **State Management:** Riverpod
- **Local Database:** Isar (offline-first)
- **Backend:** Firebase (Firestore, Storage, optional Auth)
- **Location:** geolocator + permission_handler
- **Maps:** google_maps_flutter
- **Connectivity:** connectivity_plus
- **Image Capture:** image_picker

## 🚀 Setup Instructions

### Prerequisites

1. **Flutter SDK** (3.0.0 or higher)
   ```bash
   flutter --version
   ```

2. **Android Studio** (for Android emulator)
   - Download from: https://developer.android.com/studio

3. **VS Code Extensions** (optional but recommended)
   - Flutter
   - Dart

### Installation Steps

1. **Clone the repository** (or navigate to the project folder)
   ```bash
   cd /path/to/agri-pulse
   ```

2. **Accept Android licenses** (if not already done)
   ```bash
   flutter doctor --android-licenses
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Generate Isar code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. **Set up Firebase** (see Firebase Configuration below)

6. **Set up Google Maps API** (see Google Maps Setup below)

### Firebase Configuration

#### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select existing project
3. Follow the setup wizard

#### Step 2: Add Android App

1. In Firebase Console, click "Add app" → Android
2. Register app with package name: `com.agripulse.agri_pulse`
3. Download `google-services.json`
4. Place file in: `android/app/google-services.json`

#### Step 3: Enable Firebase Services

1. **Firestore Database:**
   - Go to Firestore Database
   - Create database (start in test mode for MVP)
   - Security rules for production:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /pest_reports/{report} {
         allow read: if true;
         allow create: if request.auth != null || true; // For MVP, allow anonymous
       }
     }
   }
   ```

2. **Firebase Storage:**
   - Go to Storage
   - Get started (test mode for MVP)
   - Security rules:
   ```javascript
   rules_version = '2';
   service firebase.storage {
     match /b/{bucket}/o {
       match /pest_photos/{photo} {
         allow read: if true;
         allow write: if request.auth != null || true; // For MVP, allow anonymous
       }
     }
   }
   ```

3. **Firebase Authentication** (Optional for MVP)
   - Enable Anonymous authentication if you want user tracking

#### Step 4: Update Android Configuration

Add to `android/app/build.gradle`:
```gradle
dependencies {
    // ... other dependencies
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
}
```

Add to `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

Add to bottom of `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### Google Maps Setup

1. **Get API Key:**
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create or select project
   - Enable "Maps SDK for Android"
   - Create credentials → API Key

2. **Add to Android Manifest:**

Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<manifest ...>
    <application ...>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_API_KEY_HERE"/>
        ...
    </application>
</manifest>
```

3. **Add Permissions:**

In same `AndroidManifest.xml`, add before `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

### Location & Camera Permissions

Already configured in the codebase, but ensure your `AndroidManifest.xml` has:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

## 🏃 Running the App

### 1. Start Android Emulator

```bash
# List available emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator_id>
```

Or open Android Studio → AVD Manager → Start emulator

### 2. Run the App

```bash
flutter run
```

For release build:
```bash
flutter build apk --release
```

## 📝 Project Structure Details

### Data Models

- **PestModel**: Stores pest library information (name, description, control guidance)
- **PestReportModel**: Stores user-submitted pest sightings with sync status

### Offline-First Implementation

1. All reports saved locally in Isar database
2. Sync status tracked per report (pending/syncing/synced/failed)
3. Auto-sync triggered when:
   - App detects internet connectivity
   - User manually triggers sync
   - Periodic background sync (every 5 minutes)

### State Management

Using Riverpod providers:
- `pestRepositoryProvider`: Access to pest library
- `pestReportRepositoryProvider`: Access to report data
- `syncServiceProvider`: Handles background sync
- `locationServiceProvider`: GPS location access
- `connectivityProvider`: Network status monitoring

## 🌍 Zimbabwe Pest Database

The app includes a pre-populated database of common Zimbabwe pests:
- Fall Armyworm
- Maize Stalk Borer
- Aphids
- Cutworms
- Whitefly
- Cotton Bollworm
- Red Spider Mite
- Termites

Located in: `assets/data/zimbabwe_pests.json`

To add more pests, edit this file and restart the app (or clear app data).

## 🔧 Development

### Running Code Generation

When you modify Isar models:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Watch mode (auto-regenerate):
```bash
flutter pub run build_runner watch
```

### Testing Without Firebase

The app will continue to work in offline mode even if Firebase initialization fails. Reports will queue locally until Firebase is properly configured.

### Debug Commands

```bash
# Check for issues
flutter doctor -v

# Clear build
flutter clean
flutter pub get

# View logs
flutter logs

# Install on connected device
flutter install
```

## 📱 User Workflow

1. **First Launch:**
   - Grant location and camera permissions
   - Pest library loads from local JSON

2. **Report Pest:**
   - Select pest from dropdown
   - Set severity
   - Optionally add photo and notes
   - Location auto-captured
   - Saved locally immediately

3. **View Map:**
   - See nearby reports (50km radius)
   - Filter by pest and time
   - Markers color-coded by severity

4. **Check Alerts:**
   - App detects 3+ reports of same pest within 10km in 48h
   - Shows warning card with details

5. **Browse Library:**
   - Search pests
   - View detailed information
   - Read control guidance

## 🚧 Known Limitations (MVP)

- Firebase Auth not required (reports anonymous)
- iOS support not yet implemented
- No push notifications (in-app alerts only)
- Simple geospatial query (bounding box, not true radius)
- No user accounts or report history per user
- Camera only (no gallery selection)

## 🔮 Future Enhancements

- Push notifications for alerts
- User authentication and profiles
- Report history per user
- Photo gallery selection
- iOS support
- Offline map tiles
- Weather integration
- Crop health tracking
- Multi-language support
- SMS-based reporting for feature phones

## 🐛 Troubleshooting

### Build Failures

**Isar code generation errors:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

**Firebase errors:**
- Ensure `google-services.json` is in `android/app/`
- Check Firebase project configuration
- Verify Firebase services are enabled

**Google Maps not showing:**
- Verify API key in `AndroidManifest.xml`
- Ensure Maps SDK for Android is enabled
- Check API key restrictions

### Runtime Issues

**Location not working:**
- Grant location permissions in app settings
- Enable location services on device

**Sync not working:**
- Check internet connectivity
- Verify Firebase configuration
- Check Firebase console for errors

**Images not capturing:**
- Grant camera permission
- Check if device has camera
- Try on physical device (not all emulators support camera)

## 📄 License

This project is created for educational and humanitarian purposes to help farmers in Zimbabwe combat pest outbreaks.

## 👥 Contributing

For issues or feature requests, please document them clearly with:
- Device/emulator details
- Android version
- Steps to reproduce
- Expected vs actual behavior

## 📞 Support

For setup help or questions about the AgriPulse MVP, refer to:
- Flutter documentation: https://docs.flutter.dev/
- Firebase documentation: https://firebase.google.com/docs
- Riverpod documentation: https://riverpod.dev/

---

**Built with ❤️ for Zimbabwe farmers** 🌾

