# SmartParkingSystem

A Flutter mobile and web application for discovering, booking, and accessing smart parking facilities, evolving from an initial UI prototype into a full-stack parking platform.

---

## Completed Work

### Sprint 0 — Existing Project Audit & Architecture Documentation
- Audited the existing Flutter repository (`pubspec.yaml`, `analysis_options.yaml`, Android/iOS configs, `test/`, and all existing Dart screens, models, and custom painters).
- Separated currently implemented UI prototype behavior from planned full-stack platform components (NestJS backend, PostgreSQL/PostGIS/Prisma, Redis/BullMQ, Socket.IO, Next.js Admin Dashboard, Operator Flutter App, Chapa/Telebirr payments, FCM notifications, and signed QR passes).
- Created the baseline documentation suite under `docs/`:
  - [PROJECT_OVERVIEW.md](docs/PROJECT_OVERVIEW.md)
  - [EXISTING_PROJECT_AUDIT.md](docs/EXISTING_PROJECT_AUDIT.md)
  - [FUNCTIONAL_REQUIREMENTS.md](docs/FUNCTIONAL_REQUIREMENTS.md)
  - [NON_FUNCTIONAL_REQUIREMENTS.md](docs/NON_FUNCTIONAL_REQUIREMENTS.md)
  - [SYSTEM_ARCHITECTURE.md](docs/SYSTEM_ARCHITECTURE.md)
  - [DATABASE_DESIGN.md](docs/DATABASE_DESIGN.md)
  - [API_DESIGN.md](docs/API_DESIGN.md)
  - [USER_ROLES_AND_PERMISSIONS.md](docs/USER_ROLES_AND_PERMISSIONS.md)
  - [DEVELOPMENT_ROADMAP.md](docs/DEVELOPMENT_ROADMAP.md)

### Sprint 1, Task 1 — Flutter Foundation & Architecture
- **Feature-Based Structure:** Reorganized `lib/` into `app/`, `core/`, `features/`, and `shared/` while preserving all existing screens (`MapExploreScreen`, `SearchScreen`, `ParkingDetailScreen`, `WelcomeGateSheet`, `ParkingConfirmedScreen`, `HomeFlowScreen`) and custom painters (`CustomMapView`, `TopDownCarWidget`, `DurationSliderWidget`, `DashedDivider`).
- **Dependencies Added (`pubspec.yaml`):**
  - `flutter_riverpod` (`^2.6.1`) for state management (`ProviderScope`, explore/search/favorites/booking providers)
  - `go_router` (`^15.1.2`) for declarative routing (`StatefulShellRoute.indexedStack` across `/explore`, `/search`, `/detail`, `/pass`, preserving both the desktop bezel preview and mobile bottom navigation)
  - `dio` (`^5.11.1`) for future REST API communication (`DioClient`, `ApiInterceptors`, `ErrorHandler`, `AppException`)
- **Material 3 Design System & Core Utilities:**
  - Centralized theme (`AppTheme.light`, `AppTextStyles` with `Plus Jakarta Sans`), color tokens (`AppColors` preserving `#FA5A2A`), spacing (`AppSpacing`), border radii (`AppRadius`), `--dart-define` environment config (`AppEnv`), currency formatting (`CurrencyFormatter`), and date/time utilities (`DateTimeUtils`).
- **Reusable Core UI Components (`lib/core/widgets/`):**
  - `PrimaryButton`, `SecondaryButton`, `CustomTextField`, `ParkingCard`, `AvailabilityBadge`, `SectionHeader`, `CustomAppBar`, `CustomBottomNavigation`, `LoadingWidget`, `EmptyStateWidget`, `ErrorStateWidget`, and `CustomBottomSheet`.
- **Unified Local Prototype Data & Tests:**
  - Consolidated hardcoded parking lots into `SampleParkingData` (`lib/shared/data/sample_parking_data.dart`) and fixed `ParkingDetailScreen` rate calculation to use `widget.spot.ratePerHour`.
  - Updated `test/widget_test.dart` with `ProviderScope` and search empty-state coverage.
  - Verified with `flutter analyze` (`No issues found!`) and `flutter test` (`2/2` tests passed).

> **Note:** Backend APIs, live maps, real-time sockets, authentication, and payment processing are not yet implemented; current parking and booking data remains local prototype data (`SampleParkingData`).

---

## Project Structure (`lib/`)

```text
lib/
├── app/            # SmartParkingApp & HomeFlowScreen navigation shell
├── core/           # Config, constants, errors, Dio client, GoRouter, theme, utils, reusable widgets
├── features/       # Feature modules (explore, search, parking_details, booking, qr_pass, favorites, + placeholders)
├── shared/         # Shared models, local prototype dataset, and custom painters
└── main.dart       # Application entry point with ProviderScope
```

---

## Getting Started

```powershell
flutter pub get
flutter run
```

Run static analysis and tests:

```powershell
flutter analyze
flutter test
```

Optional build/runtime overrides via `--dart-define`:

```powershell
flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1 --dart-define=CURRENCY_SYMBOL=ETB --dart-define=ENABLE_PREVIEW_FRAME=false
```
