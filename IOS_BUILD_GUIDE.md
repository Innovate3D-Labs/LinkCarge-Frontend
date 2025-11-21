# 📱 iOS Build Guide - LinkCarge

## ✅ Setup abgeschlossen!

Die iOS-Konfiguration ist jetzt fertig. Hier ist, wie du die App baust:

---

## 🚀 Schnellstart (3 Schritte)

### 1. Google Maps API Key eintragen

Öffne `/ios/Runner/AppDelegate.swift` und ersetze:

```swift
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY_HERE")
```

mit deinem echten API Key:

```swift
GMSServices.provideAPIKey("AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXX")
```

**API Key bekommen:**
1. Gehe zu [Google Cloud Console](https://console.cloud.google.com)
2. Projekt erstellen
3. APIs & Services → Library
4. Suche "Maps SDK for iOS" → Aktivieren
5. Credentials → Create Credentials → API Key
6. Key kopieren und oben einfügen

---

### 2. Bundle Identifier anpassen (optional)

Falls du das später auf dein echtes Apple Developer Account hochladen willst:

1. Öffne `/ios/Runner.xcodeproj/project.pbxproj`
2. Suche nach `PRODUCT_BUNDLE_IDENTIFIER`
3. Ändere `com.linkcarge.app` zu deiner eigenen ID (z.B. `com.deinname.linkcarge`)

**Oder in Xcode:**
1. Öffne `ios/Runner.xcworkspace` in Xcode
2. Runner → Signing & Capabilities
3. Ändere Bundle Identifier

---

### 3. App auf iOS bauen

#### Option A: iOS Simulator (am schnellsten)

```bash
cd /Users/mika/Desktop/LinkCarge-Frontend

# Simulator starten
open -a Simulator

# App bauen & starten
flutter run
```

#### Option B: Echtes iPhone

```bash
# iPhone per USB anschließen

# Verfügbare Geräte anzeigen
flutter devices

# Auf spezifischem Gerät ausführen
flutter run -d <device-id>
```

---

## 📝 Was Flutter automatisch erstellt hat:

✅ `/ios/Runner.xcodeproj` - Xcode Projekt
✅ `/ios/Runner.xcworkspace` - Workspace (mit CocoaPods)
✅ `/ios/Podfile` - iOS Dependencies
✅ `/ios/Runner/Info.plist` - App Konfiguration & Permissions
✅ `/ios/Runner/AppDelegate.swift` - App Entry Point
✅ Alle Icons & Assets

---

## 🔧 Troubleshooting

### Problem: "Developer identity not found"

**Lösung:**
1. Öffne `ios/Runner.xcworkspace` in Xcode
2. Runner → Signing & Capabilities
3. Wähle dein Team (oder "Add Account" für dein Apple ID)
4. "Automatically manage signing" aktivieren

### Problem: "Google Maps doesn't show"

**Check:**
1. API Key in `AppDelegate.swift` eingetragen? ✅
2. Maps SDK for iOS in Google Cloud aktiviert? ✅
3. API Key restrictions nicht zu streng? (Test ohne Restrictions)

### Problem: "Pod install failed"

```bash
cd ios
pod repo update
pod install --repo-update
cd ..
flutter clean
flutter pub get
```

### Problem: "Build failed in Xcode"

```bash
flutter clean
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
flutter run
```

---

## 🎯 Nächste Schritte

### Für Entwicklung:
```bash
# Hot Reload während Entwicklung
flutter run

# Mit Logging
flutter run -v
```

### Für TestFlight (Beta-Testing):
```bash
# Release Build erstellen
flutter build ios --release

# In Xcode öffnen
open ios/Runner.xcworkspace

# Product → Archive → Upload to App Store Connect
```

### Für App Store:
1. App Store Connect Account erstellen
2. App registrieren
3. Screenshots vorbereiten
4. Archive hochladen via Xcode
5. Submit for Review

---

## 📱 iOS Anforderungen

**Minimale iOS Version:** iOS 14.0+

**Unterstützte Geräte:**
- iPhone (iOS 14+)
- iPad (iOS 14+)
- iPod Touch wird nicht unterstützt

**Benötigte Permissions (schon in Info.plist):**
- ✅ Location (für Karten-Funktion)
- ✅ Camera (für Charger-Fotos)
- ✅ Photo Library (für Foto-Upload)
- ✅ Face ID (für Biometric Login)

---

## 🔑 Wichtige Dateien

```
ios/
├── Runner.xcworkspace/          # Öffne DIESE Datei in Xcode
├── Runner.xcodeproj/            # Projekt-Dateien
├── Podfile                      # Dependencies (iOS 14.0+)
├── Runner/
│   ├── AppDelegate.swift        # Google Maps API Key hier!
│   ├── Info.plist               # Permissions & Config
│   └── Assets.xcassets/         # App Icons
└── Pods/                        # Installierte Dependencies
```

---

## ⚙️ Google Maps Setup (Detailliert)

### 1. API Key erstellen
```
https://console.cloud.google.com
→ Project erstellen: "LinkCarge"
→ APIs & Services
→ Enable "Maps SDK for iOS"
→ Credentials → Create API Key
```

### 2. API Key einschränken (optional, für Produktion)
```
API Restrictions:
  ✅ Maps SDK for iOS
  ✅ Geocoding API
  ✅ Geolocation API

Application Restrictions:
  iOS apps
  Bundle ID: com.linkcarge.app
```

### 3. In Code eintragen
`ios/Runner/AppDelegate.swift`:
```swift
GMSServices.provideAPIKey("AIzaSy...")
```

---

## 🚀 Quick Commands

```bash
# App starten
flutter run

# Release Build
flutter build ios --release

# Abhängigkeiten neu installieren
cd ios && pod install && cd ..

# Clean Build
flutter clean && flutter pub get

# iOS Simulator öffnen
open -a Simulator

# Verfügbare Geräte anzeigen
flutter devices

# Auf spezifischem Gerät
flutter run -d <device-id>
```

---

## 💡 Tipps

1. **Simulator Performance:** M1/M2 Macs sind am schnellsten
2. **Hot Reload:** Drücke `r` im Terminal während die App läuft
3. **Hot Restart:** Drücke `R` für kompletten Neustart
4. **Logs anzeigen:** `flutter logs`
5. **Devices wechseln:** `flutter run -d <new-device>`

---

## 🎉 Fertig!

Du kannst jetzt die App bauen mit:

```bash
flutter run
```

Das war's! Die App startet automatisch auf dem Simulator oder deinem iPhone.

---

**Bei Problemen:** Siehe Troubleshooting oben oder öffne ein Issue im Repository.

