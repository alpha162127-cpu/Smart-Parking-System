# Functional Requirements

> **Legend:**  
> - **[Implemented — UI Only]**: Present in the existing Flutter prototype with mock/static data.  
> - **[Planned]**: Required for the complete production platform.

---

## 1. Driver Mobile App (Flutter)

### 1.1 Authentication, Profile & Vehicles
- **FR-D-01 [Planned] User Registration & Login:** Drivers can register and authenticate via phone number (OTP) or email/password, with JWT access/refresh tokens stored securely.
- **FR-D-02 [Planned] Vehicle Management (CRUD):** Drivers can add, edit, set a default, and delete vehicles (license plate, nickname, `CarType` category: Two-Wheeler, Hatchback, Sedan, SUV/MUV, Luxury/EV).
- **FR-D-03 [Planned] Profile & Preferences:** Drivers can view/update profile details, notification preferences, and preferred currency/language.

### 1.2 Discovery, Map & Search
- **FR-D-04 [Implemented — UI Only → Planned Real Maps]: Interactive Map Explore:**
  - *Existing:* Static vector map with car/bike switcher, locate button, and bottom lot carousel.
  - *Planned:* Live Google Maps or Mapbox view showing user GPS location, dynamic parking facility markers colored/badged by live availability and price, clustering at low zoom, and tap-to-focus synchronization with the bottom carousel.
- **FR-D-05 [Planned] Geospatial Nearby Query:** Backend returns active parking lots within a radius or viewport bounding box sorted by distance/walk time.
- **FR-D-06 [Implemented — UI Only → Planned Backend Search] Search & Filters:**
  - *Existing:* Local substring filter on 4 hardcoded spots.
  - *Planned:* Debounced server-side autocomplete/search by lot name, street, landmark, plus filters for arrival/duration window, vehicle type compatibility, price range, and amenities (EV charging, covered, 24/7).
- **FR-D-07 [Implemented — UI Only → Planned Persistence] Favorites:** Heart toggle persists favorite parking lots per authenticated driver account.

### 1.3 Booking & Dynamic Pricing
- **FR-D-08 [Implemented — UI Only → Planned Live Availability] Slot & Time Selection:**
  - *Existing:* Calendar date picker, `CarType` selector, `DurationSliderWidget`, and `ARRIVING` time picker.
  - *Planned:* Enforces current/future dates & times, minimum duration (≥ 1 hr), real-time bay availability verification for the chosen `CarType` and time window, and accurate lot-specific base rates + vehicle multipliers + peak/flat rules.
- **FR-D-09 [Planned] Short-Lived Slot Hold:** Creating a booking places a temporary Redis-backed reservation hold (e.g., 5–10 minutes) while the driver completes payment so the slot cannot be double-booked.
- **FR-D-10 [Planned] Booking Lifecycle & Cancellation:** Drivers can view Upcoming, Active, Completed, and Cancelled bookings; cancel within free-cancellation window; or extend an active parking session if capacity permits.

### 1.4 Payments
- **FR-D-11 [Planned] Payment Initiation (Chapa / Telebirr):** Drivers select a supported payment provider (Chapa or Telebirr, behind a backend payment abstraction) to pay the booking fee.
- **FR-D-12 [Planned] Payment Verification & Receipts:** Booking transitions to `CONFIRMED` only after verified server-to-server webhook/callback confirmation (never client-side trust). Drivers can view itemized payment receipts and refund statuses.

### 1.5 Digital QR Pass, Navigation & Notifications
- **FR-D-13 [Implemented — UI Only → Planned Signed Pass] QR Gate Pass:**
  - *Existing:* `WelcomeGateSheet` and `ParkingConfirmedScreen` rendering `QrImageView` with raw booking/slot string.
  - *Planned:* Renders a cryptographically signed QR token (JWT/HMAC with `bookingId`, `lotId`, `validFrom`, `validUntil`, `nonce`) that refreshes or validates offline-resiliently, shows live session status (`Confirmed`, `Checked-In`, `Expiring Soon`, `Completed`), and supports deep-link turn-by-turn navigation (`google_maps` / `apple_maps` / URL launcher).
- **FR-D-14 [Planned] Push Notifications (FCM):** Alerts for booking confirmation, payment receipt, 15-minute arrival reminder, gate check-in confirmation, 15-minute expiry warning, overtime charges, and cancellation/refund updates.

---

## 2. Parking Operator Mobile App (Flutter)

- **FR-O-01 [Planned] Operator Authentication & Facility Assignment:** Operators log in with role-scoped credentials and see only the parking lot(s) assigned to them.
- **FR-O-02 [Planned] Live Lot Occupancy Dashboard:** Real-time view of total capacity, occupied bays, reserved upcoming arrivals, and available spots broken down by vehicle category/zone.
- **FR-O-03 [Planned] QR Pass Scanner (Entry Check-In):** Camera-based QR scanner validates Driver passes against the backend (signature, facility match, time window, payment status, single-use/state check). Assigns/confirms bay and transitions booking to `ACTIVE`.
- **FR-O-04 [Planned] Exit Check-Out & Overtime Calculation:** Scanning QR or looking up license plate at exit computes any overtime fee, triggers supplementary payment or cash-collected settlement (logged in ledger), and frees the bay.
- **FR-O-05 [Planned] Walk-In / Manual Gate Override:** Operators can record walk-in vehicles without prior app booking or manually check in/out a booking by booking ID/plate with mandatory reason logging.
- **FR-O-06 [Planned] Bay & Rate Controls:** Operators (if permitted by Admin) can temporarily mark bays/lots under maintenance or pause new online bookings during emergencies.

---

## 3. System Administrator Dashboard (Next.js)

- **FR-A-01 [Planned] Admin Authentication & MFA:** Secure web login with role-based access control.
- **FR-A-02 [Planned] Parking Lot & Operator Onboarding:** Create, review, approve, suspend, or edit parking facilities (PostGIS coordinates, polygon/address, bays by `CarType`, pricing rules, operating hours) and assign operators.
- **FR-A-03 [Planned] Live Platform Operations Monitor:** Real-time map and table showing active bookings, occupancy rates across all lots, and gate scan anomalies.
- **FR-A-04 [Planned] Financial Ledger, Payouts & Refunds:** View all Chapa/Telebirr transactions, platform commission splits, operator payout schedules, failed webhooks, and issue full/partial refunds.
- **FR-A-05 [Planned] User & Dispute Management:** Search drivers/operators, suspend abusive accounts, resolve booking/overtime disputes, and view immutable audit logs.
- **FR-A-06 [Planned] Analytics & Reporting:** Revenue, utilization, peak-hour heatmaps, cancellation rates, and CSV/PDF export.

---

## 4. Backend Services (NestJS + PostgreSQL/PostGIS + Redis/BullMQ + Socket.IO)

- **FR-B-01 [Planned] Geospatial Discovery Engine:** PostGIS `ST_DWithin` / `ST_Distance` queries for nearby parking lots with dynamic available-spot computation.
- **FR-B-02 [Planned] Concurrency-Safe Slot Allocation:** Atomic reservation holds using PostgreSQL transactions + Redis distributed locks so two drivers cannot reserve the last compatible bay simultaneously.
- **FR-B-03 [Planned] Payment Provider Abstraction:** Unified `PaymentGateway` interface with pluggable `ChapaProvider` and `TelebirrProvider` implementations, idempotency keys, and signature-verified webhooks.
- **FR-B-04 [Planned] Background Jobs (BullMQ):**
  - Expire unpaid booking holds after TTL.
  - Send scheduled arrival/expiry FCM reminders.
  - Mark no-show bookings after grace period and release slots.
  - Reconcile pending payment statuses with provider APIs.
- **FR-B-05 [Planned] Real-Time WebSockets (Socket.IO):** Broadcast lot availability deltas, booking state transitions (`CONFIRMED` → `ACTIVE` → `COMPLETED`), and operator gate events to subscribed Driver, Operator, and Admin clients.
