# 🚀 LinkCarge - Quick Start

## ⚡ In 5 Minuten zur laufenden App!

### Schritt 1: Google Maps API Key (2 Min)

1. Gehe zu https://console.cloud.google.com
2. Projekt erstellen → "LinkCarge"
3. APIs aktivieren: "Maps SDK for iOS"
4. Credentials → API Key erstellen
5. Key kopieren

### Schritt 2: Key eintragen (1 Min)

**iOS:** `ios/Runner/AppDelegate.swift`
```swift
GMSServices.provideAPIKey("DEIN_KEY_HIER")
```

**Android:** `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="DEIN_KEY_HIER"/>
```

### Schritt 3: App starten (2 Min)

```bash
cd /Users/mika/Desktop/LinkCarge-Frontend

# Simulator öffnen
open -a Simulator

# App bauen & starten
flutter run
```

---

## 🎯 Das war's!

Die App läuft jetzt auf dem Simulator. 

### Nächste Schritte:

1. **Code-Generation ausführen:**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```
   
2. **Backend-Mock aktivieren:** Siehe `SETUP_GUIDE.md`

3. **Weitere API Keys:** Tesla OAuth, Stripe (später)

---

## 📱 Wichtige Commands

```bash
# App starten
flutter run

# Hot Reload (während App läuft)
# Drücke 'r' im Terminal

# Clean Build
flutter clean && flutter pub get && flutter run

# Geräte anzeigen
flutter devices

# Logs anzeigen
flutter logs
```

---

**Probleme?** Siehe `IOS_BUILD_GUIDE.md` für detaillierte Troubleshooting-Tipps!

