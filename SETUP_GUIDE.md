# LinkCarge Setup Guide

## 🚀 Quick Start (MVP in 1 Week)

Diese Anleitung bringt dich in **maximal 7 Tagen** von 0 zu einem funktionierenden MVP.

---

## Tag 1: Umgebungs-Setup

### 1. Flutter Installation
```bash
# macOS
brew install --cask flutter

# Verify installation
flutter doctor
```

### 2. IDE Setup
- **VS Code**: Install Flutter + Dart extensions
- **Android Studio**: Install Flutter plugin

### 3. API Keys besorgen

#### Google Maps API
1. [Google Cloud Console](https://console.cloud.google.com)
2. Create Project → Enable "Maps SDK for Android/iOS"
3. Create API Key → Restrict to your app

#### Tesla Developer Account
1. [Tesla Developer Portal](https://developer.tesla.com)
2. Create Application
3. Note: Client ID + Secret
4. Redirect URI: `linkcarge://oauth/callback`

#### Stripe Account
1. [Stripe Dashboard](https://dashboard.stripe.com/register)
2. Get Test Publishable Key
3. Setup webhook endpoint (später)

---

## Tag 2-3: Projekt-Konfiguration

### 1. Clone & Dependencies
```bash
cd LinkCarge-Frontend
flutter pub get
```

### 2. Konfigurationsdatei erstellen
```bash
# lib/core/constants/env.dart
class Env {
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_KEY';
  static const String teslaClientId = 'YOUR_TESLA_CLIENT_ID';
  static const String teslaClientSecret = 'YOUR_TESLA_SECRET';
  static const String stripePublishableKey = 'pk_test_YOUR_KEY';
  static const String apiBaseUrl = 'https://your-backend.com/v1';
}
```

### 3. Native Konfiguration

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<application>
  <meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_KEY"/>
</application>

<!-- Permissions -->
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to find nearby chargers</string>
<key>NSCameraUsageDescription</key>
<string>Take photos of your charger for listing</string>
```

**iOS** (`ios/Runner/AppDelegate.swift`):
```swift
import GoogleMaps

override func application(...) -> Bool {
  GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_KEY")
  return super.application(...)
}
```

### 4. Code Generation
```bash
# Generate model serialization code
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## Tag 4: Backend API Mock Setup

Während Backend entwickelt wird, Mock-Server nutzen:

### Option A: JSON Server
```bash
npm install -g json-server
```

`db.json`:
```json
{
  "chargers": [
    {
      "id": "1",
      "title": "Home Charger Downtown",
      "latitude": 37.7749,
      "longitude": -122.4194,
      "pricePerKwh": 0.35,
      "rating": 4.8,
      "isAvailable": true
    }
  ],
  "users": [],
  "bookings": []
}
```

```bash
json-server --watch db.json --port 3000
```

### Option B: Mockoon
1. Download [Mockoon](https://mockoon.com)
2. Import API schema
3. Run local server

**Update** `lib/core/constants/app_config.dart`:
```dart
static const String baseUrl = 'http://localhost:3000';
```

---

## Tag 5: Run & Test

### 1. iOS Simulator
```bash
open -a Simulator
flutter run
```

### 2. Android Emulator
```bash
# Create AVD in Android Studio
flutter emulators --launch <emulator_id>
flutter run
```

### 3. Physical Device
```bash
# iOS: Enable Developer Mode on device
# Android: Enable USB Debugging

flutter devices
flutter run -d <device_id>
```

---

## Tag 6-7: Feature Testing & Bugfixes

### Test-Checkliste

#### ✅ Onboarding
- [ ] Slides durchblättern
- [ ] "Skip" Button funktioniert
- [ ] "Get Started" navigiert

#### ✅ Authentication
- [ ] Tesla OAuth redirect (verwende Test-Token für Demo)
- [ ] Token wird gespeichert
- [ ] Auto-login beim nächsten Start

#### ✅ Map Screen
- [ ] Karte lädt
- [ ] Marker werden angezeigt
- [ ] Search funktioniert
- [ ] Filter anwendbar
- [ ] Marker-Click → Detail-Screen

#### ✅ Charger Detail
- [ ] Bilder werden geladen
- [ ] Alle Infos angezeigt
- [ ] "Book Now" navigiert zu Booking

#### ✅ Booking Flow
- [ ] Kalender-Auswahl
- [ ] Zeit-Auswahl
- [ ] Preis-Berechnung korrekt
- [ ] Payment Intent erstellt (Test-Modus)

#### ✅ Profile
- [ ] User-Daten laden
- [ ] Dark Mode Toggle
- [ ] Logout funktioniert

#### ✅ Host Listings
- [ ] Form validiert
- [ ] Bilder hochladbar (image_picker)
- [ ] Kalender-Auswahl
- [ ] Submit erstellt Listing

#### ✅ Community
- [ ] Posts laden
- [ ] Like/Unlike funktioniert
- [ ] Neue Posts erstellen

---

## 🐛 Troubleshooting

### Problem: Google Maps zeigt nicht
```bash
# iOS: Überprüfe Info.plist
# Android: Überprüfe API Key in AndroidManifest.xml
# Checke ob Maps SDK in Google Cloud aktiviert ist
```

### Problem: Build Errors
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter run
```

### Problem: Code Generation Fehler
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Problem: iOS Signing
```bash
# Xcode öffnen
open ios/Runner.xcworkspace

# Runner → Signing & Capabilities
# Team auswählen
# Bundle ID anpassen (unique!)
```

---

## 🎯 MVP Feature Priorities

### Must-Have (Week 1)
1. ✅ Onboarding + Auth
2. ✅ Map mit Chargers
3. ✅ Charger Details
4. ✅ Basic Booking Flow
5. ✅ Profil-Screen

### Nice-to-Have (Week 2+)
- [ ] Real-time Chat
- [ ] Push Notifications
- [ ] Payment Processing (Live)
- [ ] Advanced Filters
- [ ] Ratings & Reviews

---

## 📱 Demo-Modus Setup

Für Präsentationen ohne Backend:

```dart
// lib/core/services/demo_data.dart
class DemoData {
  static final chargers = [
    Charger(
      id: '1',
      title: 'Tesla Wall Connector - Downtown',
      latitude: 37.7749,
      longitude: -122.4194,
      pricePerKwh: 0.35,
      // ... weitere Felder
    ),
  ];
}
```

In Providern Demo-Daten verwenden:
```dart
// home_provider.dart
Future<void> loadChargers() async {
  // Für Demo
  state = state.copyWith(
    chargers: DemoData.chargers,
    isLoading: false,
  );
  
  // Später: API call
  // final chargers = await _apiService.getChargers();
}
```

---

## 🚀 Deployment (Bonus)

### TestFlight (iOS)
```bash
flutter build ipa
# Upload via Xcode → Organizer
```

### Google Play Internal Testing (Android)
```bash
flutter build appbundle
# Upload zu Play Console → Internal Testing
```

---

## 📞 Support

Bei Problemen:
1. Check `flutter doctor`
2. Review logs: `flutter run -v`
3. Clean build: `flutter clean && flutter pub get`
4. Google the error message
5. Check Flutter Discord/Stack Overflow

---

**Viel Erfolg! In 1 Woche hast du einen funktionierenden MVP! 🚀⚡**

