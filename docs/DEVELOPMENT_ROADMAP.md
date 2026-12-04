# Development Roadmap

> **Guiding Rule:** Every sprint builds incrementally on the existing Flutter UI without discarding working screens or introducing fake backend/payment stubs.

---

## Sprint 0 — Audit & Architecture Baseline *(Current Sprint — Completed upon review)*
- Full inspection of existing Flutter codebase (`lib/`, `pubspec.yaml`, manifests, `test/`).
- Gap analysis between prototype UI and planned 3-role platform.
- Creation of `docs/` architecture, database, API, RBAC, and requirements baseline.

---

## Sprint 1 — Flutter Foundation, Refactoring & UI Bug Fixes *(Driver App Prep)*
**Goal:** Turn the existing Flutter UI prototype into a cleanly structured, bug-free, state-managed application ready for real API/map integration.
- **S1-01:** Reorganize `lib/` into feature-first folders (`app/`, `core/`, `features/explore/`, `features/booking/`) while preserving all existing screens and `#FA5A2A` styling.
- **S1-02:** Replace `HomeFlowScreen` enum switching with `go_router` + proper back-stack navigation; isolate desktop iPhone bezel preview into a debug wrapper.
- **S1-03:** Introduce `flutter_riverpod` (or `bloc`) state management and unify the disparate hardcoded lot lists (`MapExploreScreen` vs `SearchScreen`) into one shared repository interface (`ParkingLotRepository` with a clearly marked local seed data source until Sprint 3).
- **S1-04:** Fix identified UI/logic defects in existing screens:
  - Fix `ParkingDetailScreen` pricing bug (use `widget.spot.ratePerHour` instead of hardcoded `50.0`).
  - Default calendar to `DateTime.now()`, prevent selecting past dates, enforce `durationHours >= 1`, and clearly indicate `+1 day` on overnight `LEAVING` times.
  - Fix `MapExploreScreen` top booking card so selected date/arrival/duration reflects real state (not hardcoded `'Today 10:00 PM - 12:00 PM'`).
  - Add `Two-Wheeler` to `CarType` and connect map vehicle toggle to active filter state.
  - Add empty-state UI to `SearchScreen` and remove `'Mall of India'` prefilled text.
  - Replace hardcoded `₹` with configurable currency formatting helper (`core/utils/currency_formatter.dart`) and replace `.withOpacity()` with `.withValues(alpha:)`.
- **S1-05:** Add unit & widget tests covering pricing math, time rollover, search filtering, and booking flow navigation.

---

## Sprint 2 — Backend Core, Database, Auth & RBAC *(NestJS + PostgreSQL/PostGIS)*
**Goal:** Stand up the production backend foundation, database schema, and authentication across all roles.
- Initialize NestJS TypeScript project (`backend/`) with Prisma, PostgreSQL + PostGIS (Docker Compose for local dev), Redis, and BullMQ.
- Implement Prisma schema (`users`, `refresh_tokens`, `vehicles`, `parking_lots`, `parking_zones`, `parking_slots`, `lot_pricing_rules`, `operator_assignments`, `favorite_lots`, `bookings`, `payments`, `gate_events`, `ledger_entries`, `audit_logs`).
- Implement Auth & RBAC (`DRIVER` OTP/login, `OPERATOR` & `ADMIN` login, JWT access + refresh rotation, `@Roles()` and facility-ownership guards).
- Implement Driver Vehicles CRUD & Favorites endpoints.
- Seed realistic test facilities with PostGIS coordinates and pricing rules.

---

## Sprint 3 — Geospatial Discovery, Booking Holds & Driver App Integration
**Goal:** Connect the Driver Flutter app to live maps, real backend search, and concurrency-safe booking holds.
- **Backend:** Implement `/lots/nearby` (PostGIS `ST_DWithin`), `/lots/:id/availability`, `/bookings/quote`, `/bookings` (Redis lock + 10-min BullMQ hold expiry), and Socket.IO `/realtime` room broadcasts.
- **Driver App:**
  - Add Auth (Login/OTP) and Vehicles management screens matching `#FA5A2A` design.
  - Replace static `CustomMapView` painter with `google_maps_flutter` or `mapbox_maps_flutter` + `geolocator` (keeping `CustomMapView` behind a map abstraction if needed for widget tests).
  - Wire `MapExploreScreen`, `SearchScreen`, `ParkingDetailScreen`, and `Favorite` toggles to NestJS REST + Socket.IO live availability.

---

## Sprint 4 — Payments (Chapa / Telebirr) & Cryptographic QR Pass
**Goal:** Replace the hardcoded `'Paid'` badge and plaintext QR string with verified payments and tamper-proof gate passes.
- **Backend:** Implement `PaymentGateway` abstraction with Chapa and/or Telebirr sandbox adapters, idempotency keys, signature-verified webhooks, `ledger_entries` posting, and `Ed25519`/`HMAC` signed QR pass generation (`qr_jti`).
- **Driver App:** Build payment provider selection & checkout flow, webhook/polling confirmation screen, offline-cached signed QR pass in `ParkingConfirmedScreen`, itemized receipt view, and Booking History screen (`Upcoming`, `Active`, `Past`).
- **Notifications:** Integrate Firebase Cloud Messaging (FCM) + BullMQ jobs for booking confirmation, arrival reminder, and expiry alerts.

---

## Sprint 5 — Parking Operator Mobile App (Flutter)
**Goal:** Deliver the dedicated Operator Flutter app for gate operations and live facility management.
- Share `core` design tokens, models, and network layer with Driver App (e.g., workspace/Melos package).
- Implement Operator Login & Assigned Lot Selector.
- Implement Live Lot Dashboard (capacity by car type, arriving reservations via Socket.IO).
- Implement Camera QR Scanner (`mobile_scanner`) wired to `POST /gate/scan` (`ENTRY` & `EXIT`), overtime calculation display, and manual/walk-in gate override flow.

---

## Sprint 6 — System Admin Dashboard (Next.js + shadcn/ui)
**Goal:** Deliver the web-based control center for System Administrators.
- Initialize Next.js (App Router, TypeScript, Tailwind CSS, shadcn/ui).
- Implement Admin Auth, Facility & Zone/Bay onboarding (map pin picker), and Operator assignment.
- Implement Live Operations monitor (Socket.IO), Transactions & Ledger reconciliation, Refund modal with mandatory audit reason, User management, and Analytics charts/CSV export.

---

## Sprint 7 — Hardening, End-to-End QA & Production Readiness
**Goal:** Verify security, concurrency, and operational resilience before launch.
- Load & concurrency tests on slot reservation locking (preventing double-booking under race conditions).
- Payment webhook replay/idempotency/failure testing in provider sandbox.
- Security audit (QR forgery checks, RBAC boundary tests, rate limiting).
- CI/CD pipelines, monitoring/alerting, and staged pilot rollout with a real parking lot.
