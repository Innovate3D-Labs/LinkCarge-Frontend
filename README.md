# LinkCarge - Tesla Charging Sharing Platform

<div align="center">
  <h3>🚗⚡ Airbnb for EV Charging Points</h3>
  <p>A Tesla-exclusive charging sharing platform with clean, minimalistic design</p>
</div>

---

## 📱 Overview

LinkCarge is a cross-platform mobile application (iOS/Android) that connects Tesla owners who want to share their home chargers with those who need charging. Built with Flutter, featuring Tesla-inspired design with black-white aesthetics and red accents.

## ✨ Features

### Core Functionality
- **🗺️ Home/Map Screen**: Interactive Google Maps with charger markers, search, and filters
- **📅 Booking System**: Complete booking flow with Stripe payment integration
- **👤 Profile Management**: Tesla OAuth authentication, vehicle info, verification system
- **🏠 Host Mode**: Create and manage charger listings with calendar availability
- **💬 Community Feed**: Social features with posts, achievements, and gamification
- **⚡ Session Tracking**: Real-time charging session monitoring

### Key Screens
1. **Onboarding** - 3-slide introduction with Tesla OAuth login
2. **Home/Map** - Find nearby chargers with advanced filtering
3. **Profile** - User verification, vehicle info, host/guest toggle
4. **Listings** - Create charger listings with photos and pricing
5. **Bookings** - Manage bookings as guest or host
6. **Community** - Feed with achievements and leaderboard

## 🛠️ Tech Stack

### Framework & Language
- **Flutter**: 3.16+
- **Dart**: 3.2.0+

### State Management
- **Riverpod**: 2.4.9 (modern, type-safe state management)

### Core Dependencies
```yaml
# UI & Design
- cupertino_icons: ^1.0.6
- flutter_svg: ^2.0.9
- loading_animation_widget: ^1.2.0+4
- shimmer: ^3.0.0

# Navigation
- go_router: ^12.1.3

# Maps & Location
- google_maps_flutter: ^2.5.0
- geolocator: ^10.1.0
- geocoding: ^2.1.1

# Networking & API
- dio: ^5.4.0
- retrofit: ^4.0.3
- json_annotation: ^4.8.1

# Storage & Security
- flutter_secure_storage: ^9.0.0
- shared_preferences: ^2.2.2
- local_auth: ^2.1.8

# Authentication
- flutter_appauth: ^6.0.2 (Tesla OAuth)

# Payments
- flutter_stripe: ^10.1.0

# Media
- image_picker: ^1.0.5
- cached_network_image: ^3.3.0

# Other
- table_calendar: ^3.0.9
- stream_chat_flutter: ^7.0.0
```

## 🎨 Design System

### Colors (Tesla-Inspired)
```dart
- Tesla Red: #E31937 (Primary)
- Tesla Black: #181818 (Background Dark)
- Tesla White: #FFFFFF (Background Light)
- Tesla Gray: #393C41, #5C5E62
```

### Typography
- Font Family: Gotham (Tesla's brand font)
- Weights: Book (400), Medium (500), Bold (700)

### UI Patterns
- Bottom Navigation: 4 tabs (Home, Bookings, Community, Profile)
- Cards: Rounded corners (12px), subtle shadows
- Buttons: Flat design, no borders, red accent
- Input Fields: Outlined, focus state with red border

## 📂 Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart        # Color palette
│   │   ├── app_strings.dart       # Localized strings
│   │   └── app_config.dart        # API endpoints, config
│   ├── models/
│   │   ├── charger_model.dart     # Charger data model
│   │   ├── user_model.dart        # User & vehicle models
│   │   ├── booking_model.dart     # Booking & session models
│   │   ├── review_model.dart      # Review model
│   │   └── community_post_model.dart
│   ├── services/
│   │   ├── api_service.dart       # REST API client (Retrofit)
│   │   ├── auth_service.dart      # Tesla OAuth handler
│   │   ├── location_service.dart  # GPS & geocoding
│   │   └── storage_service.dart   # Local persistence
│   ├── providers/
│   │   ├── auth_provider.dart     # Auth state management
│   │   └── theme_provider.dart    # Dark mode toggle
│   └── theme/
│       └── app_theme.dart         # Light/Dark themes
├── features/
│   ├── onboarding/
│   │   └── screens/
│   │       └── onboarding_screen.dart
│   ├── home/
│   │   ├── screens/
│   │   │   └── home_screen.dart   # Map with chargers
│   │   └── providers/
│   │       └── home_provider.dart
│   ├── profile/
│   │   └── screens/
│   │       └── profile_screen.dart
│   ├── charger/
│   │   ├── screens/
│   │   │   └── charger_detail_screen.dart
│   │   └── providers/
│   │       └── charger_detail_provider.dart
│   ├── listing/
│   │   ├── screens/
│   │   │   └── create_listing_screen.dart
│   │   └── providers/
│   │       └── listing_provider.dart
│   ├── booking/
│   │   ├── screens/
│   │   │   └── booking_screen.dart
│   │   └── providers/
│   │       └── booking_provider.dart
│   ├── bookings/
│   │   ├── screens/
│   │   │   └── bookings_screen.dart
│   │   └── providers/
│   │       └── bookings_provider.dart
│   └── community/
│       ├── screens/
│       │   └── community_screen.dart
│       └── providers/
│           └── community_provider.dart
├── shared/
│   └── widgets/
│       ├── loading_widget.dart    # Loading spinners
│       ├── custom_button.dart     # Reusable buttons
│       ├── charger_card.dart      # Charger list item
│       ├── custom_text_field.dart # Input fields
│       └── error_widget.dart      # Error states
└── main.dart                      # App entry point
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.16 or higher
- Dart SDK 3.2.0 or higher
- Android Studio / VS Code
- iOS: Xcode 15+ (for iOS development)
- Google Maps API Key
- Tesla Developer Account
- Stripe Account

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd LinkCarge-Frontend
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate model code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Configure API Keys**
   
   Create a `.env` file (not included in repo):
   ```env
   GOOGLE_MAPS_API_KEY=your_google_maps_key
   TESLA_CLIENT_ID=your_tesla_client_id
   TESLA_CLIENT_SECRET=your_tesla_secret
   STRIPE_PUBLISHABLE_KEY=your_stripe_key
   API_BASE_URL=https://api.linkcarge.com/v1
   ```

5. **Add Google Maps key to native projects**
   
   **Android**: `android/app/src/main/AndroidManifest.xml`
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_API_KEY"/>
   ```

   **iOS**: `ios/Runner/AppDelegate.swift`
   ```swift
   GMSServices.provideAPIKey("YOUR_API_KEY")
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### iOS
```bash
cd ios
pod install
cd ..
flutter run -d ios
```

#### Android
```bash
flutter run -d android
```

## 🔑 Configuration

### Tesla Fleet API Setup
1. Register at [Tesla Developer Portal](https://developer.tesla.com)
2. Create an application
3. Configure redirect URI: `linkcarge://oauth/callback`
4. Request scopes: `openid`, `offline_access`, `vehicle_device_data`, `vehicle_cmds`, `vehicle_charging_cmds`

### Stripe Integration
1. Get publishable key from [Stripe Dashboard](https://dashboard.stripe.com)
2. Update `lib/core/constants/app_config.dart`
3. Implement webhook handler in backend

## 🏗️ Build & Deploy

### Android (Production)
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS (Production)
```bash
flutter build ipa --release
```

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Integration tests
flutter drive --target=test_driver/app.dart
```

## 📐 Architecture

### Clean Architecture Pattern
- **Presentation Layer**: Screens & Widgets
- **Business Logic**: Providers (Riverpod)
- **Data Layer**: Services & Repositories
- **Models**: Immutable data classes

### State Management Flow
```
User Action → Screen → Provider → Service → API
                ↓
            State Update
                ↓
            UI Rebuild
```

## 🎯 Key Features Implementation

### 1. Map Screen with Markers
```dart
GoogleMap(
  markers: Set<Marker>.of(chargers.map((c) => Marker(
    markerId: MarkerId(c.id),
    position: LatLng(c.latitude, c.longitude),
    onTap: () => navigateToDetail(c.id),
  ))),
)
```

### 2. Tesla OAuth Login
```dart
final result = await authService.loginWithTesla();
if (result.success) {
  // Navigate to home
}
```

### 3. Booking Flow
```dart
1. Select dates (TableCalendar)
2. Calculate price (kWh × hours × price_per_kwh)
3. Create payment intent (Stripe)
4. Confirm booking (API)
5. Track session (real-time updates)
```

## 🔒 Security

- **Secure Storage**: Tokens stored with `flutter_secure_storage`
- **Biometric Auth**: Optional Face ID/Touch ID login
- **HTTPS Only**: All API calls over TLS
- **Input Validation**: All user inputs sanitized
- **OAuth 2.0**: Tesla authentication via AppAuth

## 🌐 API Integration

### Base Endpoint
```
https://api.linkcarge.com/v1
```

### Key Endpoints
- `GET /chargers` - List nearby chargers
- `POST /chargers` - Create listing
- `POST /bookings` - Create booking
- `GET /users/me` - Current user profile
- `POST /payments/create-intent` - Stripe payment

## 🎨 UI/UX Highlights

- **Adaptive Layout**: Responsive design with MediaQuery
- **Dark Mode**: Full dark theme support
- **Loading States**: Shimmer effects, spinners
- **Error Handling**: User-friendly error messages
- **Offline Support**: Cached data with `shared_preferences`
- **Smooth Animations**: Page transitions, hero animations

## 🚦 Status & Roadmap

### ✅ MVP Features (Week 1)
- [x] Onboarding & Authentication
- [x] Map view with chargers
- [x] Charger detail view
- [x] Booking flow
- [x] Profile management
- [x] Host listing creation
- [x] Community feed

### 🔜 Future Enhancements
- [ ] Real-time chat (Stream SDK integration)
- [ ] Push notifications
- [ ] Apple Pay / Google Pay
- [ ] Multi-language support
- [ ] Offline mode
- [ ] Advanced analytics

## 📄 License

This project is proprietary software. All rights reserved.

## 👥 Contributors

- Senior Flutter Developer Team

## 📞 Support

For issues or questions:
- Email: support@linkcarge.com
- Documentation: https://docs.linkcarge.com

---

**Built with ❤️ and ⚡ for the Tesla community**

