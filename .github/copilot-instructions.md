## Purpose
Provide quick, actionable guidance for AI coding agents working in this Flutter app so they can be productive immediately.

## Big picture
- This is a multi-platform Flutter app (mobile + desktop). Entry point: `lib/main.dart` which wires up Providers and routes.
- State & DI: app uses Provider/ChangeNotifier for state (see `lib/main.dart` MultiProvider). Key services are `lib/core/services/EventService.dart` and `lib/core/services/UserService.dart`.
- Routing: central route table and generator live in `lib/core/routing/app_router.dart` (use `AppRoutes.*` constants and `AppRouter.onGenerateRoute`).
- Models: immutable, Equatable-style models with `copyWith` (e.g., `lib/core/models/app_user.dart`, `lib/core/models/event.dart`).

## What you must know (concrete patterns)
- State pattern: ChangeNotifier services are singletons via Provider in `main.dart`. Update state by calling service methods and rely on `notifyListeners()` for UI updates.
  - Example: `context.read<EventService>().toggleFavorite(eventId)` toggles isFavorite.
- Immutable models: use `copyWith` and `Equatable`. When updating, create a new instance then call the service's update method (see `EventService.updateEvent`).
- Navigation: always use named routes via `Navigator.pushNamed(context, AppRoutes.eventDetails, arguments: event)`; `AppRouter` expects typed `settings.arguments` for some routes (Event or null).
- The app seeds local demo data in `EventService._seed()` — many features operate on in-memory data, not remote by default.

## External integrations & gotchas
- pubspec includes Firebase packages (firebase_core, firebase_auth, cloud_firestore) and google_sign_in, but there is currently no `Firebase.initializeApp()` call in `lib/main.dart`. If you enable Firebase, add initialization in `main()` and include platform config files (`google-services.json` / `GoogleService-Info.plist`).
- Google Maps is used for event locations (`google_maps_flutter`) — see `EventService` for LatLng usage and `lib/core/constants/app_assets.dart` for image assets.
- Desktop artifacts: Windows plugin symlinks are present under `windows/flutter/ephemeral` in generated code; building desktop requires the platform toolchains (Visual Studio on Windows).

## Developer workflows (quick commands)
- Install deps: `flutter pub get`
- Run on Windows (PowerShell): `flutter run -d windows`
- Run on Android/iOS/emulator: use `flutter devices` then `flutter run -d <deviceId>`
- Tests: `flutter test`
- Lints: project uses `flutter_lints`; run `dart analyze` / `flutter analyze`.

## File locations to reference when making changes
- App bootstrap & providers: `lib/main.dart`
- Routing: `lib/core/routing/app_router.dart`
- Services (state): `lib/core/services/*.dart` (EventService, UserService)
- Models: `lib/core/models/*.dart` (AppUser, Event, ...)
- Theme/notifiers: `lib/core/theme/*` and `lib/core/localization/*`
- Assets: `assets/images/`

## Useful examples to copy/paste
- Toggle favorite: `context.read<EventService>().toggleFavorite(id);`
- Update user name: `context.read<UserService>().updateName('New Name');`
- Navigate to event details: `Navigator.pushNamed(context, AppRoutes.eventDetails, arguments: event);`

## Agent constraints and safety
- Do not remove or rewire the provider registrations in `main.dart` without updating all call sites. Many widgets expect the services to be available via Provider.
- Avoid enabling Firebase in PRs without adding platform config files and an integration test proving initialization — this repository currently operates with local seeded data.

## If you need to add features
- Follow existing patterns: ChangeNotifier services + copyWith models + named routes.
- Add unit/widget tests under `test/` when changing public behavior (small happy-path + one edge case).

---
If anything above is unclear or you'd like more detail about a specific area (routing edge cases, Firebase integration steps, or how themes/localization are wired), tell me which part to expand and I will update this file accordingly.
