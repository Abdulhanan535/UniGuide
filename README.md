# UniGuide Pakistan

A Flutter (Dart) app that helps Pakistani students plan university admissions in Islamabad: explore universities and programmes, understand entry tests, calculate merit with configurable formulas, and compare their marks against previous closing merit.

**[Download the Android APK](https://github.com/muhammadhassan0153-cmd/UniGuide/releases/latest)** · Android 7.0+ · also builds for web (`flutter build web`)

> **Important:** All admission figures, formulas, closing merit values, fees and deadlines in this app are **illustrative demo records**, clearly labelled as such in the UI. Nothing here is official admission data, and nothing guarantees admission. Every university, programme and test page links to the relevant official portal.

## Features

- **Dashboard** — search, quick actions, featured universities, popular programmes, deadline feed and admission stats.
- **University explorer** — filter by city, sector/type, discipline and saved items; profile pages with overview, programmes, eligibility, entry tests, merit criteria, previous merit, fees and updates.
- **Programme explorer** — eligibility rules, accepted entry tests, weighted merit formula breakdown and historical closing merit.
- **Merit calculator** — configurable per-programme weights, live aggregate gauge, component-by-component breakdown, eligibility checks, save estimates to your profile, and A/O-Level (IBCC equivalence) guidance.
- **Find universities by my marks** — evaluates every programme and groups results into within range / competitive / eligible / not eligible.
- **Compare universities** — side-by-side comparison across three institutions.
- **Previous merit lists** — filter by university and session, round-by-round values.
- **Entry test guide** — per-test structure, scoring, accepted programmes and official links.
- **MCQ practice tests** — a short original practice quiz for every university with instant answer feedback, explanations, a full review screen and locally saved best scores.
- **Admission updates** — deadline countdowns and source links.
- **Student profile** — editable academic record, favourites, saved calculations, JSON export and local data reset.
- **Light & dark Material 3 themes**, responsive layouts for desktop and mobile, navy / royal-blue / teal branding, bundled Inter and Plus Jakarta Sans fonts.

## Tech stack

| Layer | Choice |
| --- | --- |
| UI | Flutter + Dart, Material 3 |
| Routing | `go_router` |
| State | `ChangeNotifier` + `InheritedNotifier` (no extra state library) |
| Persistence | `shared_preferences` (local device storage) |
| Links | `url_launcher` |

## Project structure

```
lib/
  main.dart                  bootstrap, router, splash
  app_shell.dart             responsive navigation shell
  data/
    models.dart              domain models
    seed_*.dart              illustrative seed dataset
    catalog.dart             lookup helpers
    engine.dart              merit formulas, validation, categorisation
  state/app_state.dart       profile, favourites, saved estimates, theme
  theme/app_theme.dart       design tokens, light/dark themes
  widgets/common.dart        shared cards, pills, fields
  screens/                   one file per screen
test/                        unit + widget tests
web/                         web shell, manifest, boot splash
android/                     Android host project
```

## Running locally

Requires the Flutter SDK (stable, 3.35+).

```bash
flutter pub get
flutter run -d chrome        # web
flutter run -d android       # device or emulator
```

### Tests

```bash
flutter analyze
flutter test
```

The test suite covers the merit engine, data catalogue and MCQ datasets (every university has a validated question set), plus render smoke tests for every screen at desktop (1400×1000) and mobile (390×844) sizes.

### Builds

```bash
flutter build web --release
flutter build apk --release
```

The release APK is signed with a project-local keystore (`android/key.properties`, not committed).

## Data model & Firebase readiness

Models, seed data and the merit engine are data-driven and separated from the UI, so swapping the illustrative JSON-style seeds for Firestore collections is a contained change. The profile layer is intentionally interface-shaped (load/save/export/reset) so it can be backed by Firebase Auth + Firestore without touching screens.

## Disclaimer

UniGuide Pakistan is an independent, unofficial planning aid. Admission criteria, deadlines and merit lists change every year — always confirm on the official university or testing-service website. The app never claims guaranteed admission and labels every demo value.
