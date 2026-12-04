# Existing Project Audit (Sprint 0)

> **Audited Root:** `c:\Smart Parking System`  
> **Git State:** Branch `apha`, commit `2ed4130` (`feat: initial commit for Smart Parking System Flutter application`)  
> **Audit Method:** Full static inspection of `pubspec.yaml`, `analysis_options.yaml`, platform manifests, `test/`, and all 14 Dart files under `lib/`.

---

## 1. Flutter Project Identification & Configuration

| Attribute | Observed Value |
|---|---|
| **Project Root** | `c:\Smart Parking System` |
| **Package Name** | `smart_parking_system` (`pubspec.yaml`) |
| **Version** | `1.0.0+1` |
| **Dart SDK Constraint** | `^3.5.3` |
| **Platforms Present** | `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/` |
| **Android Namespace / App ID** | `com.smartparking.smart_parking_system` (`android/app/build.gradle`) |
| **iOS Display Name** | `Smart Parking System` (`ios/Runner/Info.plist`) |
| **Linting Config** | `package:flutter_lints/flutter.yaml` (`analysis_options.yaml`) |
| **Assets / Fonts Declared** | None in `pubspec.yaml` (`uses-material-design: true` only; fonts loaded dynamically via `google_fonts`) |

> **Verification Note:** `flutter analyze` and `flutter test` could not be executed inside the restricted terminal environment (`Access is denied` accessing the system Flutter binary outside the workspace). Static review of all source files was completed directly.

---

## 2. Installed Dependencies (`pubspec.yaml`)

### Runtime Dependencies
| Package | Version | Actual Usage in Codebase |
|---|---|---|
| `flutter` | SDK | Core UI framework |
| `cupertino_icons` | `^1.0.8` | Declared; not directly referenced in `lib/` (Material Icons used) |
| `qr_flutter` | `^4.1.0` | Used in `ParkingConfirmedScreen` (`QrImageView`) |
| `intl` | `^0.20.2` | Used in `ParkingConfirmedScreen` (`DateFormat('EEE, d MMM yyyy')`) |
| `google_fonts` | `^6.3.0` | Used in `main.dart` (`PlusJakartaSansTextTheme`) and `test/widget_test.dart` |

### Dev Dependencies
| Package | Version | Actual Usage |
|---|---|---|
| `flutter_test` | SDK | Used in `test/widget_test.dart` (1 smoke test) |
| `flutter_lints` | `^4.0.0` | Referenced in `analysis_options.yaml` |

### Missing Dependencies for Planned System
No dependencies exist yet for:
- State management / DI (`flutter_riverpod` or `flutter_bloc`)
- Declarative routing (`go_router`)
- Networking (`dio`) & real-time WebSockets (`socket_io_client`)
- Real maps & geolocation (`google_maps_flutter` or `mapbox_maps_flutter`, `geolocator`, `permission_handler`)
- Secure token & local storage (`flutter_secure_storage`, `shared_preferences`)
- Push notifications (`firebase_core`, `firebase_messaging`)
- QR scanning (for Operator app: `mobile_scanner`)

---

## 3. Complete Inventory of Existing Files (`lib/` & `test/`)

### 3.1 Entry & Theme
- **`lib/main.dart` (43 lines):** Configures transparent status bar, Material 3 `ThemeData`, `GoogleFonts.plusJakartaSansTextTheme`, `AppColors.primaryOrange` color scheme seed, and sets `home: const HomeFlowScreen()`.
- **`lib/constants/app_colors.dart` (26 lines):** Defines `AppColors` constants (`primaryOrange` `#FA5A2A`, `primaryOrangeLight`, `primaryOrangeDark`, `background`, `cardBg`, `darkText`, `secondaryText`, `lightGrey`, `borderGrey`, `purpleSlider`, `purpleSliderThumb`, `mapBg`, `mapRoad`, `mapRoadBorder`, `greenActive`).

### 3.2 Models (`lib/models/`)
- **`parking_spot.dart` (47 lines):** `ParkingSpot` with `id`, `name`, `address`, `walkTime`, `availableSpots`, `ratePerHour`, `latitudeOffset`, `longitudeOffset`, `isFavorite`, and `copyWith`.
- **`car_type.dart` (48 lines):** `CarType` with `id`, `name`, `sizeSubtitle`, `priceMultiplier`, `icon`, and static `defaultCarTypes` (`Hatchback` `0.8x`, `Sedan` `1.0x`, `SUV / MUV` `1.3x`, `Luxury / EV` `1.6x`).
- **`booking_model.dart` (46 lines):** `BookingModel` with `bookingId`, `parkingName`, `parkingAddress`, `date`, `arrivalTime`, `durationHours`, `carType`, `vehicleNumber`, `slotNumber`, `totalCost`, plus computed `departureTime` and `formattedTimeRange`.

### 3.3 Screens (`lib/screens/`)
1. **`home_flow_screen.dart` (270 lines):**
   - Uses `enum ActiveScreen { map, search, detail, confirmed }` and `setState` switching.
   - Desktop/Web (`width > 600`): Wraps active screen inside a `390x780` iPhone bezel frame with a Dynamic Island mockup and top switcher pills (`1. Map Explore`, `2. Search`, `3. Parking Detail`, `4. QR Pass`).
   - Mobile (`width <= 600`): Renders `Scaffold` with a 4-item `BottomNavigationBar` (`Explore`, `Search`, `Detail`, `Pass`).
   - Holds hardcoded default `_selectedSpot` and `_currentBooking`.
2. **`map_explore_screen.dart` (358 lines):**
   - `Stack` containing `CustomMapView`, top `'BOOKING FOR'` floating card (`Today 10:00 PM - 12:00 PM`, `'2 hours'` badge, filter icon), and a bottom `PageView.builder` carousel (`viewportFraction: 0.88`) of 3 hardcoded lots (`DLF cyber parking`, `Cyber Hub Parking`, `Mall of India Parking`).
   - Supports local favorite heart toggle (`_favorites`), SnackBar on locate tap, and `'Book Now'` callback to `HomeFlowScreen`.
3. **`search_screen.dart` (235 lines):**
   - Search bar with back button, `TextField` pre-filled with `'Mall of India'`, clear button, and `ListView.separated` showing filtered `ParkingSpot` tiles with `₹<rate>/hr` pills.
4. **`parking_detail_screen.dart` (606 lines):**
   - Calendar header with month prev/next arrows and 7-column day grid (starting on Monday).
   - 2×2 `CarType` grid with animated selection border/background and computed hourly rate.
   - `DurationSliderWidget` (0–12 hrs).
   - `ARRIVING` card (opens `showTimePicker`) and `LEAVING` card (auto-computed).
   - Total cost breakdown row and `Confirm` button creating a `BookingModel` and invoking `WelcomeGateSheet`.
5. **`welcome_gate_sheet.dart` (108 lines):**
   - Modal bottom sheet showing drag handle, `TopDownCarWidget`, `'Welcome to <parkingName>'`, instructional copy, and `'Show QR code'` button.
6. **`parking_confirmed_screen.dart` (436 lines):**
   - AppBar with back button, `'Parking confirmed'`, and `'Help'` button opening a support modal bottom sheet.
   - `QrImageView` encoding `'PARKING_PASS_${booking.bookingId}_${booking.slotNumber}'`.
   - `DashedDivider`, copyable `Booking ID`, lot name/address, orange Directions button (SnackBar stub), duration/date/time summary card, metadata rows (`Vehicle`, `Parking slot`, `Payment` with green `'Paid'` badge), and `'Back to Map'` outlined button.

### 3.4 Widgets (`lib/widgets/`)
1. **`custom_map_view.dart` (377 lines):**
   - Renders two `CustomPaint` layers: `_StreetVectorMapPainter` (static roads `19th Avenue`, `Jawaharlal Nehru Road`, `3rd Ave`, `13th St`, `7th St`, `10th Av`, `SDAT Cricket Ground`, `ASHOK NAGAR`) and `_RouteAndPinsPainter` (2 grey `PS` pins, static orange route polyline, 1 glowing orange `PS` pin).
   - Overlays `TopDownCarWidget` at fixed `left: 170, top: 330`, a Car / Two-Wheeler toggle at `left: 20, top: 440`, and GPS locate button at `right: 20, top: 445`.
2. **`top_down_car_painter.dart` (192 lines):** Reusable `TopDownCarWidget` drawing a rotated top-down white sedan with shadow, tires, mirrors, windshields, sunroof, headlights, and taillights.
3. **`duration_slider.dart` (154 lines):** `DurationSliderWidget` wrapping Material `Slider` with a floating `#635BFF` duration pill (`'X hrs'`) positioned via `LayoutBuilder`.
4. **`dashed_divider.dart` (42 lines):** Reusable `DashedDivider` computed dynamically with `LayoutBuilder`.

### 3.5 Tests (`test/`)
- **`widget_test.dart` (14 lines):** Disables runtime font fetching and verifies `SmartParkingApp` pumps without crashing.

---

## 4. Functional vs. Static/Placeholder Audit

### 4.1 What Actually Works (Client-Side UI Interactions)
- Screen switching via desktop preview pills, mobile `BottomNavigationBar`, `SearchScreen`, `Book Now`, `Confirm`, and `Back to Map`.
- Local substring search filtering in `SearchScreen`.
- Carousel swiping and local heart favorite toggle in `MapExploreScreen`.
- Vehicle type toggle (Car / Bike) visual state in `CustomMapView`.
- Calendar month navigation and day selection in `ParkingDetailScreen`.
- Car type selection updating hourly rate and total cost in `ParkingDetailScreen`.
- Duration slider updating hours, leaving time, and total cost in `ParkingDetailScreen`.
- Arrival time picker (`showTimePicker`) updating leaving time in `ParkingDetailScreen`.
- `WelcomeGateSheet` bottom sheet opening and transitioning to `ParkingConfirmedScreen`.
- QR code rendering (`qr_flutter`) from `BookingModel` fields and copying `bookingId` to clipboard.
- Support modal bottom sheet (`Help`) in `ParkingConfirmedScreen`.

### 4.2 Static, Mocked, or Broken/Incomplete Components

| Area | Issue / Limitation Found in Code | Impact |
|---|---|---|
| **Navigation Architecture** | `HomeFlowScreen` uses `ActiveScreen` enum + `setState` instead of `Navigator` stack / `go_router`; system back button pops app instead of returning to previous screen; mobile `BottomNavigationBar` lets users jump directly to `'Detail'` or `'Pass'` with stale default data. | Poor mobile UX, no deep linking, no auth/role guards. |
| **Map & Geolocation** | `CustomMapView` is a static `CustomPainter` with hardcoded road names (`ASHOK NAGAR`, `SDAT Cricket Ground`) and fixed pixel coordinates. `onPinSelected` callback is declared (line 7) but never wired or called. Locate button only shows a SnackBar. | Cannot pan, zoom, display real parking lots, or track user GPS. |
| **Data Consistency** | `MapExploreScreen` (3 lots) and `SearchScreen` (4 lots) define separate hardcoded lists with mismatched data (e.g., `'Mall of India Parking'` at ₹70/hr in Map vs `'Mall of India'` at ₹60/hr in Search). | Inconsistent prices and spot counts across screens. |
| **Top Booking Card** | `MapExploreScreen` displays static `'Today 10:00 PM - 12:00 PM'` and `'2 hours'` (note: 10 PM to 12 PM is 14 hours, not 2 hours). Filter icon (`tune_rounded`) has no separate handler; tapping anywhere opens `SearchScreen`. | Misleading static text; no actual date/time/filter modal. |
| **Booking Pricing Bug** | `ParkingDetailScreen` line 40 hardcodes `50.0 * _selectedCarType.priceMultiplier`, ignoring `widget.spot.ratePerHour` (e.g., ₹60/hr or ₹80/hr). | Selected lot's rate is ignored during checkout calculation. |
| **Calendar & Validation** | `ParkingDetailScreen` defaults to `DateTime(2023, 2, 1)` day `16` (a hardcoded past date). Duration slider allows `min: 0` hours (`₹0` booking) with no validation on `Confirm`. | Allows invalid 0-hour and past-date bookings. |
| **Booking Creation Stubs** | `ParkingDetailScreen` lines 568–578 hardcode `bookingId: '4234949'`, `vehicleNumber: 'DL 04 AS 3422'`, `slotNumber: 'A05 1st Floor (... Bay)'`, and address fallback containing `'Haryana'`. | Every booking gets identical ID, plate, and bay; no real vehicle selection or slot allocation. |
| **Overnight Time Rollover** | `BookingModel.departureTime` (`% 24`) wraps past midnight without indicating `+1 day` on `ParkingDetailScreen` or `ParkingConfirmedScreen`. | Ambiguous departure date for late-night bookings. |
| **Vehicle Type Gap** | `CustomMapView` has a Two-Wheeler toggle, but `CarType.defaultCarTypes` has no Two-Wheeler/Motorcycle option, and the map toggle isn't connected to search or detail. | Disconnected UI control. |
| **QR Pass Security** | `QrImageView` encodes raw string `'PARKING_PASS_${booking.bookingId}_${booking.slotNumber}'` — trivial to forge, no signature/HMAC, no expiry, no check-in state. | Cannot be trusted for real gate access control. |
| **Payments** | `'Paid'` green badge is hardcoded on `ParkingConfirmedScreen` immediately after tapping `'Confirm'`. No payment method selection or checkout flow exists. | No payment verification. |
| **Help & Directions** | Directions icon only shows SnackBar; Help sheet hardcodes `+91 98765 43210` and `support@smartparking.com`. | Placeholder stubs. |
| **Search UX** | `SearchScreen` initializes `_controller` with `'Mall of India'` instead of empty hint; no empty-state UI when query matches 0 spots. | Awkward initial search state. |

---

## 5. UI Quality & Consistency Review

### Strengths
- **Cohesive Visual Polish:** Clean whitespace, soft rounded cards (`16–24px`), subtle elevation shadows, crisp `Plus Jakarta Sans` font hierarchy, and strong `#FA5A2A` brand accent.
- **Custom Visual Craft:** `TopDownCarWidget`, `DurationSliderWidget`, and `DashedDivider` give the UI a bespoke, modern feel.
- **Responsive Preview Harness:** Desktop bezel wrapper in `HomeFlowScreen` is convenient for stakeholder demos.

### UI & Code Consistency Issues to Clean Up
1. **Color Token Drift:** `AppColors` defines `darkText`, `secondaryText`, `lightGrey`, `borderGrey`, `primaryOrangeLight`, and `purpleSlider`, yet screens frequently inline raw hex values (`Color(0xFF1E2022)`, `Color(0xFF6B7280)`, `Color(0xFFFFF2ED)`, `Color(0xFF635BFF)`).
2. **Accent Consistency:** `DurationSliderWidget` uses `#635BFF` (purple) while the rest of the app uses `#FA5A2A` (orange). Consider either standardizing on orange or documenting purple as an intentional secondary interactive accent.
3. **Hardcoded Map Positioning:** `CustomMapView` places the car (`top: 330, left: 170`) and map controls (`top: 440`) using absolute pixel offsets that do not adapt to smaller/larger viewports or bottom sheet heights.
4. **Deprecated Flutter API:** `.withOpacity(...)` is used across 6 files; newer Flutter versions deprecate it in favor of `.withValues(alpha: ...)`.
5. **Regionalization Hardcoding:** Currency (`₹`), addresses (`Gurugram`, `Ashok Nagar`), vehicle examples (`Swift`, `Creta`), and phone numbers (`+91`) are hardcoded instead of formatted through locale/currency utilities.
6. **Missing Core Screens:** No Onboarding/Auth (OTP/Login), Profile & Saved Vehicles CRUD, Booking History / Active Sessions, Payment Checkout/Receipt, Notifications center, or any Operator/Admin screens exist yet.
