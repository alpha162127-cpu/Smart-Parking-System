# System Architecture

---

## 1. High-Level Platform Topology

```mermaid
flowchart TB
    subgraph Clients
        D["Driver App (Flutter)"]
        O["Operator App (Flutter)"]
        A["Admin Dashboard (Next.js + shadcn/ui)"]
    end

    subgraph Edge["API Gateway / Load Balancer (TLS)"]
        REST["HTTPS REST API"]
        WS["WSS Socket.IO"]
    end

    subgraph Backend["NestJS Modular Monolith (TypeScript)"]
        AUTH["Auth & RBAC Module"]
        LOTS["Lots & PostGIS Discovery Module"]
        BOOK["Bookings & Pricing Module"]
        PAY["Payments Module (Chapa / Telebirr)"]
        QR["QR Pass & Gate Validation Module"]
        RT["Realtime Gateway (Socket.IO)"]
        NOTIF["Notifications Module (FCM)"]
        ADMIN["Admin & Ledger Module"]
    end

    subgraph Data["Data & Async Infrastructure"]
        PG[("PostgreSQL + PostGIS (Prisma)")]
        RED[("Redis (Cache, Locks, Socket Adapter)")]
        BQ["BullMQ Workers (Holds, Reminders, Recon)"]
    end

    subgraph External["External Providers"]
        MAPS["Google Maps / Mapbox"]
        FCM["Firebase Cloud Messaging"]
        CHAPA["Chapa / Telebirr APIs"]
    end

    D & O & A --> REST & WS
    REST & WS --> Backend
    D & A --> MAPS
    Backend --> PG & RED & BQ
    BQ --> PG & FCM & CHAPA
    PAY --> CHAPA
    NOTIF --> FCM
    CHAPA -. "Webhooks" .-> REST
```

---

## 2. Core Architectural Decisions

1. **NestJS Modular Monolith First:** Keeps deployment simple in early sprints while enforcing strict domain boundaries (`auth`, `lots`, `bookings`, `payments`, `gate-qr`, `notifications`, `ledger`) so services can scale or split later if needed.
2. **PostgreSQL + PostGIS + Prisma:** PostgreSQL handles ACID transactions for bookings and double-entry financial records; PostGIS handles spatial radius/bounding-box lot queries (`GIST` index). Raw SQL helpers via Prisma `$queryRaw` handle PostGIS `ST_DWithin` / `ST_Distance` queries cleanly.
3. **Redis + BullMQ:**
   - Distributed locks and short-lived availability holds (`booking:hold:{lotId}:{carType}`).
   - Socket.IO Redis adapter for horizontal WebSocket scaling.
   - BullMQ delayed jobs to auto-release unpaid holds after TTL (e.g., 10 min) and fire arrival/expiry push notifications.
4. **Payment Provider Abstraction:** `PaymentGatewayPort` interface implemented by `ChapaPaymentAdapter` and `TelebirrPaymentAdapter`, selected via configuration or user choice at checkout.

---

## 3. Critical End-to-End Flows

### 3.1 Driver Booking, Hold & Payment Flow

```mermaid
sequenceDiagram
    actor Driver
    participant App as Driver Flutter App
    participant API as NestJS API
    participant Redis as Redis / BullMQ
    participant DB as PostgreSQL
    participant PGW as Chapa / Telebirr

    Driver->>App: Select lot, date, car type, arrival & duration
    App->>API: POST /v1/bookings/quote (preview rate + availability)
    API-->>App: Authoritative quote & fee breakdown
    Driver->>App: Tap Confirm & Proceed to Pay
    App->>API: POST /v1/bookings (Idempotency-Key)
    API->>Redis: Acquire lot+category capacity lock
    API->>DB: Verify capacity & create Booking (PENDING_PAYMENT)
    API->>Redis: Enqueue BullMQ expire-hold job (10 min TTL)
    API-->>App: Booking ID + expiresAt
    App->>API: POST /v1/payments/initiate (provider: chapa|telebirr)
    API->>PGW: Create checkout session / payment request
    PGW-->>API: checkoutUrl / paymentToken
    API-->>App: Payment checkoutUrl
    Driver->>PGW: Complete payment in checkout/USSD/app
    PGW->>API: POST /v1/webhooks/payments/{provider} (signed)
    API->>API: Verify signature + query provider status
    API->>DB: Tx: Payment=SUCCEEDED, Booking=CONFIRMED, generate signed QR jti
    API->>Socket: Emit booking.confirmed & lot.availability_updated
    API->>FCM: Send confirmation push to Driver
    App-->>Driver: Transition to WelcomeGateSheet -> ParkingConfirmedScreen
```

### 3.2 Operator Gate QR Scan Flow (Entry & Exit)

```mermaid
sequenceDiagram
    actor Operator
    participant OpApp as Operator Flutter App
    participant API as NestJS API
    participant DB as PostgreSQL
    participant Socket as Socket.IO

    Operator->>OpApp: Scan Driver QR Pass
    OpApp->>API: POST /v1/gate/scan { qrToken, lotId, direction: ENTRY }
    API->>API: Verify QR signature, expiry, and lotId match
    API->>DB: Tx: Check Booking=CONFIRMED, update -> ACTIVE, set checkedInAt, assign/confirm bay
    API->>Socket: Emit booking.checked_in (to Driver) & lot.occupancy_updated
    API-->>OpApp: Valid Entry (Driver plate, CarType, Bay A05)
    Note over Driver,Operator: Later at Exit...
    Operator->>OpApp: Scan QR Pass (direction: EXIT)
    OpApp->>API: POST /v1/gate/scan { qrToken, lotId, direction: EXIT }
    API->>DB: Calculate actual duration vs booked; compute overtime if any
    API-->>OpApp: Exit Approved (or Overtime Due breakdown)
```

---

## 4. Recommended Flutter Architecture (Preserving Existing Work)

To evolve the existing `lib/` prototype cleanly without deleting or rewriting existing screens, adopt a **feature-first architecture** with a shared core layer:

```text
lib/
├── main.dart                         # App bootstrap, ProviderScope / BlocProvider, Router
├── app/
│   ├── router/
│   │   ├── app_router.dart           # GoRouter routes + auth/role guards + dev frame toggle
│   │   └── routes.dart               # Typed route names/paths
│   └── theme/
│       ├── app_colors.dart           # Migrated from constants/app_colors.dart (preserve #FA5A2A)
│       ├── app_text_styles.dart      # Plus Jakarta Sans scale
│       └── app_theme.dart            # Material 3 ThemeData
├── core/
│   ├── config/                       # Env config (API URL, Map key, Currency ISO)
│   ├── network/                      # Dio client, auth interceptor, error mapper
│   ├── realtime/                     # Socket.IO client service
│   ├── storage/                      # Secure token storage & local cache (QR pass offline cache)
│   ├── utils/                        # Currency formatter, date/time rollover helpers
│   └── widgets/                      # Migrated reusable widgets:
│       ├── dashed_divider.dart       # Existing DashedDivider
│       ├── duration_slider.dart      # Existing DurationSliderWidget
│       └── top_down_car_painter.dart # Existing TopDownCarWidget
├── features/
│   ├── auth/                         # Planned: login, OTP, session state
│   ├── explore/                      # Migrated MapExploreScreen + SearchScreen
│   │   ├── data/                     # Lot repository & DTOs
│   │   ├── domain/                   # ParkingSpot (expanded), SearchFilter
│   │   └── presentation/
│   │       ├── controllers/          # Explore state (selected lot, filters, favorites)
│   │       ├── screens/
│   │       │   ├── map_explore_screen.dart   # Preserved & wired to state/real map
│   │       │   └── search_screen.dart        # Preserved & wired to API search
│   │       └── widgets/
│   │           ├── custom_map_view.dart      # Abstracted map adapter (Google/Mapbox + fallback)
│   │           ├── booking_filter_card.dart  # Extracted from MapExploreScreen
│   │           └── parking_lot_card.dart     # Extracted carousel card
│   ├── booking/                      # Migrated ParkingDetailScreen + WelcomeGateSheet + Pass
│   │   ├── data/                     # Booking repository & quote API
│   │   ├── domain/                   # BookingModel, CarType (with Motorcycle/EV)
│   │   └── presentation/
│   │       ├── controllers/          # Booking draft + active pass state
│   │       └── screens/
│   │           ├── parking_detail_screen.dart    # Preserved & fixed pricing/dates
│   │           ├── welcome_gate_sheet.dart       # Preserved
│   │           ├── parking_confirmed_screen.dart # Preserved & wired to signed QR
│   │           └── bookings_history_screen.dart  # Planned: Upcoming/Active/Past
│   ├── payments/                     # Planned: Chapa/Telebirr checkout WebView & status polling
│   └── vehicles/                     # Planned: Driver saved vehicles CRUD
└── test/                             # Unit, widget, and golden tests
```

### Key Migration Principles for Existing Files
1. **Keep Existing Screens Intact Visually:** Move `MapExploreScreen`, `SearchScreen`, `ParkingDetailScreen`, `WelcomeGateSheet`, and `ParkingConfirmedScreen` into feature folders via refactor/move when Sprint 1 begins, preserving their exact layout and `#FA5A2A` orange design tokens.
2. **Keep `HomeFlowScreen` Preview Optional:** Gate the desktop `390x780` bezel frame behind a debug/preview wrapper widget (`DevicePreviewWrapper`) so production web/tablet builds are not locked into a mock iPhone shell.
3. **Separate Operator App Cleanly:** Either structure a Flutter monorepo (`packages/core_ui`, `apps/driver_app`, `apps/operator_app`) using Melos, or keep `apps/operator_app` sharing `core_ui` (`AppColors`, `DashedDivider`, `TopDownCarWidget`, models).
