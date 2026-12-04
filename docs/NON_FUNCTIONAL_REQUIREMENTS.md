# Non-Functional Requirements

---

## 1. Performance & Latency

| Metric | Target | Notes |
|---|---|---|
| **API Read Latency (p95)** | < 200 ms | Nearby lot search, lot details, booking history |
| **API Write Latency (p95)** | < 400 ms | Hold creation, QR scan check-in/out |
| **Real-Time Socket Propagation** | < 1.5 s | Slot count & booking status update from scan to Driver/Admin UI |
| **Driver App Cold Start** | < 2.5 s | Preserve lightweight asset footprint; lazy-load maps |
| **Map Frame Rate** | 60 fps | Smooth marker rendering and bottom carousel scrolling |

---

## 2. Scalability & Concurrency

- **Zero Double-Booking Guarantee:** Concurrent booking requests for the final bay in a lot must serialize cleanly via Redis locks (`SET NX PX`) backed by PostgreSQL transactional integrity (`SERIALIZABLE` or row-level `SELECT ... FOR UPDATE` on capacity counters/slots).
- **Stateless Horizontal Scaling:** NestJS API instances must remain stateless; Socket.IO will use the `@socket.io/redis-adapter` so events broadcast seamlessly across multiple backend nodes.
- **Geospatial Indexing:** All lot coordinates stored in PostGIS `GEOGRAPHY(Point, 4326)` with `GIST` spatial indexes to keep radius queries sub-50ms even at 100k+ facilities.

---

## 3. Reliability & Availability

- **API Uptime Target:** 99.9% monthly availability for core booking, QR validation, and payment webhook endpoints.
- **Idempotency:** All booking creation, payment initiation, payment webhook, and QR check-in/out endpoints must accept/enforce idempotency keys to prevent duplicate charges or double check-ins on flaky mobile networks.
- **Graceful Offline / Weak-Network Handling:**
  - Driver App caches active QR pass securely locally so drivers can display their pass in underground garages with poor cellular signal.
  - Operator App buffers failed-network diagnostics and provides clear retry/manual fallback states without losing scan context.
- **Queue Durability:** BullMQ jobs backed by Redis persistence (`AOF`) with exponential backoff and dead-letter queues for failed FCM pushes or webhook reconciliations.

---

## 4. Security & Privacy

- **Transport Security:** TLS 1.2+ enforced everywhere (`HTTPS` / `WSS`).
- **Authentication:** Short-lived JWT access tokens (15 min) + rotating opaque/JWT refresh tokens stored in OS Keychain / EncryptedSharedPreferences (`flutter_secure_storage`) on mobile and `HttpOnly`, `Secure`, `SameSite=Lax` cookies on Next.js Admin.
- **QR Pass Anti-Tampering:** QR payloads must be signed server-side (`HMAC-SHA256` or asymmetric `Ed25519`/`ES256` JWT) containing `bookingId`, `lotId`, `exp`, and `jti` (nonce). Never embed sequential raw IDs alone as proof of validity.
- **Webhook Verification:** Chapa and Telebirr webhooks must verify provider HMAC signatures / IP or query-back verification endpoints before mutating booking or ledger states.
- **Input Validation & Rate Limiting:** Strict DTO validation (`class-validator` / `zod`), parameterized Prisma queries, and Redis-backed rate limiting on auth OTP, search, and payment endpoints.
- **Auditability:** All Admin actions, Operator manual gate overrides, refunds, and role changes written to an append-only `audit_logs` table.

---

## 5. Maintainability, Code Quality & Testability

- **Flutter Architecture:** Feature-first clean layering (`core/`, `features/`, shared design tokens) so UI widgets remain decoupled from HTTP/Socket/Storage details.
- **Static Analysis & CI Gates:**
  - `flutter analyze` with zero errors/warnings.
  - Backend TypeScript strict mode (`strict: true`), ESLint, Prettier.
  - Automated unit tests for pricing/overtime calculators, hold expiration logic, QR token signing/verification, and Flutter widget/bloc tests.
- **Design Consistency:** Centralize all colors, typography, spacing, and currency formatting into shared theme/localization helpers (eliminating hardcoded hex codes and hardcoded `₹` symbols).

---

## 6. Localization & Regionalization

- **Configurable Currency & Locale:** Support `ETB` (Ethiopian Birr) as primary target for Chapa/Telebirr while keeping currency formatting (`intl` `NumberFormat`) data-driven per market/facility.
- **Timezones:** Store all timestamps in UTC (`timestamptz`) in PostgreSQL; display in the parking facility's local timezone (e.g., `Africa/Addis_Ababa`) to avoid midnight rollover ambiguity.
