# Database Design (PostgreSQL + PostGIS + Prisma)

---

## 1. Entity Relationship Overview

```mermaid
erDiagram
    users ||--o{ vehicles : owns
    users ||--o{ bookings : makes
    users ||--o{ favorite_lots : saves
    users ||--o{ operator_assignments : assigned_to
    users ||--o{ device_tokens : registers

    parking_lots ||--o{ parking_zones : contains
    parking_lots ||--o{ lot_pricing_rules : defines
    parking_lots ||--o{ operator_assignments : staffed_by
    parking_lots ||--o{ bookings : hosts
    parking_lots ||--o{ favorite_lots : favorited_in

    parking_zones ||--o{ parking_slots : contains
    vehicles ||--o{ bookings : used_in
    parking_slots ||--o{ bookings : allocated_to

    bookings ||--o{ payments : settled_by
    bookings ||--o{ gate_events : audited_by
    payments ||--o{ ledger_entries : posts_to
```

---

## 2. Core Tables & Columns

### 2.1 `users` & Auth
| Table | Key Columns | Notes |
|---|---|---|
| `users` | `id` (UUID PK), `phone` (unique), `email` (unique nullable), `password_hash`, `full_name`, `role` (`DRIVER`, `OPERATOR`, `ADMIN`), `status` (`ACTIVE`, `SUSPENDED`), `created_at`, `updated_at` | Single identity table with role enum |
| `refresh_tokens` | `id`, `user_id` (FK), `token_hash`, `device_info`, `expires_at`, `revoked_at` | Supports token rotation & logout |
| `device_tokens` | `id`, `user_id` (FK), `fcm_token` (unique), `platform` (`ANDROID`, `IOS`), `updated_at` | For FCM push notifications |

### 2.2 `vehicles`
| Column | Type | Notes |
|---|---|---|
| `id` | `UUID PK` | |
| `user_id` | `UUID FK -> users.id` | Owner driver |
| `plate_number` | `VARCHAR(32)` | Normalized uppercase (unique per `user_id`) |
| `vehicle_category` | `ENUM` | `TWO_WHEELER`, `HATCHBACK`, `SEDAN`, `SUV`, `LUXURY_EV` |
| `make_model` | `VARCHAR(80)` | Optional nickname/model |
| `is_default` | `BOOLEAN` | Default booking selection |

### 2.3 `parking_lots`, `parking_zones`, `parking_slots` & `lot_pricing_rules`
| Table | Key Columns | Notes |
|---|---|---|
| `parking_lots` | `id` (UUID PK), `name`, `address`, `city`, `timezone` (`Africa/Addis_Ababa`), `location` (`geography(Point, 4326)`), `latitude`, `longitude`, `total_capacity`, `currency` (`ETB`), `base_hourly_rate` (`DECIMAL(10,2)`), `status` (`PENDING`, `ACTIVE`, `MAINTENANCE`, `SUSPENDED`), `open_time`, `close_time`, `is_24_7`, `amenities` (`JSONB`) | Indexed with `GIST(location)` for `ST_DWithin` radius queries |
| `parking_zones` | `id`, `lot_id` (FK), `name` (e.g., `1st Floor`), `floor_level`, `vehicle_category` | Groups bays by floor & car size |
| `parking_slots` | `id`, `lot_id` (FK), `zone_id` (FK), `code` (e.g., `A05`), `vehicle_category`, `status` (`AVAILABLE`, `OCCUPIED`, `MAINTENANCE`), `is_ev_equipped` | Unique `(lot_id, code)` |
| `lot_pricing_rules` | `id`, `lot_id` (FK), `vehicle_category`, `multiplier` (`DECIMAL(4,2)`), `hourly_rate_override`, `overtime_multiplier`, `grace_minutes` | Replaces hardcoded `0.8 / 1.0 / 1.3 / 1.6` |
| `operator_assignments` | `id`, `operator_id` (FK -> `users`), `lot_id` (FK), `is_active`, `assigned_by` | Scopes operator access per facility |
| `favorite_lots` | `user_id` (FK), `lot_id` (FK), `created_at` | Composite PK `(user_id, lot_id)` |

### 2.4 `bookings` & `gate_events`
| Table | Key Columns | Notes |
|---|---|---|
| `bookings` | `id` (UUID PK), `booking_code` (unique human-readable e.g. `SPS-4234949`), `driver_id` (FK), `lot_id` (FK), `slot_id` (FK nullable until check-in or pre-assigned), `vehicle_id` (FK nullable), `plate_snapshot`, `vehicle_category`, `status` (`PENDING_PAYMENT`, `CONFIRMED`, `ACTIVE`, `COMPLETED`, `CANCELLED`, `EXPIRED`, `NO_SHOW`), `start_at` (`timestamptz`), `end_at` (`timestamptz`), `duration_hours`, `hourly_rate_snapshot`, `total_amount`, `overtime_amount`, `currency`, `qr_jti` (UUID), `hold_expires_at`, `checked_in_at`, `checked_out_at` | Snapshot fields preserve historical price/plate even if user edits vehicle or lot changes rates |
| `gate_events` | `id`, `booking_id` (FK nullable for walk-ins), `lot_id` (FK), `operator_id` (FK), `event_type` (`ENTRY_SCAN`, `EXIT_SCAN`, `MANUAL_ENTRY`, `MANUAL_EXIT`, `DENIED`), `plate_number`, `reason`, `scanned_at` | Immutable entry/exit audit trail |

### 2.5 `payments` & `ledger_entries`
| Table | Key Columns | Notes |
|---|---|---|
| `payments` | `id` (UUID PK), `booking_id` (FK), `user_id` (FK), `provider` (`CHAPA`, `TELEBIRR`, `CASH_OPERATOR`), `purpose` (`BOOKING`, `EXTENSION`, `OVERTIME`), `amount`, `currency`, `status` (`INITIATED`, `PENDING`, `SUCCEEDED`, `FAILED`, `REFUNDED`), `idempotency_key` (unique), `provider_tx_ref` (unique), `raw_webhook_payload` (`JSONB`), `paid_at` | Strict idempotency & webhook audit |
| `ledger_entries` | `id`, `payment_id` (FK), `lot_id` (FK), `entry_type` (`GROSS_CHARGE`, `PLATFORM_FEE`, `OPERATOR_NET`, `REFUND`), `amount`, `currency`, `created_at` | Enables transparent admin reconciliation & payouts |

### 2.6 `audit_logs`
| Column | Type | Notes |
|---|---|---|
| `id` | `UUID PK` | |
| `actor_id` | `UUID FK -> users.id` | |
| `actor_role` | `VARCHAR(20)` | |
| `action` | `VARCHAR(80)` | e.g., `LOT_APPROVED`, `MANUAL_GATE_EXIT`, `REFUND_ISSUED` |
| `entity_type` | `VARCHAR(50)` | |
| `entity_id` | `UUID` | |
| `metadata` | `JSONB` | Before/after state & reason |
| `created_at` | `timestamptz` | Append-only |

---

## 3. Critical Indexing & Geospatial Queries

1. **Spatial Index:** `CREATE INDEX idx_parking_lots_location ON parking_lots USING GIST (location);`
2. **Overlap / Availability Index:** `CREATE INDEX idx_bookings_lot_window ON bookings (lot_id, vehicle_category, status, start_at, end_at);`
3. **Driver History Index:** `CREATE INDEX idx_bookings_driver_created ON bookings (driver_id, created_at DESC);`
4. **Payment Reconciliation:** Unique index on `(provider, provider_tx_ref)` and `idempotency_key`.

### Prisma + PostGIS Note
Prisma does not natively expose all PostGIS operators in typed queries; `parking_lots.location` should be mapped as `Unsupported("geography(Point, 4326)")` in `schema.prisma`, with spatial radius queries (`ST_DWithin`, `ST_Distance`) encapsulated in a dedicated `LotsSpatialRepository` using `prisma.$queryRaw`.
