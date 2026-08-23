# Location & Travel Tracker

A Flutter mobile app that automatically logs where you are each day, so you can see how much time you've spent in each country over any date range. Built for people who live across borders and need an accurate day-count — for tax residency, immigration/PR requirements, or just personal travel history.

## Features

- **Automatic GPS logging** — background location tracking, reverse-geocoded to city & country.
- **Manual entry fallback** — fill in gaps (date range + location) when GPS was off.
- **Local-first storage** — all data persisted on-device via SQLite, with optional cloud backup.
- **Travel summary dashboard** — map of visited locations, country-by-country hours/days breakdown, and free-text notes per entry, filterable by date range (defaults to the current year).

## Tech Stack

| Layer | Package |
|---|---|
| Framework | [Flutter](https://flutter.dev) |
| Background location | [`flutter_background_geolocation`](https://pub.dev/packages/flutter_background_geolocation) |
| Permissions | [`permission_handler`](https://pub.dev/packages/permission_handler) |
| Local database | [`sqflite`](https://pub.dev/packages/sqflite) / [`drift`](https://pub.dev/packages/drift) |
| Reverse geocoding | [`geocoding`](https://pub.dev/packages/geocoding) |
| Maps | [`google_maps_flutter`](https://pub.dev/packages/google_maps_flutter) |
| State management | Riverpod |

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- Xcode (for iOS builds) / Android Studio (for Android builds)
- A Google Maps API key (for `google_maps_flutter`)

### Setup
```bash
git clone https://github.com/<your-username>/<repo-name>.git
cd <repo-name>
flutter pub get
```

Add your Google Maps API key:
- **iOS**: `ios/Runner/AppDelegate.swift`
- **Android**: `android/app/src/main/AndroidManifest.xml`

Run the app:
```bash
flutter run
```

## Project Structure
```
lib/
├── main.dart
├── models/
│   └── location_entry.dart
├── services/
│   ├── location_service.dart      # background GPS + geolocation logic
│   ├── geocoding_service.dart     # lat/long → city, country
│   └── database_service.dart      # sqflite/drift local storage
├── screens/
│   ├── timeline_screen.dart
│   ├── add_manual_entry_screen.dart
│   ├── summary_dashboard_screen.dart
│   └── settings_screen.dart
└── widgets/
    └── ...
```

## Data Model

**LocationEntry**
| Field | Type | Notes |
|---|---|---|
| `id` | String | UUID |
| `startTimestamp` | DateTime | |
| `endTimestamp` | DateTime? | for manual multi-day entries |
| `latitude` / `longitude` | double? | nullable for manual entries without a pin |
| `city` | String | |
| `country` | String | |
| `source` | enum | `gps` \| `manual` |
| `notes` | String? | free text |

## Roadmap
- [ ] Export summary as PDF/CSV
- [ ] Alert when approaching a day-count threshold in a country (e.g. 182 days)
- [ ] Multiple profiles (work travel vs. personal)
- [ ] Cloud sync via Firebase

## License

Personal project — license TBD (MIT recommended if you open-source it).
