# GeoRemind – Location-Based Reminder App

> **Academic Final Year Project** · Flutter · Clean Architecture · BLoC

---

## 📱 Overview

GeoRemind is a production-ready cross-platform (iOS & Android) location-based reminder application built with Flutter. It monitors the device's GPS position in the background and fires local push notifications whenever the user enters a saved geofence zone.

---

## 🚀 Features

| Category | Feature |
|---|---|
| **Core** | Add / Edit / Delete reminders with title, description, location, radius, and repeat type |
| **Geofencing** | Background monitoring – triggers notification on zone entry |
| **Map** | Google Maps picker with draggable marker + live radius circle |
| **Map Overview** | All reminders as colour-coded pins; tap for quick preview |
| **Notifications** | BigText-style local notifications with Dismiss action |
| **UX** | Animated splash, 3-slide onboarding, swipe-to-delete with undo |
| **Filters** | All / Active / Triggered filter chips |
| **Theme** | Light + Dark mode (Material 3), persisted in SharedPreferences |
| **Settings** | Default radius slider, notification sound toggle |
| **Stats** | Total / Active / Triggered counts card on home screen |
| **Permissions** | Full rationale screen with foreground + background location request |

---

## 🏗 Architecture

```
lib/
├── core/           ← colours, strings, router, utils, shared widgets
├── data/           ← Hive models, datasource, repository implementation
├── domain/         ← entities, abstract repo, 5 use cases
├── presentation/   ← BLoC (Reminder, Map, Theme), all screens & widgets
└── services/       ← GeofenceService, NotificationService, LocationService
```

**Pattern:** Clean Architecture + BLoC  
**DI:** GetIt service locator  
**DB:** Hive (local NoSQL, Dart-native)  
**Navigation:** GoRouter with named routes + custom transitions

---

## ⚙️ Setup

### 1. Prerequisites

- Flutter `>=3.4.0` (Dart `>=3.4.0`)
- Android Studio / Xcode
- A Google Cloud project with **Maps SDK** and **Places API** enabled

### 2. Clone & Install

```bash
git clone <repo-url>
cd loc_app
flutter pub get
```

### 3. Add your Google Maps API Key

**Android** – `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

**iOS** – `ios/Runner/AppDelegate.swift`:
```swift
import GoogleMaps
// Inside application(_:didFinishLaunchingWithOptions:)
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

Also replace `YOUR_GOOGLE_MAPS_API_KEY` in `map_picker_screen.dart` for the Places search bar.

### 4. Run the app

```bash
flutter run
```

### 5. Build for release

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

---

## 🗄 Hive Code Generation

The generated adapter (`reminder_model.g.dart`) is pre-included. If you modify `reminder_model.dart` annotations, regenerate with:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_bloc ^8.1.6` | State management (BLoC + Cubit) |
| `go_router ^14.x` | Declarative navigation |
| `google_maps_flutter ^2.9` | Interactive maps |
| `geolocator ^13.x` | Device GPS |
| `geofence_service ^6.0` | Background geofencing |
| `hive_flutter ^1.1` | Local NoSQL database |
| `flutter_local_notifications ^17` | Push notifications |
| `google_fonts ^6.x` | Poppins typography |
| `animate_do ^3.x` | FadeIn/SlideIn animations |
| `get_it ^8.x` | Dependency injection |
| `permission_handler ^11.x` | Runtime permissions |

---

## 📸 Screenshots

| Splash | Onboarding | Reminder List |
|---|---|---|
| _(add screenshot)_ | _(add screenshot)_ | _(add screenshot)_ |

| Map Overview | Add Reminder | Settings |
|---|---|---|
| _(add screenshot)_ | _(add screenshot)_ | _(add screenshot)_ |

---

## 🔒 Permissions

### Android
- `ACCESS_FINE_LOCATION` + `ACCESS_COARSE_LOCATION`
- `ACCESS_BACKGROUND_LOCATION` (Android 10+)
- `FOREGROUND_SERVICE` + `FOREGROUND_SERVICE_LOCATION`
- `POST_NOTIFICATIONS` (Android 13+)
- `RECEIVE_BOOT_COMPLETED`, `VIBRATE`

### iOS
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription`
- `UIBackgroundModes` → `location`, `fetch`

---

## 👨‍💻 Author

Built as a final-year academic project demonstrating:
- Clean Architecture separation of concerns
- BLoC reactive state management
- Background geofencing with local notifications
- Material 3 design system
- Dependency injection with GetIt
