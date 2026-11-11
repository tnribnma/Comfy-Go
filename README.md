# ComfyGo

A calm, comfortable travel planner built with Flutter. Browse destinations,
build trips, and keep a day-by-day itinerary in one place.

## Status

**Phase 1 — Project setup & UI foundation: complete**

- Flutter project with `provider`, `shared_preferences`, `intl` and `crypto`.
- Brand design system: colors, typography, spacing/radius scale, light + dark
  Material 3 themes (`lib/core/theme`).
- Named route table with typed arguments (`lib/core/routes/app_routes.dart`).
- Reusable widgets: buttons, labelled text fields, logo, surfaces, pills,
  section headers, empty states, search bar, destination/trip cards, auth
  scaffold with inline error banner.
- Screens: Splash, Login, Registration, Home shell (Explore / Trips / Profile /
  Settings), Profile, Edit Profile, Settings.

**Phase 2 — core features: complete (local data; backend not yet connected)**

- Local authentication and account management (salted SHA-256 password hashes,
  persisted session, profile editing).
- Destination search, category filtering, browsing and details.
- Trip creation, editing and deletion with inline validation.
- Itinerary activity management (add / edit / remove) scoped to trip dates.
- Data models for user, destination, trip and activity.
- Provider state management for auth, trips, destinations and settings.
- All data persisted on-device via `SharedPreferences`.
- Saved (favorite) destinations per traveler.
- Per-trip expense tracking with totals.

Not yet built: connecting to a remote backend/API.

## Project structure

```
lib/
  core/        theme, routes, validators, formatters, feedback + session utils
  data/        models + services (auth, destination catalog, trip storage)
  state/       ChangeNotifier providers
  widgets/     reusable UI components
  screens/     auth, explore, trips, profile, settings
```

## Run

```bash
flutter pub get
flutter run
```

Local accounts are created on first sign-up. Trips are stored per account on
the device; deleting the app data clears them.

## Checks

```bash
flutter analyze
flutter test
```
