# Evently

Discover, plan, and track social gatherings with a polished Flutter experience. Evently pairs a delightful UI with Firebase’s real-time backbone so organisers and attendees can stay in sync wherever they are.

---

## Table of Contents
1. [At a Glance](#at-a-glance)
2. [Screens & Flows](#screens--flows)
3. [Architecture](#architecture)
4. [Stack & Services](#stack--services)
5. [Getting Started](#getting-started)
6. [Environment Configuration](#environment-configuration)
7. [Development Scripts](#development-scripts)
8. [Quality Gates](#quality-gates)
9. [Contributing](#contributing)
10. [License](#license)

---

## At a Glance
- 🎯 **Purpose-built for social events** – manage everything from discovery to follow-up.
- 🗺️ **Live map view** – Google Maps integration with category filters and current-location centering.
- 🔔 **Smart notifications** – Firebase Cloud Messaging keeps attendees updated.
- 💾 **Cloud-first storage** – images, preferences, and metadata synced via Firebase services.
- 🌓 **Personalised UI** – language and theme toggles with persisted preferences.

---

## Screens & Flows
| Module | Highlights |
| ------ | ---------- |
| **Onboarding** | Localised walkthrough with theme & language presets. |
| **Authentication** | Email/password & Google Sign-In backed by Firebase Auth. |
| **Home Feed** | Category filters, favourites, quick actions. |
| **Map** | Marker clustering, selected-event carousel, quick edit/delete actions. |
| **Event Creation / Edit** | Image picker, map-based location selection, auto geocoding. |
| **Profile** | Avatar upload, notification preferences, language/theme switches, sign-out. |

---

## Architecture
```
lib/
├─ core/
│  ├─ constants/       // design tokens (colours, typography, assets)
│  ├─ localization/    // AppLocalizations + delegates
│  ├─ routing/         // AppRouter + route names
│  ├─ services/        // Firebase-facing logic (auth, events, users, notifications)
│  ├─ theme/           // light/dark theme controllers
│  └─ widgets/         // reusable UI pieces (inputs, cards, imagery, etc.)
├─ features/
│  ├─ authentication/  // login, register, reset password flows
│  ├─ events/          // creation, detail, edit screens
│  ├─ home/            // dashboard, map, favourites, profile tabs
│  ├─ onboarding/
│  └─ splash/
assets/
└─ functions/          // optional Firebase Cloud Functions (notifications, maintenance)
```

State is orchestrated with **Provider** + **ChangeNotifier** layers. Domain models (`Event`, `AppUser`, etc.) live in `core/models/`.

---

## Stack & Services
| Layer | Tooling |
| ----- | ------- |
| UI / Client | Flutter 3.35, Dart 3.9, Provider, Google Maps Flutter, Geolocator + Geocoding |
| Backend | Firebase Auth, Cloud Firestore, Cloud Functions, Cloud Storage |
| Messaging | Firebase Cloud Messaging, Flutter Local Notifications |
| Tooling | FlutterFire CLI, Firebase CLI, Shared Preferences, intl |

---

## Getting Started
1. **Clone & install**
   ```bash
   git clone https://github.com/<your-org>/evently.git
   cd evently
   flutter pub get
   ```
2. **Configure Firebase** (next section).
3. **Run locally**
   ```bash
   flutter run   # selects a connected device/emulator
   ```

---

## Environment Configuration
### Firebase
| File | Location |
|------|----------|
| `google-services.json` | `android/app/` |
| `GoogleService-Info.plist` | `ios/Runner/` |
| `firebase_options.dart` | `lib/` (generated via `flutterfire configure`) |

Enable in Firebase Console:
- Authentication (Email/Password + Google provider)
- Cloud Firestore & Storage
- Cloud Messaging (server key required for scheduled pushes)
- Cloud Functions (deploy optional functions in `/functions`)

### Google Maps API Key
| Platform | File | Notes |
|----------|------|-------|
| Android | `android/app/src/main/AndroidManifest.xml` | `<meta-data android:name="com.google.android.geo.API_KEY" ...>` |
| iOS | `ios/Runner/AppDelegate.swift` | `GMSServices.provideAPIKey()` |
| Web | `web/index.html` | `<script src="https://maps.googleapis.com/maps/api/js?key=..."></script>` |

### Location Services
Grant location permissions on Android/iOS for current-location marker and geocoding to function.

---

## Development Scripts
```bash
# Format
dart format lib test

# Static analysis
flutter analyze

# Tests
flutter test

# Generate Firebase options (after firebase login)
flutterfire configure
```

---

## Quality Gates
- ✅ `flutter analyze` must pass.
- ✅ All tests in `test/` must pass.
- ✅ UI additions require screenshots in PR description.
- ✅ Keep `lib/firebase_options.dart` in sync with Firebase console when project IDs change.

---

## Contributing
1. Fork or branch from `main`.
2. Implement changes following existing architecture patterns.
3. Run formatters, analyzers, and tests.
4. Open a pull request detailing:
   - Summary of changes
   - Screenshots (for UI updates)
   - Any migration steps (e.g., new Firebase rules)

---

## License
Evently is provided for educational and internal demonstration purposes. Adapt the codebase and Firebase configuration to suit your deployment requirements.
