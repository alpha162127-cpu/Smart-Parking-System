# API & Real-Time Contract Design

> **Base URL:** `/api/v1`  
> **Auth:** `Authorization: Bearer <jwt>`  
> **Content-Type:** `application/json`

---

## 1. Standard Conventions

### Error Envelope
```json
{
  "statusCode": 409,
  "errorCode": "SLOT_CAPACITY_EXHAUSTED",
  "message": "No Sedan bays available for the selected time window.",
  "timestamp": "2026-12-03T08:15:00.000Z",
  "path": "/api/v1/bookings"
}
```

### Idempotency
State-mutating endpoints (`POST /bookings`, `POST /payments/initiate`, `POST /gate/scan`) require an `Idempotency-Key` header (UUIDv4) to safely handle mobile retries.

---

## 2. REST Endpoints by Domain

### 2.1 Auth & Profile (`/auth`, `/me`)
| Method | Endpoint | Roles | Purpose |
|---|---|---|---|
| `POST` | `/auth/otp/request` | Public | Request SMS/email OTP for Driver login/signup |
| `POST` | `/auth/otp/verify` | Public | Verify OTP; issue access + refresh tokens |
| `POST` | `/auth/login` | Public | Email/phone + password login (Operator / Admin) |
| `POST` | `/auth/refresh` | Public | Rotate refresh token |
| `POST` | `/auth/logout` | Authenticated | Revoke refresh token & unlink FCM token |
| `GET` | `/me` | Authenticated | Current user profile & assigned role/lots |
| `POST` | `/me/device-tokens` | Driver, Operator | Register/update FCM push token |

### 2.2 Driver Vehicles & Favorites (`/vehicles`, `/favorites`)
| Method | Endpoint | Roles | Purpose |
|---|---|---|---|
| `GET` | `/vehicles` | Driver | List driver's saved vehicles |
| `POST` | `/vehicles` | Driver | Add vehicle (plate, category, model, isDefault) |
| `PATCH` | `/vehicles/:id` | Driver | Update vehicle details or default flag |
| `DELETE` | `/vehicles/:id` | Driver | Remove vehicle |
| `GET` | `/favorites` | Driver | List favorite parking lots |
| `PUT` | `/favorites/:lotId` | Driver | Add lot to favorites |
| `DELETE` | `/favorites/:lotId` | Driver | Remove lot from favorites |

### 2.3 Parking Discovery (`/lots`)
| Method | Endpoint | Roles | Purpose |
|---|---|---|---|
| `GET` | `/lots/nearby` | Driver, Public | Query params: `lat`, `lng`, `radiusMeters`, `carType`, `startAt`, `durationHours`, `q`. Returns distance, walk time, dynamic available spots, and rate. |
| `GET` | `/lots/:id` | Driver, Public | Full facility details, pricing rules by `CarType`, operating hours, amenities |
| `GET` | `/lots/:id/availability` | Authenticated | Real-time availability for `[startAt, durationHours, carType]` |

### 2.4 Bookings & QR Pass (`/bookings`)
| Method | Endpoint | Roles | Purpose |
|---|---|---|---|
| `POST` | `/bookings/quote` | Driver | Authoritative server-side price & fee breakdown before hold |
| `POST` | `/bookings` | Driver | Create `PENDING_PAYMENT` booking + 10-min slot hold |
| `GET` | `/bookings` | Driver | List bookings filtered by `statusGroup=upcoming|active|past` |
| `GET` | `/bookings/:id` | Driver, Operator, Admin | Fetch booking details + signed `qrToken` (when `CONFIRMED`/`ACTIVE`) |
| `POST` | `/bookings/:id/cancel` | Driver, Admin | Cancel booking and trigger eligible refund |
| `POST` | `/bookings/:id/extend` | Driver | Request session extension (returns quote/payment if extra fee applies) |

### 2.5 Payments & Webhooks (`/payments`, `/webhooks`)
| Method | Endpoint | Roles | Purpose |
|---|---|---|---|
| `POST` | `/payments/initiate` | Driver | Start Chapa or Telebirr checkout for a booking/overtime; returns `checkoutUrl` & `paymentId` |
| `GET` | `/payments/:id/status` | Driver, Operator | Poll verified payment status (fallback if webhook delayed) |
| `POST` | `/webhooks/payments/chapa` | Provider Webhook | Signature-verified Chapa callback |
| `POST` | `/webhooks/payments/telebirr` | Provider Webhook | Signature-verified Telebirr callback |

### 2.6 Operator Gate & Facility Management (`/operator`, `/gate`)
| Method | Endpoint | Roles | Purpose |
|---|---|---|---|
| `GET` | `/operator/lots` | Operator | Assigned facilities with live occupancy summary |
| `GET` | `/operator/lots/:lotId/bookings` | Operator | Today's upcoming & active reservations for assigned lot |
| `POST` | `/gate/scan` | Operator | Validate `qrToken` (`ENTRY` or `EXIT`), update booking/slot state, compute overtime |
| `POST` | `/gate/manual` | Operator | Record walk-in entry or manual check-in/out with reason |
| `PATCH` | `/operator/slots/:slotId/status` | Operator | Mark physical bay `AVAILABLE` / `MAINTENANCE` |

### 2.7 Admin Operations (`/admin`)
| Method | Endpoint | Roles | Purpose |
|---|---|---|---|
| `POST` | `/admin/lots` | Admin | Create parking facility + zones + bays |
| `PATCH` | `/admin/lots/:id` | Admin | Approve, suspend, or update lot pricing/capacity |
| `POST` | `/admin/operators/assign` | Admin | Assign/unassign Operator user to facility |
| `GET` | `/admin/transactions` | Admin | Filterable payments & ledger entries |
| `POST` | `/admin/payments/:id/refund` | Admin | Initiate full/partial refund with audit reason |
| `GET` | `/admin/analytics/overview` | Admin | KPIs: active sessions, revenue, utilization |
| `GET` | `/admin/audit-logs` | Admin | Query immutable audit trail |

---

## 3. Real-Time Socket.IO Events

**Namespace:** `/realtime` (authenticated via handshake `auth: { token }`)

| Room | Event Name | Direction | Payload Summary |
|---|---|---|---|
| `lot:{lotId}` | `lot.availability_updated` | Server → Clients | `{ lotId, availableByCategory: { SEDAN: 12, ... }, updatedAt }` |
| `user:{userId}` | `booking.status_changed` | Server → Driver | `{ bookingId, status, slotCode, checkedInAt, checkedOutAt, overtimeAmount }` |
| `user:{userId}` | `payment.status_changed` | Server → Driver | `{ paymentId, bookingId, status }` |
| `operator:lot:{lotId}` | `gate.reservation_arriving` | Server → Operator | `{ bookingId, bookingCode, plateNumber, vehicleCategory, startAt }` |
| `admin:global` | `admin.metrics_tick` | Server → Admin | `{ activeSessions, scansLastMinute, alerts }` |
